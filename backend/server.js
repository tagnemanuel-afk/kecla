const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const config = require('./config');
const pool = require('./db');
const migrate = require('./migrate');
const { createRateLimiter } = require('./lib/rateLimit');
const {
  HttpError,
  isValidDate,
  parseId,
  parseSaleRequest,
  parseAdjustRequest,
  parseItemRequest,
  classifyMovement,
  allocateExit,
} = require('./lib/validation');

const app = express();
app.set('trust proxy', 1); // Railway place le serveur derrière un proxy

// ==================== CORS ====================
if (config.corsOrigins.length === 0) {
  console.warn('[cors] CORS_ORIGINS non défini : toutes les origines sont acceptées.');
}
app.use(
  cors({
    origin(origin, cb) {
      // Pas d'en-tête Origin = application mobile native ou outil serveur.
      if (!origin || config.corsOrigins.length === 0) return cb(null, true);
      return cb(null, config.corsOrigins.includes(origin.replace(/\/+$/, '')));
    },
  })
);
app.use(express.json({ limit: '100kb' }));

// ==================== HELPERS ====================
const asyncHandler = (fn) => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next);

async function withTransaction(fn) {
  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();
    const result = await fn(conn);
    await conn.commit();
    return result;
  } catch (err) {
    await conn.rollback().catch(() => {});
    throw err;
  } finally {
    conn.release();
  }
}

function actorName(req) {
  return (req.user && (req.user.name || req.user.userID)) || 'KeclaSARL';
}

function signToken(user) {
  return jwt.sign(user, config.jwtSecret, { expiresIn: config.jwtExpiresIn });
}

async function findOrCreateCategory(conn, name) {
  const label = name || 'Boissons Générales';
  const [cats] = await conn.query('SELECT categoryID FROM Category WHERE categoryName = ?', [label]);
  if (cats.length > 0) return cats[0].categoryID;
  const [res] = await conn.query('INSERT INTO Category (categoryName, description) VALUES (?, ?)', [
    label,
    'Catégorie boissons',
  ]);
  return res.insertId;
}

/** Crée un lot et une ligne de stock pour un produit dans un dépôt. */
async function createBatchAndStock(conn, itemID, locationID, qty, unitPrice) {
  const batchNumber = `LOT-${itemID}-${Date.now()}-${Math.floor(Math.random() * 100000)}`;
  const [batchRes] = await conn.query(
    'INSERT INTO Batch (itemID, batchNumber, manufacturingDate, expirationDate, quantity, purchasePrice, storageConditions) VALUES (?, ?, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 180 DAY), ?, ?, ?)',
    [itemID, batchNumber, qty, unitPrice, 'Dépôt Boissons']
  );
  const [stockRes] = await conn.query(
    'INSERT INTO Stock (itemID, batchID, locationID, quantity, status) VALUES (?, ?, ?, ?, ?)',
    [itemID, batchRes.insertId, locationID, qty, 'Available']
  );
  return { locationID, batchID: batchRes.insertId, stockID: stockRes.insertId };
}

// ==================== DÉPÔTS & DROITS ====================
// SUPER_ADMIN : propriétaire, tous les dépôts. ADMIN : chef d'un dépôt. CAISSIER : vendeur d'un dépôt.
const ROLES = ['SUPER_ADMIN', 'ADMIN', 'CAISSIER'];
const isSuper = (user) => user?.role === 'SUPER_ADMIN';
const isManager = isSuper; // accès à tous les dépôts
const canManageStaff = (user) => user?.role === 'SUPER_ADMIN' || user?.role === 'ADMIN';

/**
 * Dépôt « vu » par la requête :
 *  - chef de dépôt et caissier : toujours leur dépôt ;
 *  - super admin : le dépôt demandé (?locationID=) ou null = tous les dépôts.
 */
function scopeLocation(req) {
  if (!isManager(req.user)) {
    if (!req.user.locationID) throw new HttpError(403, 'Aucun dépôt n’est attribué à votre compte.');
    return Number(req.user.locationID);
  }
  return parseId(req.query.locationID) || null;
}

/**
 * Dépôt où s'applique une opération (vente, ajout, ajustement).
 * Chef de dépôt / caissier : son dépôt. Super admin : celui demandé, ou le seul dépôt actif.
 */
async function operationLocation(req, conn, requested) {
  if (!isManager(req.user)) {
    if (!req.user.locationID) throw new HttpError(403, 'Aucun dépôt n’est attribué à votre compte.');
    return Number(req.user.locationID);
  }
  const id = parseId(requested);
  if (id) {
    const [rows] = await conn.query('SELECT locationID FROM Location WHERE locationID = ? AND isActive = TRUE', [id]);
    if (rows.length === 0) throw new HttpError(400, 'Dépôt introuvable ou fermé.');
    return id;
  }
  const [active] = await conn.query('SELECT locationID FROM Location WHERE isActive = TRUE ORDER BY locationID');
  if (active.length === 1) return Number(active[0].locationID);
  if (active.length === 0) throw new HttpError(400, 'Aucun dépôt ouvert.');
  throw new HttpError(400, 'Choisissez le dépôt concerné.');
}

async function insertMovement(conn, { itemID, batchID, locationID, quantity, movementType, movedBy, reason }) {
  await conn.query(
    'INSERT INTO StockMovement (itemID, batchID, fromLocationID, toLocationID, quantity, movementType, movedBy, reason, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
    [itemID, batchID, locationID, locationID, quantity, movementType, movedBy, reason, 'Completed']
  );
}

// ==================== AUTH ====================
const authLimiter = createRateLimiter({
  windowMs: 15 * 60 * 1000,
  max: 20,
  message: 'Trop de tentatives. Réessayez dans quelques minutes.',
});

function readToken(req) {
  const header = req.headers.authorization || '';
  return header.startsWith('Bearer ') ? header.slice(7) : null;
}

const authMiddleware = asyncHandler(async (req, res, next) => {
  const token = readToken(req);
  if (!token) throw new HttpError(401, 'Authentification requise.');
  let payload;
  try {
    payload = jwt.verify(token, config.jwtSecret);
  } catch {
    throw new HttpError(401, 'Session expirée. Veuillez vous reconnecter.');
  }
  // Un compte désactivé perd l'accès immédiatement.
  const [rows] = await pool.query(
    `SELECT a.adminID, a.userID, a.name, a.email, a.role, a.locationID, l.locationName
     FROM Admin a LEFT JOIN Location l ON l.locationID = a.locationID
     WHERE a.adminID = ? AND a.isActive = TRUE`,
    [payload.adminID]
  );
  if (rows.length === 0) throw new HttpError(401, 'Compte désactivé ou introuvable.');
  req.user = rows[0];
  next();
});

app.get(
  '/api/health',
  asyncHandler(async (req, res) => {
    try {
      await pool.query('SELECT 1');
      res.json({ success: true, app: 'KeclaSARL Yaoundé Jouvence', db: 'MySQL OK' });
    } catch (err) {
      console.error('[health]', err);
      res.status(500).json({ success: false, message: 'Base de données indisponible.' });
    }
  })
);

/**
 * Inscription :
 *  - si aucun compte n'existe encore, le premier compte est créé librement (installation) ;
 *  - ensuite, seul un administrateur connecté peut créer de nouveaux comptes.
 */
app.post(
  '/api/auth/register',
  authLimiter,
  asyncHandler(async (req, res) => {
    const userID = typeof req.body.userID === 'string' ? req.body.userID.trim() : '';
    const name = typeof req.body.name === 'string' ? req.body.name.trim() : '';
    const email = typeof req.body.email === 'string' ? req.body.email.trim() : '';
    const password = typeof req.body.password === 'string' ? req.body.password : '';
    if (!userID || !name || !email || password.length < 8) {
      throw new HttpError(400, 'Tous les champs sont requis (mot de passe min. 8 caractères).');
    }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) throw new HttpError(400, 'Email invalide.');

    // Qui fait la demande ? (facultatif : un admin connecté)
    let creator = null;
    const token = readToken(req);
    if (token) {
      try {
        const payload = jwt.verify(token, config.jwtSecret);
        const [rows] = await pool.query(
          "SELECT adminID, role, locationID FROM Admin WHERE adminID = ? AND isActive = TRUE AND role IN ('SUPER_ADMIN', 'ADMIN')",
          [payload.adminID]
        );
        creator = rows[0] || null;
      } catch {
        creator = null;
      }
    }

    const hash = await bcrypt.hash(password, 10);
    const user = await withTransaction(async (conn) => {
      const [[{ n }]] = await conn.query('SELECT COUNT(*) AS n FROM Admin FOR UPDATE');
      if (n > 0 && !creator) {
        throw new HttpError(403, 'Inscription fermée. Demandez à votre responsable de créer votre compte.');
      }
      // Le tout premier compte est le super admin. Ensuite :
      //  - le super admin crée n'importe quel rôle ;
      //  - un chef de dépôt ne crée que des caissiers, dans son dépôt.
      const role = n === 0 ? 'SUPER_ADMIN' : req.body.role || 'CAISSIER';
      if (!ROLES.includes(role)) throw new HttpError(400, 'Rôle invalide.');
      const creatorIsSuper = creator && creator.role === 'SUPER_ADMIN';
      if (creator && !creatorIsSuper && role !== 'CAISSIER') {
        throw new HttpError(403, 'Un chef de dépôt ne peut créer que des comptes caissiers.');
      }
      let locationID = null;
      if (role !== 'SUPER_ADMIN') {
        locationID = creator && !creatorIsSuper ? Number(creator.locationID) : parseId(req.body.locationID);
        if (!locationID) throw new HttpError(400, 'Choisissez le dépôt de ce compte.');
        const [loc] = await conn.query('SELECT locationID FROM Location WHERE locationID = ? AND isActive = TRUE', [locationID]);
        if (loc.length === 0) throw new HttpError(400, 'Dépôt introuvable ou fermé.');
      }
      const [existing] = await conn.query('SELECT adminID FROM Admin WHERE userID = ? OR email = ?', [userID, email]);
      if (existing.length > 0) throw new HttpError(409, 'Identifiant ou email déjà utilisé.');
      const [result] = await conn.query(
        'INSERT INTO Admin (userID, password, name, email, role, isActive, locationID) VALUES (?, ?, ?, ?, ?, TRUE, ?)',
        [userID, hash, name, email, role, locationID]
      );
      return { adminID: result.insertId, userID, name, email, role, locationID };
    });

    // Un admin qui crée un compte reste connecté sous son propre compte.
    if (creator) return res.json({ success: true, user });
    res.json({ success: true, token: signToken(user), user });
  })
);

app.post(
  '/api/auth/login',
  authLimiter,
  asyncHandler(async (req, res) => {
    const userID = typeof req.body.userID === 'string' ? req.body.userID.trim() : '';
    const password = typeof req.body.password === 'string' ? req.body.password : '';
    if (!userID || !password) throw new HttpError(400, 'Identifiant et mot de passe requis.');

    const [rows] = await pool.query('SELECT * FROM Admin WHERE userID = ? AND isActive = TRUE', [userID]);
    const admin = rows[0];
    const ok = admin ? await bcrypt.compare(password, admin.password) : false;
    if (!ok) throw new HttpError(401, 'Identifiant ou mot de passe incorrect.');

    await pool.query('UPDATE Admin SET lastLogin = CURRENT_TIMESTAMP WHERE adminID = ?', [admin.adminID]);
    const user = { adminID: admin.adminID, userID: admin.userID, name: admin.name, email: admin.email, role: admin.role };
    const [[loc]] = await pool.query('SELECT locationName FROM Location WHERE locationID = ?', [admin.locationID || 0]);
    res.json({
      success: true,
      token: signToken(user),
      user: { ...user, locationID: admin.locationID || null, locationName: loc ? loc.locationName : null },
    });
  })
);

app.get(
  '/api/auth/me',
  authMiddleware,
  asyncHandler(async (req, res) => {
    res.json({ success: true, user: req.user });
  })
);

// ==================== COMPTES UTILISATEURS ====================
function requireSuper(req, res, next) {
  if (!isSuper(req.user)) return next(new HttpError(403, 'Réservé au super admin.'));
  next();
}

function requireAdmin(req, res, next) {
  if (!canManageStaff(req.user)) return next(new HttpError(403, 'Réservé aux responsables.'));
  next();
}

app.get(
  '/api/users',
  authMiddleware,
  requireAdmin,
  asyncHandler(async (req, res) => {
    // Un chef de dépôt ne voit que les comptes de son dépôt.
    const own = !isSuper(req.user);
    const [users] = await pool.query(
      `SELECT a.adminID, a.userID, a.name, a.email, a.role, a.isActive, a.createdDate, a.lastLogin,
              a.locationID, l.locationName
       FROM Admin a LEFT JOIN Location l ON l.locationID = a.locationID
       ${own ? 'WHERE a.locationID = ?' : ''}
       ORDER BY a.isActive DESC, a.name`,
      own ? [req.user.locationID || 0] : []
    );
    res.json({
      success: true,
      users: users.map((u) => ({ ...u, isActive: Boolean(u.isActive) })),
    });
  })
);

/**
 * Modifier un compte : activer / désactiver (isActive) et/ou réinitialiser le mot de passe (password).
 * On ne peut pas se désactiver soi-même, ni désactiver le dernier administrateur actif.
 */
app.patch(
  '/api/users/:id',
  authMiddleware,
  requireAdmin,
  asyncHandler(async (req, res) => {
    const id = parseId(req.params.id);
    if (!id) throw new HttpError(400, 'Compte invalide.');
    const hasActive = typeof req.body.isActive === 'boolean';
    const hasPassword = req.body.password !== undefined;
    const hasRole = req.body.role !== undefined;
    if (!hasActive && !hasPassword && !hasRole) throw new HttpError(400, 'Rien à modifier.');
    if (hasRole && !ROLES.includes(req.body.role)) throw new HttpError(400, 'Rôle invalide.');
    if (hasPassword && (typeof req.body.password !== 'string' || req.body.password.length < 8)) {
      throw new HttpError(400, 'Le mot de passe doit contenir au moins 8 caractères.');
    }
    const hash = hasPassword ? await bcrypt.hash(req.body.password, 10) : null;

    const user = await withTransaction(async (conn) => {
      const [rows] = await conn.query('SELECT adminID, role, isActive, locationID FROM Admin WHERE adminID = ? FOR UPDATE', [id]);
      if (rows.length === 0) throw new HttpError(404, 'Compte introuvable.');
      const target = rows[0];

      const isSelf = id === Number(req.user.adminID);
      // Un chef de dépôt n'agit que sur les caissiers de son dépôt (activer, mot de passe).
      if (!isSuper(req.user)) {
        const sameDepot = Number(target.locationID) === Number(req.user.locationID);
        if (!sameDepot) throw new HttpError(404, 'Compte introuvable.');
        if (hasRole) throw new HttpError(403, 'Seul le super admin peut changer un rôle.');
        if (!isSelf && target.role !== 'CAISSIER') throw new HttpError(403, 'Vous ne pouvez gérer que les caissiers.');
      }
      const deactivating = hasActive && req.body.isActive === false && target.isActive;
      const demoting = hasRole && req.body.role !== 'SUPER_ADMIN' && target.role === 'SUPER_ADMIN';
      if (deactivating && isSelf) throw new HttpError(400, 'Vous ne pouvez pas désactiver votre propre compte.');
      if (demoting && isSelf) throw new HttpError(400, 'Vous ne pouvez pas retirer votre propre rôle de super admin.');
      if ((deactivating || demoting) && target.role === 'SUPER_ADMIN' && target.isActive) {
        const [[{ n }]] = await conn.query(
          "SELECT COUNT(*) AS n FROM Admin WHERE role = 'SUPER_ADMIN' AND isActive = TRUE FOR UPDATE"
        );
        if (n <= 1) throw new HttpError(400, 'Il doit rester au moins un super admin actif.');
      }

      if (hasRole) {
        let locationID = null;
        if (req.body.role !== 'SUPER_ADMIN') {
          locationID = parseId(req.body.locationID);
          if (!locationID) throw new HttpError(400, 'Choisissez le dépôt de ce compte.');
          const [loc] = await conn.query('SELECT locationID FROM Location WHERE locationID = ? AND isActive = TRUE', [locationID]);
          if (loc.length === 0) throw new HttpError(400, 'Dépôt introuvable ou fermé.');
        }
        await conn.query('UPDATE Admin SET role = ?, locationID = ? WHERE adminID = ?', [req.body.role, locationID, id]);
      }
      if (hasActive) await conn.query('UPDATE Admin SET isActive = ? WHERE adminID = ?', [req.body.isActive, id]);
      if (hash) await conn.query('UPDATE Admin SET password = ? WHERE adminID = ?', [hash, id]);

      const [[updated]] = await conn.query(
        `SELECT a.adminID, a.userID, a.name, a.email, a.role, a.isActive, a.createdDate, a.lastLogin,
                a.locationID, l.locationName
         FROM Admin a LEFT JOIN Location l ON l.locationID = a.locationID
         WHERE a.adminID = ?`,
        [id]
      );
      return { ...updated, isActive: Boolean(updated.isActive) };
    });
    res.json({ success: true, user });
  })
);

// ==================== DÉPÔTS ====================
app.get(
  '/api/locations',
  authMiddleware,
  asyncHandler(async (req, res) => {
    // Super admin : tous. Chef de dépôt : le sien + les autres dépôts ouverts (pour les transferts).
    // Caissier : le sien.
    const own = req.user.locationID || 0;
    const where = isSuper(req.user)
      ? ''
      : req.user.role === 'ADMIN'
      ? 'WHERE l.locationID = ? OR l.isActive = TRUE'
      : 'WHERE l.locationID = ?';
    const [rows] = await pool.query(
      `SELECT l.locationID, l.locationName, l.address, l.phone, l.isActive,
              (SELECT COALESCE(SUM(s.quantity), 0) FROM Stock s WHERE s.locationID = l.locationID) AS totalUnits,
              (SELECT COUNT(*) FROM Admin a WHERE a.locationID = l.locationID AND a.isActive = TRUE) AS staffCount
       FROM Location l ${where}
       ORDER BY l.isActive DESC, l.locationName`,
      isSuper(req.user) ? [] : [own]
    );
    // Les chiffres des autres dépôts restent réservés au super admin.
    if (!isSuper(req.user)) {
      for (const r of rows) {
        if (Number(r.locationID) !== Number(own)) {
          r.totalUnits = 0;
          r.staffCount = 0;
          r.address = null;
          r.phone = null;
        }
      }
    }
    res.json({
      success: true,
      locations: rows.map((r) => ({
        ...r,
        isActive: Boolean(r.isActive),
        totalUnits: Number(r.totalUnits || 0),
        staffCount: Number(r.staffCount || 0),
      })),
    });
  })
);

function parseLocationBody(body = {}, partial = false) {
  const out = {};
  if (!partial || body.locationName !== undefined) {
    const name = typeof body.locationName === 'string' ? body.locationName.trim().slice(0, 100) : '';
    if (!name) throw new HttpError(400, 'Le nom du dépôt est obligatoire.');
    out.locationName = name;
  }
  if (body.address !== undefined) out.address = typeof body.address === 'string' ? body.address.trim().slice(0, 500) : null;
  if (body.phone !== undefined) out.phone = typeof body.phone === 'string' ? body.phone.trim().slice(0, 20) : null;
  return out;
}

app.post(
  '/api/locations',
  authMiddleware,
  requireSuper,
  asyncHandler(async (req, res) => {
    const data = parseLocationBody(req.body);
    const [dupes] = await pool.query('SELECT locationID FROM Location WHERE LOWER(locationName) = LOWER(?)', [data.locationName]);
    if (dupes.length > 0) throw new HttpError(409, 'Un dépôt porte déjà ce nom.');
    const [result] = await pool.query(
      'INSERT INTO Location (locationName, locationType, address, phone) VALUES (?, ?, ?, ?)',
      [data.locationName, 'Dépôt', data.address || null, data.phone || null]
    );
    res.json({ success: true, locationID: result.insertId });
  })
);

/** Renommer, changer l'adresse / le téléphone, fermer ou rouvrir un dépôt. */
app.patch(
  '/api/locations/:id',
  authMiddleware,
  requireSuper,
  asyncHandler(async (req, res) => {
    const id = parseId(req.params.id);
    if (!id) throw new HttpError(400, 'Dépôt invalide.');
    const data = parseLocationBody(req.body, true);
    const hasActive = typeof req.body.isActive === 'boolean';
    if (Object.keys(data).length === 0 && !hasActive) throw new HttpError(400, 'Rien à modifier.');

    await withTransaction(async (conn) => {
      const [rows] = await conn.query('SELECT locationID, isActive FROM Location WHERE locationID = ? FOR UPDATE', [id]);
      if (rows.length === 0) throw new HttpError(404, 'Dépôt introuvable.');

      if (data.locationName) {
        const [dupes] = await conn.query(
          'SELECT locationID FROM Location WHERE LOWER(locationName) = LOWER(?) AND locationID <> ?',
          [data.locationName, id]
        );
        if (dupes.length > 0) throw new HttpError(409, 'Un dépôt porte déjà ce nom.');
      }

      if (hasActive && req.body.isActive === false && rows[0].isActive) {
        const [[{ open }]] = await conn.query('SELECT COUNT(*) AS open FROM Location WHERE isActive = TRUE');
        if (open <= 1) throw new HttpError(400, 'Impossible de fermer le dernier dépôt ouvert.');
        const [[{ units }]] = await conn.query('SELECT COALESCE(SUM(quantity), 0) AS units FROM Stock WHERE locationID = ?', [id]);
        if (Number(units) > 0) throw new HttpError(400, `Ce dépôt contient encore ${units} unité(s). Transférez ou sortez le stock d’abord.`);
        const [[{ staff }]] = await conn.query('SELECT COUNT(*) AS staff FROM Admin WHERE locationID = ? AND isActive = TRUE', [id]);
        if (Number(staff) > 0) throw new HttpError(400, 'Des caissiers sont encore rattachés à ce dépôt. Changez leur dépôt d’abord.');
      }

      const fields = [];
      const params = [];
      for (const [k, v] of Object.entries(data)) {
        fields.push(`${k} = ?`);
        params.push(v);
      }
      if (hasActive) {
        fields.push('isActive = ?');
        params.push(req.body.isActive);
      }
      await conn.query(`UPDATE Location SET ${fields.join(', ')} WHERE locationID = ?`, [...params, id]);
    });
    res.json({ success: true });
  })
);

// ==================== DASHBOARD & ITEMS ====================
app.get(
  '/api/dashboard',
  authMiddleware,
  asyncHandler(async (req, res) => {
    const locationID = scopeLocation(req);
    const [items] = await pool.query(
      `
      SELECT i.itemID, i.categoryID, c.categoryName, i.itemName, i.description, i.barcode,
             i.unitPrice, i.unit, i.reorderLevel, COALESCE(SUM(s.quantity), 0) AS currentStock
      FROM Item i
      LEFT JOIN Category c ON i.categoryID = c.categoryID
      LEFT JOIN Stock s ON i.itemID = s.itemID ${locationID ? 'AND s.locationID = ?' : ''}
      WHERE i.isActive = TRUE
      GROUP BY i.itemID
      ORDER BY i.itemName ASC
    `,
      locationID ? [locationID] : []
    );

    // Stock de chaque produit dans chaque dépôt visible : { itemID: { locationID: quantité } }.
    const [perLoc] = await pool.query(
      `SELECT itemID, locationID, COALESCE(SUM(quantity), 0) AS qty FROM Stock
       ${isManager(req.user) ? '' : 'WHERE locationID = ?'}
       GROUP BY itemID, locationID`,
      isManager(req.user) ? [] : [req.user.locationID]
    );
    const byItem = new Map();
    for (const r of perLoc) {
      const key = Number(r.itemID);
      if (!byItem.has(key)) byItem.set(key, {});
      byItem.get(key)[r.locationID] = Number(r.qty || 0);
    }
    for (const it of items) {
      it.currentStock = Number(it.currentStock || 0);
      it.stockByLocation = byItem.get(Number(it.itemID)) || {};
    }
    const totalItems = items.length;
    const totalUnits = items.reduce((sum, it) => sum + Number(it.currentStock || 0), 0);
    const totalValue = items.reduce((sum, it) => sum + Number(it.currentStock || 0) * Number(it.unitPrice || 0), 0);
    const lowStockItems = items.filter((it) => Number(it.currentStock) <= Number(it.reorderLevel)).length;

    res.json({ success: true, summary: { totalItems, totalUnits, totalValue, lowStockItems }, items });
  })
);

app.get(
  '/api/categories',
  authMiddleware,
  asyncHandler(async (req, res) => {
    const [rows] = await pool.query('SELECT * FROM Category WHERE isActive = TRUE ORDER BY categoryName');
    res.json({ success: true, categories: rows });
  })
);

app.post(
  '/api/categories',
  authMiddleware,
  requireSuper,
  asyncHandler(async (req, res) => {
    const categoryName = typeof req.body.categoryName === 'string' ? req.body.categoryName.trim() : '';
    if (!categoryName) throw new HttpError(400, 'Nom de catégorie requis.');
    const [existing] = await pool.query('SELECT categoryID FROM Category WHERE categoryName = ?', [categoryName]);
    if (existing.length > 0) throw new HttpError(409, 'Cette catégorie existe déjà.');
    const [result] = await pool.query('INSERT INTO Category (categoryName, description) VALUES (?, ?)', [
      categoryName,
      typeof req.body.description === 'string' ? req.body.description.trim() : '',
    ]);
    res.json({ success: true, categoryID: result.insertId });
  })
);

app.post(
  '/api/items',
  authMiddleware,
  requireSuper,
  asyncHandler(async (req, res) => {
    const data = parseItemRequest(req.body);
    const itemID = await withTransaction(async (conn) => {
      const locationID = await operationLocation(req, conn, req.body.locationID);
      const [dupes] = await conn.query(
        'SELECT itemID FROM Item WHERE isActive = TRUE AND LOWER(itemName) = LOWER(?) AND LOWER(unit) = LOWER(?)',
        [data.itemName, data.unit]
      );
      if (dupes.length > 0) throw new HttpError(409, `${data.itemName} (${data.unit}) existe déjà.`);

      const categoryID = await findOrCreateCategory(conn, data.categoryName);
      const [itemRes] = await conn.query(
        'INSERT INTO Item (categoryID, itemName, description, unitPrice, unit, reorderLevel, isActive) VALUES (?, ?, ?, ?, ?, ?, TRUE)',
        [categoryID, data.itemName, data.description, data.unitPrice, data.unit, data.reorderLevel]
      );
      const created = await createBatchAndStock(conn, itemRes.insertId, locationID, data.initialStock, data.unitPrice);
      if (data.initialStock > 0) {
        await insertMovement(conn, {
          itemID: itemRes.insertId,
          batchID: created.batchID,
          locationID: created.locationID,
          quantity: data.initialStock,
          movementType: 'Entrée',
          movedBy: actorName(req),
          reason: '[Entrée] Stock initial',
        });
      }
      return itemRes.insertId;
    });
    res.json({ success: true, itemID });
  })
);

app.put(
  '/api/items/:id',
  authMiddleware,
  requireSuper,
  asyncHandler(async (req, res) => {
    const id = parseId(req.params.id);
    if (!id) throw new HttpError(400, 'Identifiant produit invalide.');
    const data = parseItemRequest(req.body);

    await withTransaction(async (conn) => {
      const [found] = await conn.query('SELECT itemID FROM Item WHERE itemID = ? AND isActive = TRUE FOR UPDATE', [id]);
      if (found.length === 0) throw new HttpError(404, 'Produit introuvable.');

      const [dupes] = await conn.query(
        'SELECT itemID FROM Item WHERE isActive = TRUE AND itemID <> ? AND LOWER(itemName) = LOWER(?) AND LOWER(unit) = LOWER(?)',
        [id, data.itemName, data.unit]
      );
      if (dupes.length > 0) throw new HttpError(409, `${data.itemName} (${data.unit}) existe déjà.`);

      const fields = ['itemName = ?', 'unitPrice = ?', 'unit = ?', 'reorderLevel = ?', 'description = ?'];
      const params = [data.itemName, data.unitPrice, data.unit, data.reorderLevel, data.description];
      if (data.categoryName) {
        fields.unshift('categoryID = ?');
        params.unshift(await findOrCreateCategory(conn, data.categoryName));
      }
      await conn.query(`UPDATE Item SET ${fields.join(', ')} WHERE itemID = ?`, [...params, id]);
    });
    res.json({ success: true });
  })
);

app.delete(
  '/api/items/:id',
  authMiddleware,
  requireSuper,
  asyncHandler(async (req, res) => {
    const id = parseId(req.params.id);
    if (!id) throw new HttpError(400, 'Identifiant produit invalide.');
    const [result] = await pool.query('UPDATE Item SET isActive = FALSE WHERE itemID = ? AND isActive = TRUE', [id]);
    if (result.affectedRows === 0) throw new HttpError(404, 'Produit introuvable.');
    res.json({ success: true });
  })
);

app.post(
  '/api/stock/adjust',
  authMiddleware,
  requireAdmin,
  asyncHandler(async (req, res) => {
    const { itemID, change, movementType, reason } = parseAdjustRequest(req.body);
    const actor = actorName(req);

    const result = await withTransaction(async (conn) => {
      const locationID = await operationLocation(req, conn, req.body.locationID);
      // Ordre des verrous : Item puis Stock (identique aux ventes, évite les interblocages).
      const [itemRows] = await conn.query(
        'SELECT itemID, unitPrice FROM Item WHERE itemID = ? AND isActive = TRUE FOR UPDATE',
        [itemID]
      );
      if (itemRows.length === 0) throw new HttpError(404, 'Produit introuvable.');

      const [stocks] = await conn.query(
        'SELECT stockID, batchID, locationID, quantity FROM Stock WHERE itemID = ? AND locationID = ? ORDER BY stockID ASC FOR UPDATE',
        [itemID, locationID]
      );
      const previousStock = stocks.reduce((s, r) => s + Number(r.quantity || 0), 0);

      // Liste des lignes touchées : [{ batchID, locationID, quantity (signée) }]
      const touched = [];
      if (change > 0) {
        if (stocks.length === 0) {
          const created = await createBatchAndStock(conn, itemID, locationID, change, itemRows[0].unitPrice);
          touched.push({ batchID: created.batchID, locationID: created.locationID, quantity: change });
        } else {
          const row = stocks[0];
          await conn.query('UPDATE Stock SET quantity = quantity + ?, lastUpdated = CURRENT_TIMESTAMP WHERE stockID = ?', [
            change,
            row.stockID,
          ]);
          touched.push({ batchID: row.batchID, locationID: row.locationID, quantity: change });
        }
      } else {
        const plan = allocateExit(stocks, -change);
        for (const p of plan) {
          await conn.query('UPDATE Stock SET quantity = ?, lastUpdated = CURRENT_TIMESTAMP WHERE stockID = ?', [
            p.newQuantity,
            p.stockID,
          ]);
          touched.push({ batchID: p.batchID, locationID: p.locationID, quantity: -p.take });
        }
      }

      for (const t of touched) {
        await conn.query(
          'INSERT INTO StockAdjustment (itemID, batchID, locationID, quantityChange, adjustmentType, reason, adjustedBy, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
          [itemID, t.batchID, t.locationID, t.quantity, movementType, reason, actor, 'Completed']
        );
        await insertMovement(conn, {
          itemID,
          batchID: t.batchID,
          locationID: t.locationID,
          quantity: Math.abs(t.quantity),
          movementType,
          movedBy: actor,
          reason: `[${movementType}] ${reason}`,
        });
      }

      return { previousStock, newStock: previousStock + change, locationID };
    });

    res.json({ success: true, ...result });
  })
);

/** Transfert de stock d'un dépôt à un autre (FIFO sur les lots du dépôt de départ). */
app.post(
  '/api/stock/transfer',
  authMiddleware,
  requireAdmin,
  asyncHandler(async (req, res) => {
    const itemID = parseId(req.body.itemID);
    const fromID = parseId(req.body.fromLocationID);
    const toID = parseId(req.body.toLocationID);
    const quantity = Number(req.body.quantity);
    const note = typeof req.body.reason === 'string' ? req.body.reason.trim().slice(0, 300) : '';
    if (!itemID) throw new HttpError(400, 'Produit requis.');
    if (!fromID || !toID) throw new HttpError(400, 'Choisissez le dépôt de départ et le dépôt d’arrivée.');
    if (fromID === toID) throw new HttpError(400, 'Les deux dépôts doivent être différents.');
    if (!isSuper(req.user) && fromID !== Number(req.user.locationID)) {
      throw new HttpError(403, 'Vous ne pouvez transférer que depuis votre dépôt.');
    }
    if (!Number.isInteger(quantity) || quantity <= 0) throw new HttpError(400, 'La quantité doit être un entier positif.');
    const actor = actorName(req);

    const result = await withTransaction(async (conn) => {
      const [itemRows] = await conn.query('SELECT itemID FROM Item WHERE itemID = ? AND isActive = TRUE FOR UPDATE', [itemID]);
      if (itemRows.length === 0) throw new HttpError(404, 'Produit introuvable.');
      const [locs] = await conn.query(
        'SELECT locationID, locationName FROM Location WHERE locationID IN (?, ?) AND isActive = TRUE',
        [fromID, toID]
      );
      if (locs.length !== 2) throw new HttpError(400, 'Dépôt introuvable ou fermé.');
      const names = new Map(locs.map((l) => [Number(l.locationID), l.locationName]));

      const [stocks] = await conn.query(
        'SELECT stockID, batchID, locationID, quantity FROM Stock WHERE itemID = ? AND locationID = ? ORDER BY stockID ASC FOR UPDATE',
        [itemID, fromID]
      );
      const plan = allocateExit(stocks, quantity);
      const reason = `Transfert ${names.get(fromID)} → ${names.get(toID)}${note ? ` : ${note}` : ''}`;
      for (const p of plan) {
        await conn.query('UPDATE Stock SET quantity = ?, lastUpdated = CURRENT_TIMESTAMP WHERE stockID = ?', [p.newQuantity, p.stockID]);
        await conn.query(
          `INSERT INTO Stock (itemID, batchID, locationID, quantity, status) VALUES (?, ?, ?, ?, 'Available')
           ON DUPLICATE KEY UPDATE quantity = quantity + VALUES(quantity), lastUpdated = CURRENT_TIMESTAMP`,
          [itemID, p.batchID, toID, p.take]
        );
        await conn.query(
          'INSERT INTO StockMovement (itemID, batchID, fromLocationID, toLocationID, quantity, movementType, movedBy, reason, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
          [itemID, p.batchID, fromID, toID, p.take, 'Transfert', actor, reason, 'Completed']
        );
      }
      return { quantity };
    });
    res.json({ success: true, ...result });
  })
);

// ==================== SALES & INVOICES ====================
app.get(
  '/api/sales',
  authMiddleware,
  asyncHandler(async (req, res) => {
    // Pagination : ?limit=50&offset=0 ; recherche : ?q=nom client ou numéro (FAC-12, 12).
    const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 50, 1), 200);
    const offset = Math.max(parseInt(req.query.offset, 10) || 0, 0);
    const q = typeof req.query.q === 'string' ? req.query.q.trim().slice(0, 100) : '';

    const where = [];
    const params = [];
    const locationID = scopeLocation(req);
    if (locationID) {
      where.push('so.locationID = ?');
      params.push(locationID);
    }
    if (q) {
      const num = q.replace(/^fac-?/i, '');
      if (/^\d+$/.test(num)) {
        where.push('(so.salesOrderID = ? OR c.customerName LIKE ? OR c.phone LIKE ?)');
        params.push(Number(num), `%${q}%`, `%${num}%`);
      } else {
        where.push('(c.customerName LIKE ? OR c.phone LIKE ?)');
        params.push(`%${q}%`, `%${q}%`);
      }
    }

    const [orders] = await pool.query(
      `
      SELECT so.salesOrderID, so.orderDate, so.subtotal, so.discount, so.totalAmount,
             so.status, so.createdBy, so.notes, c.customerName, c.phone,
             so.locationID, l.locationName,
             inv.invoiceID, COALESCE(inv.status, so.status) AS paymentStatus
      FROM SalesOrder so
      JOIN Customer c ON so.customerID = c.customerID
      LEFT JOIN Location l ON so.locationID = l.locationID
      LEFT JOIN Invoice inv ON so.salesOrderID = inv.salesOrderID
      ${where.length ? `WHERE ${where.join(' AND ')}` : ''}
      ORDER BY so.orderDate DESC, so.salesOrderID DESC
      LIMIT ? OFFSET ?
    `,
      [...params, limit + 1, offset]
    );
    const hasMore = orders.length > limit;
    res.json({ success: true, orders: orders.slice(0, limit), hasMore });
  })
);

app.get(
  '/api/sales/:id',
  authMiddleware,
  asyncHandler(async (req, res) => {
    const id = parseId(req.params.id);
    if (!id) throw new HttpError(400, 'Numéro de facture invalide.');
    const [orders] = await pool.query(
      `
      SELECT so.*, c.customerName, c.phone, c.address,
             l.locationName, l.address AS locationAddress, l.phone AS locationPhone,
             inv.invoiceID, COALESCE(inv.status, so.status) AS paymentStatus,
             inv.amountPaid, inv.balance
      FROM SalesOrder so
      JOIN Customer c ON so.customerID = c.customerID
      LEFT JOIN Location l ON so.locationID = l.locationID
      LEFT JOIN Invoice inv ON so.salesOrderID = inv.salesOrderID
      WHERE so.salesOrderID = ?
    `,
      [id]
    );
    if (orders.length === 0) throw new HttpError(404, 'Facture introuvable.');
    // Un caissier ne voit que les factures de son dépôt.
    if (!isManager(req.user) && Number(orders[0].locationID) !== Number(req.user.locationID)) {
      throw new HttpError(404, 'Facture introuvable.');
    }

    const [items] = await pool.query(
      `
      SELECT soi.*, i.itemName, i.unit
      FROM SalesOrderItem soi
      JOIN Item i ON soi.itemID = i.itemID
      WHERE soi.salesOrderID = ?
    `,
      [id]
    );
    res.json({ success: true, order: orders[0], items });
  })
);

app.post(
  '/api/sales',
  authMiddleware,
  asyncHandler(async (req, res) => {
    const sale = parseSaleRequest(req.body);
    const actor = actorName(req);

    const result = await withTransaction(async (conn) => {
      const locationID = await operationLocation(req, conn, req.body.locationID);
      const ids = sale.lines.map((l) => l.itemID);

      // 1. Verrouiller les produits et relire les prix en base (jamais ceux du client).
      const [itemRows] = await conn.query(
        'SELECT itemID, itemName, unit, unitPrice FROM Item WHERE itemID IN (?) AND isActive = TRUE ORDER BY itemID FOR UPDATE',
        [ids]
      );
      const itemsById = new Map(itemRows.map((r) => [Number(r.itemID), r]));
      const missing = ids.filter((id) => !itemsById.has(id));
      if (missing.length > 0) throw new HttpError(400, 'Un produit de la facture n’existe plus. Actualisez la liste.');

      // 2. Verrouiller le stock et vérifier qu'il suffit pour chaque ligne.
      const [stockRows] = await conn.query(
        'SELECT stockID, itemID, batchID, locationID, quantity FROM Stock WHERE itemID IN (?) AND locationID = ? ORDER BY itemID, stockID FOR UPDATE',
        [ids, locationID]
      );
      const plans = new Map();
      for (const line of sale.lines) {
        const rows = stockRows.filter((s) => Number(s.itemID) === line.itemID);
        const item = itemsById.get(line.itemID);
        try {
          plans.set(line.itemID, allocateExit(rows, line.quantity));
        } catch (err) {
          if (err instanceof HttpError) {
            const available = rows.reduce((s, r) => s + Number(r.quantity || 0), 0);
            throw new HttpError(
              400,
              `Stock insuffisant pour ${item.itemName} (${item.unit}) : disponible ${available}, demandé ${line.quantity}.`
            );
          }
          throw err;
        }
      }

      // 3. Montants calculés côté serveur.
      const subtotal = sale.lines.reduce((s, l) => s + l.quantity * Number(itemsById.get(l.itemID).unitPrice), 0);
      if (sale.discount > subtotal) throw new HttpError(400, 'La remise dépasse le montant de la facture.');
      const totalAmount = subtotal - sale.discount;

      // 4. Client : même nom ET même téléphone = même client.
      const [custRows] = await conn.query(
        'SELECT customerID FROM Customer WHERE customerName = ? AND phone <=> ? ORDER BY customerID LIMIT 1',
        [sale.customerName, sale.customerPhone]
      );
      let customerID;
      if (custRows.length > 0) {
        customerID = custRows[0].customerID;
      } else {
        const [cRes] = await conn.query(
          'INSERT INTO Customer (customerName, contactPerson, phone, address, customerType) VALUES (?, ?, ?, ?, ?)',
          [sale.customerName, sale.customerName, sale.customerPhone, null, 'Individual']
        );
        customerID = cRes.insertId;
      }

      const [soRes] = await conn.query(
        'INSERT INTO SalesOrder (customerID, subtotal, tax, discount, totalAmount, status, createdBy, notes, locationID) VALUES (?, ?, 0, ?, ?, ?, ?, ?, ?)',
        [customerID, subtotal, sale.discount, totalAmount, 'Completed', actor, sale.notes, locationID]
      );
      const salesOrderID = soRes.insertId;

      // 5. Lignes de facture + sorties de stock.
      for (const line of sale.lines) {
        const item = itemsById.get(line.itemID);
        const unitPrice = Number(item.unitPrice);
        const plan = plans.get(line.itemID);
        await conn.query(
          'INSERT INTO SalesOrderItem (salesOrderID, itemID, batchID, quantity, unitPrice, discount, totalPrice) VALUES (?, ?, ?, ?, ?, 0, ?)',
          [salesOrderID, line.itemID, plan[0].batchID, line.quantity, unitPrice, line.quantity * unitPrice]
        );
        for (const p of plan) {
          await conn.query('UPDATE Stock SET quantity = ?, lastUpdated = CURRENT_TIMESTAMP WHERE stockID = ?', [
            p.newQuantity,
            p.stockID,
          ]);
          await insertMovement(conn, {
            itemID: line.itemID,
            batchID: p.batchID,
            locationID: p.locationID,
            quantity: p.take,
            movementType: 'Vente',
            movedBy: actor,
            reason: `Vente #FAC-${salesOrderID}`,
          });
        }
      }

      await conn.query(
        'INSERT INTO Invoice (salesOrderID, customerID, dueDate, subtotal, tax, totalAmount, amountPaid, balance, status) VALUES (?, ?, CURDATE(), ?, 0, ?, ?, 0, ?)',
        [salesOrderID, customerID, subtotal, totalAmount, totalAmount, 'Paid']
      );

      return { salesOrderID, totalAmount, locationID };
    });

    res.json({ success: true, ...result, customerName: sale.customerName });
  })
);

// ==================== EXCEL EXPORT DATA ====================
app.get(
  '/api/exports/data',
  authMiddleware,
  requireAdmin,
  asyncHandler(async (req, res) => {
    const locationID = scopeLocation(req);
    const startDate = typeof req.query.startDate === 'string' ? req.query.startDate : '';
    const endDate = typeof req.query.endDate === 'string' ? req.query.endDate : '';
    const categoryName = typeof req.query.categoryName === 'string' ? req.query.categoryName.trim() : '';
    const itemID = parseId(req.query.itemID);

    if (startDate && !isValidDate(startDate)) {
      throw new HttpError(400, 'Format de date de début invalide (AAAA-MM-JJ).');
    }
    if (endDate && !isValidDate(endDate)) {
      throw new HttpError(400, 'Format de date de fin invalide (AAAA-MM-JJ).');
    }
    if (startDate && endDate && startDate > endDate) {
      throw new HttpError(400, 'La date de début doit précéder la date de fin.');
    }

    const itemWhere = ['i.isActive = TRUE'];
    const itemParams = [];
    if (categoryName) {
      itemWhere.push('c.categoryName = ?');
      itemParams.push(categoryName);
    }
    if (itemID) {
      itemWhere.push('i.itemID = ?');
      itemParams.push(itemID);
    }

    const [catalogueRows] = await pool.query(
      `
      SELECT i.itemID, i.itemName, c.categoryName, i.unit, i.unitPrice, i.reorderLevel,
             COALESCE(SUM(s.quantity), 0) AS currentStock
      FROM Item i
      JOIN Category c ON i.categoryID = c.categoryID
      LEFT JOIN Stock s ON i.itemID = s.itemID ${locationID ? 'AND s.locationID = ?' : ''}
      WHERE ${itemWhere.join(' AND ')}
      GROUP BY i.itemID, i.itemName, c.categoryName, i.unit, i.unitPrice, i.reorderLevel
      ORDER BY c.categoryName ASC, i.itemName ASC
    `,
      locationID ? [locationID, ...itemParams] : itemParams
    );

    const catalogue = catalogueRows.map((r) => ({
      itemID: r.itemID,
      itemName: r.itemName,
      categoryName: r.categoryName,
      unit: r.unit,
      unitPrice: Number(r.unitPrice),
    }));

    const inventory = catalogueRows.map((r) => {
      const qty = Number(r.currentStock || 0);
      const reorder = Number(r.reorderLevel || 0);
      return {
        itemID: r.itemID,
        itemName: r.itemName,
        categoryName: r.categoryName,
        currentStock: qty,
        unit: r.unit,
        reorderLevel: reorder,
        status: qty <= 0 ? 'Rupture' : qty <= reorder ? 'Stock Faible' : 'Disponible',
      };
    });

    // Stock actuel par produit, pour reconstituer stock avant / après chaque mouvement.
    const [allStocks] = await pool.query(
      `SELECT itemID, COALESCE(SUM(quantity), 0) AS currentStock FROM Stock
       ${locationID ? 'WHERE locationID = ?' : ''} GROUP BY itemID`,
      locationID ? [locationID] : []
    );
    const stockMap = new Map(allStocks.map((s) => [Number(s.itemID), Number(s.currentStock || 0)]));

    const movWhere = ['1=1'];
    const movParams = [];
    if (locationID) {
      movWhere.push('(sm.fromLocationID = ? OR sm.toLocationID = ?)');
      movParams.push(locationID, locationID);
    }
    if (categoryName) {
      movWhere.push('c.categoryName = ?');
      movParams.push(categoryName);
    }
    if (itemID) {
      movWhere.push('sm.itemID = ?');
      movParams.push(itemID);
    }

    const [rawMovements] = await pool.query(
      `
      SELECT sm.movementID, sm.itemID, sm.quantity, sm.movementType, sm.movementDate, sm.movedBy, sm.reason,
             sm.fromLocationID, sm.toLocationID, i.itemName, i.unit, c.categoryName
      FROM StockMovement sm
      JOIN Item i ON sm.itemID = i.itemID
      JOIN Category c ON i.categoryID = c.categoryID
      WHERE ${movWhere.join(' AND ')}
      ORDER BY sm.movementDate DESC, sm.movementID DESC
    `,
      movParams
    );

    const runningByItem = new Map(stockMap);
    const enrichedMovements = rawMovements.map((m) => {
      const id = Number(m.itemID);
      const qty = Number(m.quantity || 0);
      const movementType = classifyMovement(m.movementType, m.reason);
      // Transfert : neutre pour l'ensemble des dépôts, + ou - pour un dépôt donné.
      let signedDelta;
      if (movementType === 'Transfert') {
        signedDelta = !locationID ? 0 : Number(m.toLocationID) === locationID ? qty : -qty;
      } else {
        signedDelta = movementType === 'Entrée' ? qty : -qty;
      }

      const resultingStock = runningByItem.has(id) ? runningByItem.get(id) : 0;
      const previousStock = Math.max(0, resultingStock - signedDelta);
      runningByItem.set(id, previousStock);

      return {
        movementID: m.movementID,
        movementDate: m.movementDate,
        itemID: id,
        itemName: m.itemName,
        categoryName: m.categoryName,
        movementType,
        quantity: qty,
        previousStock,
        resultingStock,
        reason: m.reason || '',
        movedBy: m.movedBy || '',
      };
    });

    const movements = enrichedMovements.filter((m) => {
      const d = new Date(m.movementDate).toISOString().slice(0, 10);
      if (startDate && d < startDate) return false;
      if (endDate && d > endDate) return false;
      return true;
    });

    const salesWhere = ['1=1'];
    const salesParams = [];
    if (locationID) {
      salesWhere.push('so.locationID = ?');
      salesParams.push(locationID);
    }
    if (startDate) {
      salesWhere.push('DATE(so.orderDate) >= ?');
      salesParams.push(startDate);
    }
    if (endDate) {
      salesWhere.push('DATE(so.orderDate) <= ?');
      salesParams.push(endDate);
    }
    if (categoryName) {
      salesWhere.push('cat.categoryName = ?');
      salesParams.push(categoryName);
    }
    if (itemID) {
      salesWhere.push('soi.itemID = ?');
      salesParams.push(itemID);
    }

    const [saleLines] = await pool.query(
      `
      SELECT so.salesOrderID, so.orderDate, so.subtotal, so.discount, so.totalAmount,
             c.customerName, COALESCE(inv.status, so.status) AS paymentStatus,
             soi.itemID, soi.quantity, soi.unitPrice, soi.totalPrice,
             i.itemName, i.unit, cat.categoryName
      FROM SalesOrder so
      JOIN Customer c ON so.customerID = c.customerID
      LEFT JOIN Invoice inv ON so.salesOrderID = inv.salesOrderID
      JOIN SalesOrderItem soi ON so.salesOrderID = soi.salesOrderID
      JOIN Item i ON soi.itemID = i.itemID
      JOIN Category cat ON i.categoryID = cat.categoryID
      WHERE ${salesWhere.join(' AND ')}
      ORDER BY so.orderDate DESC, so.salesOrderID DESC
    `,
      salesParams
    );

    const salesMap = new Map();
    const byDayMap = new Map();
    const byProductMap = new Map();
    const byCategoryMap = new Map();

    for (const line of saleLines) {
      const soId = Number(line.salesOrderID);
      if (!salesMap.has(soId)) {
        salesMap.set(soId, {
          salesOrderID: soId,
          orderDate: line.orderDate,
          customerName: line.customerName,
          products: [],
          totalQuantity: 0,
          subtotal: Number(line.subtotal || 0),
          discount: Number(line.discount || 0),
          totalAmount: Number(line.totalAmount || 0),
          paymentStatus: line.paymentStatus || 'Paid',
        });
      }
      const orderEntry = salesMap.get(soId);
      const q = Number(line.quantity || 0);
      const lineTotal = Number(line.totalPrice || 0);
      orderEntry.products.push(`${line.itemName} (${line.unit}) ×${q}`);
      orderEntry.totalQuantity += q;

      const dayKey = new Date(line.orderDate).toISOString().slice(0, 10);
      if (!byDayMap.has(dayKey)) byDayMap.set(dayKey, { date: dayKey, orderIds: new Set(), revenue: 0 });
      const dayEntry = byDayMap.get(dayKey);
      dayEntry.orderIds.add(soId);
      dayEntry.revenue += lineTotal;

      const prodKey = `${line.itemID}`;
      if (!byProductMap.has(prodKey)) {
        byProductMap.set(prodKey, {
          itemName: line.itemName,
          unit: line.unit,
          categoryName: line.categoryName,
          quantity: 0,
          revenue: 0,
        });
      }
      const prodEntry = byProductMap.get(prodKey);
      prodEntry.quantity += q;
      prodEntry.revenue += lineTotal;

      const catKey = line.categoryName;
      if (!byCategoryMap.has(catKey)) byCategoryMap.set(catKey, { categoryName: catKey, quantity: 0, revenue: 0 });
      const catEntry = byCategoryMap.get(catKey);
      catEntry.quantity += q;
      catEntry.revenue += lineTotal;
    }

    const sales = Array.from(salesMap.values()).map((s) => ({ ...s, productsText: s.products.join(', ') }));

    const isItemFiltered = Boolean(categoryName || itemID);
    const totalRevenue = isItemFiltered
      ? Array.from(byProductMap.values()).reduce((sum, p) => sum + p.revenue, 0)
      : sales.reduce((sum, s) => sum + s.totalAmount, 0);

    const revenueSummary = {
      totalRevenue,
      salesCount: sales.length,
      dateRange: { startDate: startDate || 'Toutes', endDate: endDate || 'Toutes' },
      byDay: Array.from(byDayMap.values())
        .map((d) => ({ date: d.date, salesCount: d.orderIds.size, revenue: d.revenue }))
        .sort((a, b) => b.date.localeCompare(a.date)),
      byProduct: Array.from(byProductMap.values()).sort((a, b) => b.revenue - a.revenue),
      byCategory: Array.from(byCategoryMap.values()).sort((a, b) => b.revenue - a.revenue),
    };

    res.json({ success: true, catalogue, inventory, movements, sales, revenueSummary });
  })
);

// ==================== ERREURS ====================
app.use((req, res) => {
  res.status(404).json({ success: false, message: 'Route introuvable.' });
});

// eslint-disable-next-line no-unused-vars
app.use((err, req, res, next) => {
  if (err instanceof HttpError) {
    return res.status(err.status).json({ success: false, message: err.message });
  }
  if (err.type === 'entity.parse.failed') {
    return res.status(400).json({ success: false, message: 'Requête JSON invalide.' });
  }
  // Détails techniques : uniquement dans les logs du serveur.
  console.error(`[${req.method} ${req.originalUrl}]`, err);
  res.status(500).json({ success: false, message: 'Erreur interne du serveur. Réessayez plus tard.' });
});

module.exports = app;

if (require.main === module) {
  migrate()
    .catch((err) => {
      console.error('[migrate] Échec des migrations :', err.message);
      process.exit(1);
    })
    .then(() => {
      app.listen(config.port, '0.0.0.0', () => {
        console.log(`KeclaSARL API démarrée sur http://localhost:${config.port}`);
      });
    });
}
