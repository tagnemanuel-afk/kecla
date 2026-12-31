const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const config = require('./config');
const pool = require('./db');
const migrate = require('./migrate');
const { createRateLimiter } = require('./lib/rateLimit');
const { securityHeaders, requireHttps, createLoginGuard, audit } = require('./lib/security');
const {
  HttpError,
  isValidDate,
  parseId,
  parseSaleRequest,
  parseAdjustRequest,
  parseItemRequest,
  parseCataloguePrices,
  classifyMovement,
  allocateExit,
} = require('./lib/validation');

const app = express();
app.set('trust proxy', 1); // Railway place le serveur derrière un proxy
app.disable('x-powered-by');
app.use(securityHeaders(config));
app.use(requireHttps(config));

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
// Chaque dépôt est un espace séparé : ses comptes, produits, stock, clients et ventes.
//  - SUPER_ADMIN : propriétaire de l'application. Crée les comptes administrateurs, voit la liste
//    des dépôts et suspend un compte ou un dépôt. Il ne voit ni le stock ni les ventes.
//  - ADMIN : administrateur d'un dépôt (il le crée à sa première connexion). Gère son équipe.
//  - MAGASINIER : produits et entrées / sorties de stock de son dépôt.
//  - CAISSIER : caisse et historique des ventes de son dépôt.
const ROLES = ['SUPER_ADMIN', 'ADMIN', 'MAGASINIER', 'CAISSIER'];
const DEPOT_ROLES = ['ADMIN', 'MAGASINIER', 'CAISSIER'];
const isSuper = (user) => user?.role === 'SUPER_ADMIN';
const canManageStaff = (user) => user?.role === 'SUPER_ADMIN' || user?.role === 'ADMIN';

/** Le dépôt de l'utilisateur connecté (le seul qu'il peut voir). */
function depotOf(req) {
  return Number(req.user.locationID);
}

/** Réservé aux comptes rattachés à un dépôt, avec l'un des rôles donnés. */
function requireDepot(...roles) {
  const allowed = roles.length ? roles : DEPOT_ROLES;
  return (req, res, next) => {
    if (isSuper(req.user)) {
      return next(new HttpError(403, 'Le super admin ne voit pas le stock ni les ventes des dépôts.'));
    }
    if (!req.user.locationID) {
      return next(new HttpError(409, 'Créez d’abord votre dépôt.'));
    }
    if (!allowed.includes(req.user.role)) {
      return next(new HttpError(403, 'Votre rôle ne permet pas cette action.'));
    }
    next();
  };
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

const DEPOT_SUSPENDED = 'Ce dépôt est suspendu. Contactez l’administrateur de l’application.';
const loginGuard = createLoginGuard({ maxFailures: 5, lockMs: 15 * 60 * 1000 });
// Comparaison factice quand l'identifiant n'existe pas : même durée de réponse.
const DUMMY_HASH = bcrypt.hashSync('compte-inexistant', 10);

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
    `SELECT a.adminID, a.userID, a.name, a.email, a.role, a.locationID, l.locationName, l.isActive AS locationActive,
            a.tokensValidAfter
     FROM Admin a LEFT JOIN Location l ON l.locationID = a.locationID
     WHERE a.adminID = ? AND a.isActive = TRUE`,
    [payload.adminID]
  );
  if (rows.length === 0) throw new HttpError(401, 'Compte désactivé ou introuvable.');
  const { locationActive, tokensValidAfter, ...user } = rows[0];
  // Une session ouverte avant un changement de mot de passe n'est plus valable.
  if (tokensValidAfter && payload.iat * 1000 < new Date(tokensValidAfter).getTime()) {
    throw new HttpError(401, 'Session expirée. Veuillez vous reconnecter.');
  }
  // Un dépôt suspendu par le super admin coupe l'accès de toute son équipe.
  if (user.locationID && !locationActive) throw new HttpError(401, DEPOT_SUSPENDED);
  req.user = user;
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
 * Création de compte :
 *  - si aucun compte n'existe encore, le premier compte est le super admin (installation) ;
 *  - le super admin crée les comptes administrateurs (chacun créera ensuite son propre dépôt) ;
 *  - un administrateur crée les comptes de son dépôt : administrateur, magasinier ou caissier.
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

    // Qui fait la demande ? (facultatif : un super admin ou un administrateur de dépôt connecté)
    let creator = null;
    const token = readToken(req);
    if (token) {
      try {
        const payload = jwt.verify(token, config.jwtSecret);
        const [rows] = await pool.query(
          `SELECT a.adminID, a.role, a.locationID, l.isActive AS locationActive
           FROM Admin a LEFT JOIN Location l ON l.locationID = a.locationID
           WHERE a.adminID = ? AND a.isActive = TRUE AND a.role IN ('SUPER_ADMIN', 'ADMIN')`,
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
        throw new HttpError(403, 'Inscription fermée. Demandez votre accès à l’administrateur de l’application.');
      }
      let role;
      let locationID = null;
      if (n === 0) {
        // Installation : en production, il faut le code SETUP_CODE défini sur le serveur.
        // Sans lui, n'importe qui ouvrant l'application vide pourrait devenir super admin.
        if (!config.isDev) {
          const expected = process.env.SETUP_CODE || '';
          if (expected.length < 12 || req.body.setupCode !== expected) {
            throw new HttpError(403, 'Code d’installation invalide.');
          }
        }
        role = 'SUPER_ADMIN';
      } else if (isSuper(creator)) {
        // Le super admin donne les accès aux administrateurs de dépôt.
        role = req.body.role || 'ADMIN';
        if (!['ADMIN', 'SUPER_ADMIN'].includes(role)) {
          throw new HttpError(400, 'Le super admin crée des administrateurs. Chacun ajoute ensuite son équipe.');
        }
      } else {
        // Un administrateur ajoute des comptes à son dépôt.
        if (!creator.locationID) throw new HttpError(409, 'Créez d’abord votre dépôt.');
        if (!creator.locationActive) throw new HttpError(403, DEPOT_SUSPENDED);
        role = req.body.role || 'CAISSIER';
        if (!DEPOT_ROLES.includes(role)) throw new HttpError(400, 'Rôle invalide.');
        locationID = Number(creator.locationID);
      }
      const [existing] = await conn.query('SELECT adminID FROM Admin WHERE userID = ? OR email = ?', [userID, email]);
      if (existing.length > 0) throw new HttpError(409, 'Identifiant ou email déjà utilisé.');
      const [result] = await conn.query(
        'INSERT INTO Admin (userID, password, name, email, role, isActive, locationID) VALUES (?, ?, ?, ?, ?, TRUE, ?)',
        [userID, hash, name, email, role, locationID]
      );
      const created = { adminID: result.insertId, userID, name, email, role, locationID };
      await audit(conn, req, 'compte.creation', {
        targetType: 'compte',
        targetID: created.adminID,
        details: { userID, role },
        locationID,
        actor: creator ? { adminID: creator.adminID, role: creator.role } : created,
      });
      return created;
    });

    // Un responsable qui crée un compte reste connecté sous son propre compte.
    if (creator) return res.json({ success: true, user });
    res.json({ success: true, token: signToken(user), user: { ...user, locationName: null } });
  })
);

app.post(
  '/api/auth/login',
  authLimiter,
  asyncHandler(async (req, res) => {
    const userID = typeof req.body.userID === 'string' ? req.body.userID.trim() : '';
    const password = typeof req.body.password === 'string' ? req.body.password : '';
    if (!userID || !password) throw new HttpError(400, 'Identifiant et mot de passe requis.');
    const locked = loginGuard.lockedFor(userID);
    if (locked > 0) {
      res.set('Retry-After', String(Math.ceil(locked / 1000)));
      throw new HttpError(429, 'Trop d’essais pour cet identifiant. Réessayez dans quelques minutes.');
    }

    const [rows] = await pool.query(
      `SELECT a.*, l.locationName, l.isActive AS locationActive
       FROM Admin a LEFT JOIN Location l ON l.locationID = a.locationID
       WHERE a.userID = ? AND a.isActive = TRUE`,
      [userID]
    );
    const admin = rows[0];
    const ok = await bcrypt.compare(password, admin ? admin.password : DUMMY_HASH);
    if (!admin || !ok) {
      loginGuard.fail(userID);
      await audit(pool, req, 'connexion.echec', { details: { userID: userID.slice(0, 50) }, actor: admin || {} });
      throw new HttpError(401, 'Identifiant ou mot de passe incorrect.');
    }
    loginGuard.success(userID);
    if (admin.locationID && !admin.locationActive) throw new HttpError(403, DEPOT_SUSPENDED);
    await audit(pool, req, 'connexion', { actor: admin });

    await pool.query('UPDATE Admin SET lastLogin = CURRENT_TIMESTAMP WHERE adminID = ?', [admin.adminID]);
    const user = { adminID: admin.adminID, userID: admin.userID, name: admin.name, email: admin.email, role: admin.role };
    res.json({
      success: true,
      token: signToken(user),
      user: { ...user, locationID: admin.locationID || null, locationName: admin.locationName || null },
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
function requireAdmin(req, res, next) {
  if (!canManageStaff(req.user)) return next(new HttpError(403, 'Réservé aux responsables.'));
  next();
}

const USER_COLUMNS = `a.adminID, a.userID, a.name, a.email, a.role, a.isActive, a.createdDate, a.lastLogin,
              a.locationID, l.locationName`;

app.get(
  '/api/users',
  authMiddleware,
  requireAdmin,
  asyncHandler(async (req, res) => {
    // Super admin : les administrateurs (pas les équipes des dépôts).
    // Administrateur : les comptes de son dépôt.
    const own = !isSuper(req.user);
    if (own && !req.user.locationID) return res.json({ success: true, users: [] });
    const [users] = await pool.query(
      `SELECT ${USER_COLUMNS}
       FROM Admin a LEFT JOIN Location l ON l.locationID = a.locationID
       WHERE ${own ? 'a.locationID = ?' : "a.role IN ('SUPER_ADMIN', 'ADMIN')"}
       ORDER BY a.isActive DESC, a.name`,
      own ? [depotOf(req)] : []
    );
    res.json({
      success: true,
      users: users.map((u) => ({ ...u, isActive: Boolean(u.isActive) })),
    });
  })
);

/**
 * Modifier un compte : activer / désactiver (isActive), réinitialiser le mot de passe (password),
 * changer le rôle dans le dépôt (role : ADMIN, MAGASINIER ou CAISSIER).
 *  - Le super admin agit sur les administrateurs (pas sur les équipes des dépôts) et ne change pas les rôles.
 *  - Un administrateur agit sur les comptes de son dépôt. Il doit toujours rester un administrateur actif.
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
    if (hasRole && !DEPOT_ROLES.includes(req.body.role)) throw new HttpError(400, 'Rôle invalide.');
    if (hasPassword && (typeof req.body.password !== 'string' || req.body.password.length < 8)) {
      throw new HttpError(400, 'Le mot de passe doit contenir au moins 8 caractères.');
    }
    const hash = hasPassword ? await bcrypt.hash(req.body.password, 10) : null;

    const user = await withTransaction(async (conn) => {
      const [rows] = await conn.query('SELECT adminID, role, isActive, locationID FROM Admin WHERE adminID = ? FOR UPDATE', [id]);
      if (rows.length === 0) throw new HttpError(404, 'Compte introuvable.');
      const target = rows[0];
      const isSelf = id === Number(req.user.adminID);
      const deactivating = hasActive && req.body.isActive === false && target.isActive;

      if (isSuper(req.user)) {
        if (!['SUPER_ADMIN', 'ADMIN'].includes(target.role)) throw new HttpError(404, 'Compte introuvable.');
        if (hasRole) throw new HttpError(403, 'Le rôle des équipes est géré par l’administrateur du dépôt.');
        if (deactivating && isSelf) throw new HttpError(400, 'Vous ne pouvez pas désactiver votre propre compte.');
        if (deactivating && target.role === 'SUPER_ADMIN') {
          const [[{ n }]] = await conn.query(
            "SELECT COUNT(*) AS n FROM Admin WHERE role = 'SUPER_ADMIN' AND isActive = TRUE FOR UPDATE"
          );
          if (n <= 1) throw new HttpError(400, 'Il doit rester au moins un super admin actif.');
        }
      } else {
        if (!req.user.locationID || Number(target.locationID) !== depotOf(req)) {
          throw new HttpError(404, 'Compte introuvable.');
        }
        if (deactivating && isSelf) throw new HttpError(400, 'Vous ne pouvez pas désactiver votre propre compte.');
        const demoting = hasRole && req.body.role !== 'ADMIN' && target.role === 'ADMIN';
        if ((deactivating || demoting) && target.role === 'ADMIN' && target.isActive) {
          const [[{ n }]] = await conn.query(
            "SELECT COUNT(*) AS n FROM Admin WHERE role = 'ADMIN' AND isActive = TRUE AND locationID = ? FOR UPDATE",
            [depotOf(req)]
          );
          if (n <= 1) throw new HttpError(400, 'Il doit rester au moins un administrateur actif dans le dépôt.');
        }
        if (hasRole) await conn.query('UPDATE Admin SET role = ? WHERE adminID = ?', [req.body.role, id]);
      }
      if (hasActive) await conn.query('UPDATE Admin SET isActive = ? WHERE adminID = ?', [req.body.isActive, id]);
      // Nouveau mot de passe : les sessions déjà ouvertes avec l'ancien sont coupées.
      if (hash) {
        await conn.query('UPDATE Admin SET password = ?, tokensValidAfter = CURRENT_TIMESTAMP WHERE adminID = ?', [hash, id]);
      }
      await audit(conn, req, 'compte.modification', {
        targetType: 'compte',
        targetID: id,
        details: {
          ...(hasActive ? { isActive: req.body.isActive } : {}),
          ...(hasRole ? { role: req.body.role } : {}),
          ...(hash ? { motDePasse: 'réinitialisé' } : {}),
        },
        locationID: target.locationID || null,
      });

      const [[updated]] = await conn.query(
        `SELECT ${USER_COLUMNS}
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
/**
 * Super admin : la liste de tous les dépôts (nom, contact, administrateurs, taille de l'équipe),
 * sans le stock ni les ventes. Les autres comptes : leur propre dépôt.
 */
app.get(
  '/api/locations',
  authMiddleware,
  asyncHandler(async (req, res) => {
    if (isSuper(req.user)) {
      const [rows] = await pool.query(
        `SELECT l.locationID, l.locationName, l.address, l.phone, l.isActive, l.createdDate,
                (SELECT COUNT(*) FROM Admin a WHERE a.locationID = l.locationID AND a.isActive = TRUE) AS staffCount
         FROM Location l
         ORDER BY l.isActive DESC, l.locationName`
      );
      const [admins] = await pool.query(
        "SELECT adminID, name, userID, email, isActive, locationID FROM Admin WHERE role = 'ADMIN' AND locationID IS NOT NULL ORDER BY name"
      );
      return res.json({
        success: true,
        locations: rows.map((r) => ({
          ...r,
          isActive: Boolean(r.isActive),
          staffCount: Number(r.staffCount || 0),
          admins: admins
            .filter((a) => Number(a.locationID) === Number(r.locationID))
            .map(({ locationID, ...a }) => ({ ...a, isActive: Boolean(a.isActive) })),
        })),
      });
    }
    if (!req.user.locationID) return res.json({ success: true, locations: [] });
    const [rows] = await pool.query(
      `SELECT l.locationID, l.locationName, l.address, l.phone, l.isActive, l.createdDate,
              (SELECT COALESCE(SUM(s.quantity), 0) FROM Stock s WHERE s.locationID = l.locationID) AS totalUnits,
              (SELECT COUNT(*) FROM Admin a WHERE a.locationID = l.locationID AND a.isActive = TRUE) AS staffCount
       FROM Location l WHERE l.locationID = ?`,
      [depotOf(req)]
    );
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

/** Un administrateur qui n'a pas encore de dépôt crée le sien (une seule fois). */
app.post(
  '/api/locations',
  authMiddleware,
  asyncHandler(async (req, res) => {
    if (req.user.role !== 'ADMIN') {
      throw new HttpError(403, 'Seul un administrateur crée son dépôt, à sa première connexion.');
    }
    const data = parseLocationBody(req.body);
    const location = await withTransaction(async (conn) => {
      const [me] = await conn.query('SELECT locationID FROM Admin WHERE adminID = ? FOR UPDATE', [req.user.adminID]);
      if (me.length === 0) throw new HttpError(404, 'Compte introuvable.');
      if (me[0].locationID) throw new HttpError(409, 'Votre dépôt existe déjà.');
      const [result] = await conn.query(
        'INSERT INTO Location (locationName, locationType, address, phone, contactPerson) VALUES (?, ?, ?, ?, ?)',
        [data.locationName, 'Dépôt', data.address || null, data.phone || null, req.user.name || null]
      );
      await conn.query('UPDATE Admin SET locationID = ? WHERE adminID = ?', [result.insertId, req.user.adminID]);
      await audit(conn, req, 'depot.creation', {
        targetType: 'depot',
        targetID: result.insertId,
        details: { locationName: data.locationName },
        locationID: result.insertId,
      });
      return { locationID: result.insertId, locationName: data.locationName };
    });
    res.json({ success: true, ...location });
  })
);

/**
 * Super admin : suspendre ou réactiver un dépôt (isActive). Il ne change pas ses informations.
 * Administrateur : changer le nom, l'adresse ou le téléphone de son dépôt.
 */
app.patch(
  '/api/locations/:id',
  authMiddleware,
  requireAdmin,
  asyncHandler(async (req, res) => {
    const id = parseId(req.params.id);
    if (!id) throw new HttpError(400, 'Dépôt invalide.');
    let fields;
    let params;
    if (isSuper(req.user)) {
      if (typeof req.body.isActive !== 'boolean') throw new HttpError(400, 'Indiquez s’il faut suspendre ou réactiver le dépôt.');
      fields = ['isActive = ?'];
      params = [req.body.isActive];
    } else {
      if (id !== depotOf(req)) throw new HttpError(404, 'Dépôt introuvable.');
      if (req.body.isActive !== undefined) throw new HttpError(403, 'Seul le super admin peut suspendre un dépôt.');
      const data = parseLocationBody(req.body, true);
      if (Object.keys(data).length === 0) throw new HttpError(400, 'Rien à modifier.');
      fields = Object.keys(data).map((k) => `${k} = ?`);
      params = Object.values(data);
    }
    const [result] = await pool.query(`UPDATE Location SET ${fields.join(', ')} WHERE locationID = ?`, [...params, id]);
    if (result.affectedRows === 0) throw new HttpError(404, 'Dépôt introuvable.');
    await audit(pool, req, isSuper(req.user) ? (req.body.isActive ? 'depot.reactivation' : 'depot.suspension') : 'depot.modification', {
      targetType: 'depot',
      targetID: id,
      details: isSuper(req.user) ? null : req.body,
      locationID: id,
    });
    res.json({ success: true });
  })
);

// ==================== DASHBOARD & ITEMS ====================
app.get(
  '/api/dashboard',
  authMiddleware,
  requireDepot(),
  asyncHandler(async (req, res) => {
    const locationID = depotOf(req);
    const [items] = await pool.query(
      `
      SELECT i.itemID, i.categoryID, c.categoryName, i.itemName, i.description, i.barcode,
             i.unitPrice, i.unit, i.reorderLevel, i.catalogKey, i.priceIsCustom, cp.price AS catalogPrice,
             COALESCE(SUM(s.quantity), 0) AS currentStock
      FROM Item i
      LEFT JOIN Category c ON i.categoryID = c.categoryID
      LEFT JOIN CataloguePrice cp ON cp.catalogKey = i.catalogKey
      LEFT JOIN Stock s ON i.itemID = s.itemID AND s.locationID = ?
      WHERE i.isActive = TRUE AND i.locationID = ?
      GROUP BY i.itemID
      ORDER BY i.itemName ASC
    `,
      [locationID, locationID]
    );
    for (const it of items) {
      it.currentStock = Number(it.currentStock || 0);
      it.priceIsCustom = Boolean(it.priceIsCustom);
      it.catalogPrice = it.catalogPrice == null ? null : Number(it.catalogPrice);
    }
    const totalItems = items.length;
    const totalUnits = items.reduce((sum, it) => sum + Number(it.currentStock || 0), 0);
    const totalValue = items.reduce((sum, it) => sum + Number(it.currentStock || 0) * Number(it.unitPrice || 0), 0);
    const lowStockItems = items.filter((it) => Number(it.currentStock) <= Number(it.reorderLevel)).length;

    // Ventes : seulement pour ceux qui ont accès à la caisse (pas le magasinier).
    let sales;
    if (['ADMIN', 'CAISSIER'].includes(req.user.role)) sales = await salesOverview(locationID);

    res.json({ success: true, summary: { totalItems, totalUnits, totalValue, lowStockItems }, items, sales });
  })
);

// Fuseau du Cameroun (UTC+1, sans heure d'été). La base peut tourner en UTC (Railway) :
// on recalcule l'heure locale à partir de l'écart réel entre NOW() et UTC_TIMESTAMP().
const BUSINESS_UTC_OFFSET_SECONDS = Number(process.env.BUSINESS_UTC_OFFSET_MINUTES || 60) * 60;
const LOCAL_ORDER_DATE = `DATE_ADD(so.orderDate, INTERVAL (${BUSINESS_UTC_OFFSET_SECONDS} - TIMESTAMPDIFF(SECOND, UTC_TIMESTAMP(), NOW())) SECOND)`;
const LOCAL_TODAY = `DATE(DATE_ADD(UTC_TIMESTAMP(), INTERVAL ${BUSINESS_UTC_OFFSET_SECONDS} SECOND))`;

/** Ventes du jour, des 7 derniers jours (jour par jour) et les 5 dernières ventes d'un dépôt. */
async function salesOverview(locationID) {
  const [days] = await pool.query(
    `SELECT DATE_FORMAT(DATE(${LOCAL_ORDER_DATE}), '%Y-%m-%d') AS day, COUNT(*) AS count, COALESCE(SUM(so.totalAmount), 0) AS total
     FROM SalesOrder so
     WHERE so.locationID = ? AND DATE(${LOCAL_ORDER_DATE}) > DATE_SUB(${LOCAL_TODAY}, INTERVAL 7 DAY)
     GROUP BY day`,
    [locationID]
  );
  const [[{ today }]] = await pool.query(`SELECT DATE_FORMAT(${LOCAL_TODAY}, '%Y-%m-%d') AS today`);
  const byDay = new Map(days.map((d) => [d.day, { count: Number(d.count), total: Number(d.total) }]));
  const last7 = [];
  const base = new Date(`${today}T00:00:00Z`);
  for (let i = 6; i >= 0; i--) {
    const d = new Date(base.getTime() - i * 86400000).toISOString().slice(0, 10);
    last7.push({ date: d, ...(byDay.get(d) || { count: 0, total: 0 }) });
  }
  const [recent] = await pool.query(
    `SELECT so.salesOrderID, so.orderDate, so.totalAmount, so.paymentMethod, so.createdBy, c.customerName
     FROM SalesOrder so JOIN Customer c ON c.customerID = so.customerID
     WHERE so.locationID = ? ORDER BY so.salesOrderID DESC LIMIT 5`,
    [locationID]
  );
  const todayStats = last7[last7.length - 1];
  return {
    today: { count: todayStats.count, total: todayStats.total },
    last7,
    recent: recent.map((r) => ({ ...r, totalAmount: Number(r.totalAmount) })),
  };
}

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
  requireDepot('ADMIN', 'MAGASINIER'),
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

// ==================== PRIX DU CATALOGUE ====================
async function catalogPriceOf(conn, catalogKey) {
  if (!catalogKey) return null;
  const [rows] = await conn.query('SELECT price FROM CataloguePrice WHERE catalogKey = ?', [catalogKey]);
  return rows.length ? Number(rows[0].price) : null;
}

// Tout compte connecté lit les prix par défaut (l'ajout d'un produit les propose).
app.get(
  '/api/catalogue/prices',
  authMiddleware,
  asyncHandler(async (req, res) => {
    const [rows] = await pool.query('SELECT catalogKey, price, updatedAt FROM CataloguePrice');
    const prices = {};
    for (const r of rows) prices[r.catalogKey] = Number(r.price);
    res.json({ success: true, prices });
  })
);

// Le super admin fixe les prix par défaut. Les produits des dépôts qui suivent le catalogue
// (pas de prix propre au dépôt) prennent le nouveau prix ; les autres gardent le leur.
app.put(
  '/api/catalogue/prices',
  authMiddleware,
  asyncHandler(async (req, res) => {
    if (!isSuper(req.user)) throw new HttpError(403, 'Seul le super admin fixe les prix du catalogue.');
    const prices = parseCataloguePrices(req.body);
    const updatedItems = await withTransaction(async (conn) => {
      let count = 0;
      for (const { key, price } of prices) {
        await conn.query(
          `INSERT INTO CataloguePrice (catalogKey, price, updatedBy) VALUES (?, ?, ?)
           ON DUPLICATE KEY UPDATE price = VALUES(price), updatedBy = VALUES(updatedBy)`,
          [key, price, actorName(req)]
        );
        const [r] = await conn.query(
          'UPDATE Item SET unitPrice = ? WHERE catalogKey = ? AND priceIsCustom = FALSE AND isActive = TRUE AND unitPrice <> ?',
          [price, key, price]
        );
        count += r.affectedRows;
      }
      await audit(conn, req, 'catalogue.prix', {
        targetType: 'catalogue',
        details: { prices: prices.slice(0, 50), updatedItems: count },
      });
      return count;
    });
    res.json({ success: true, saved: prices.length, updatedItems });
  })
);

app.post(
  '/api/items',
  authMiddleware,
  requireDepot('ADMIN', 'MAGASINIER'),
  asyncHandler(async (req, res) => {
    const data = parseItemRequest(req.body);
    const itemID = await withTransaction(async (conn) => {
      const locationID = depotOf(req);
      const [dupes] = await conn.query(
        'SELECT itemID FROM Item WHERE isActive = TRUE AND locationID = ? AND LOWER(itemName) = LOWER(?) AND LOWER(unit) = LOWER(?)',
        [locationID, data.itemName, data.unit]
      );
      if (dupes.length > 0) throw new HttpError(409, `${data.itemName} (${data.unit}) existe déjà.`);

      const categoryID = await findOrCreateCategory(conn, data.categoryName);
      const catalogPrice = await catalogPriceOf(conn, data.catalogKey);
      const reference = data.catalogKey ? (catalogPrice ?? data.suggestedPrice) : null;
      const priceIsCustom = reference != null && Number(data.unitPrice) !== reference;
      const [itemRes] = await conn.query(
        'INSERT INTO Item (categoryID, itemName, description, unitPrice, unit, reorderLevel, isActive, locationID, catalogKey, priceIsCustom) VALUES (?, ?, ?, ?, ?, ?, TRUE, ?, ?, ?)',
        [categoryID, data.itemName, data.description, data.unitPrice, data.unit, data.reorderLevel, locationID, data.catalogKey, priceIsCustom]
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
      await audit(conn, req, 'produit.creation', {
        targetType: 'produit',
        targetID: itemRes.insertId,
        details: { itemName: data.itemName, unit: data.unit, unitPrice: data.unitPrice, initialStock: data.initialStock },
      });
      return itemRes.insertId;
    });
    res.json({ success: true, itemID });
  })
);

app.put(
  '/api/items/:id',
  authMiddleware,
  requireDepot('ADMIN', 'MAGASINIER'),
  asyncHandler(async (req, res) => {
    const id = parseId(req.params.id);
    if (!id) throw new HttpError(400, 'Identifiant produit invalide.');
    const data = parseItemRequest(req.body);

    await withTransaction(async (conn) => {
      const [found] = await conn.query(
        'SELECT itemID, catalogKey FROM Item WHERE itemID = ? AND locationID = ? AND isActive = TRUE FOR UPDATE',
        [id, depotOf(req)]
      );
      if (found.length === 0) throw new HttpError(404, 'Produit introuvable.');
      // Le lien au catalogue ne change pas ; le prix est « propre au dépôt » s'il diffère du catalogue.
      const catalogPrice = await catalogPriceOf(conn, found[0].catalogKey);
      const priceIsCustom = catalogPrice != null && Number(data.unitPrice) !== catalogPrice;

      const [dupes] = await conn.query(
        'SELECT itemID FROM Item WHERE isActive = TRUE AND locationID = ? AND itemID <> ? AND LOWER(itemName) = LOWER(?) AND LOWER(unit) = LOWER(?)',
        [depotOf(req), id, data.itemName, data.unit]
      );
      if (dupes.length > 0) throw new HttpError(409, `${data.itemName} (${data.unit}) existe déjà.`);

      const fields = ['itemName = ?', 'unitPrice = ?', 'unit = ?', 'reorderLevel = ?', 'description = ?', 'priceIsCustom = ?'];
      const params = [data.itemName, data.unitPrice, data.unit, data.reorderLevel, data.description, priceIsCustom];
      if (data.categoryName) {
        fields.unshift('categoryID = ?');
        params.unshift(await findOrCreateCategory(conn, data.categoryName));
      }
      await conn.query(`UPDATE Item SET ${fields.join(', ')} WHERE itemID = ?`, [...params, id]);
      await audit(conn, req, 'produit.modification', {
        targetType: 'produit',
        targetID: id,
        details: { itemName: data.itemName, unit: data.unit, unitPrice: data.unitPrice, reorderLevel: data.reorderLevel },
      });
    });
    res.json({ success: true });
  })
);

app.delete(
  '/api/items/:id',
  authMiddleware,
  requireDepot('ADMIN'),
  asyncHandler(async (req, res) => {
    const id = parseId(req.params.id);
    if (!id) throw new HttpError(400, 'Identifiant produit invalide.');
    const [result] = await pool.query(
      'UPDATE Item SET isActive = FALSE WHERE itemID = ? AND locationID = ? AND isActive = TRUE',
      [id, depotOf(req)]
    );
    if (result.affectedRows === 0) throw new HttpError(404, 'Produit introuvable.');
    await audit(pool, req, 'produit.suppression', { targetType: 'produit', targetID: id });
    res.json({ success: true });
  })
);

app.post(
  '/api/stock/adjust',
  authMiddleware,
  requireDepot('ADMIN', 'MAGASINIER'),
  asyncHandler(async (req, res) => {
    const { itemID, change, movementType, reason } = parseAdjustRequest(req.body);
    const actor = actorName(req);

    const result = await withTransaction(async (conn) => {
      const locationID = depotOf(req);
      // Ordre des verrous : Item puis Stock (identique aux ventes, évite les interblocages).
      const [itemRows] = await conn.query(
        'SELECT itemID, unitPrice FROM Item WHERE itemID = ? AND locationID = ? AND isActive = TRUE FOR UPDATE',
        [itemID, locationID]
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

      await audit(conn, req, change > 0 ? 'stock.entree' : 'stock.sortie', {
        targetType: 'produit',
        targetID: itemID,
        details: { quantite: Math.abs(change), avant: previousStock, apres: previousStock + change, motif: reason },
      });
      return { previousStock, newStock: previousStock + change, locationID };
    });

    res.json({ success: true, ...result });
  })
);

// ==================== SALES & INVOICES ====================
app.get(
  '/api/sales',
  authMiddleware,
  requireDepot('ADMIN', 'CAISSIER'),
  asyncHandler(async (req, res) => {
    // Pagination : ?limit=50&offset=0 ; recherche : ?q=nom client ou numéro (FAC-12, 12) ;
    // période : ?period=today|7d|30d (jours à l'heure du Cameroun).
    const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 50, 1), 200);
    const offset = Math.max(parseInt(req.query.offset, 10) || 0, 0);
    const q = typeof req.query.q === 'string' ? req.query.q.trim().slice(0, 100) : '';
    const periodDays = { today: 1, '7d': 7, '30d': 30 }[req.query.period];

    const where = ['so.locationID = ?'];
    const params = [depotOf(req)];
    if (periodDays) {
      where.push(`DATE(${LOCAL_ORDER_DATE}) > DATE_SUB(${LOCAL_TODAY}, INTERVAL ? DAY)`);
      params.push(periodDays);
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
             so.status, so.createdBy, so.notes, so.paymentMethod, c.customerName, c.phone,
             so.locationID, l.locationName,
             inv.invoiceID, COALESCE(inv.status, so.status) AS paymentStatus
      FROM SalesOrder so
      JOIN Customer c ON so.customerID = c.customerID
      LEFT JOIN Location l ON so.locationID = l.locationID
      LEFT JOIN Invoice inv ON so.salesOrderID = inv.salesOrderID
      WHERE ${where.join(' AND ')}
      ORDER BY so.orderDate DESC, so.salesOrderID DESC
      LIMIT ? OFFSET ?
    `,
      [...params, limit + 1, offset]
    );
    const hasMore = orders.length > limit;
    // Total de toute la sélection (pas seulement de la page chargée), envoyé avec la première page.
    let summary;
    if (offset === 0) {
      const [[row]] = await pool.query(
        `SELECT COUNT(*) AS count, COALESCE(SUM(so.totalAmount), 0) AS total
         FROM SalesOrder so JOIN Customer c ON so.customerID = c.customerID
         WHERE ${where.join(' AND ')}`,
        params
      );
      summary = { count: Number(row.count), total: Number(row.total) };
    }
    res.json({ success: true, orders: orders.slice(0, limit), hasMore, summary });
  })
);

app.get(
  '/api/sales/:id',
  authMiddleware,
  requireDepot('ADMIN', 'CAISSIER'),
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
      WHERE so.salesOrderID = ? AND so.locationID = ?
    `,
      [id, depotOf(req)]
    );
    // Chaque dépôt ne voit que ses propres factures.
    if (orders.length === 0) throw new HttpError(404, 'Facture introuvable.');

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
  requireDepot('ADMIN', 'CAISSIER'),
  asyncHandler(async (req, res) => {
    const sale = parseSaleRequest(req.body);
    const actor = actorName(req);

    // Clé unique par encaissement (en-tête Idempotency-Key) : si la caisse renvoie la même vente
    // (double clic, réseau coupé puis rétabli), on renvoie la vente déjà enregistrée.
    const rawKey = req.get('Idempotency-Key') ?? req.body.requestKey;
    const requestKey = rawKey === undefined || rawKey === null || rawKey === '' ? null : String(rawKey);
    if (requestKey && !/^[A-Za-z0-9_-]{8,64}$/.test(requestKey)) throw new HttpError(400, 'Clé de vente invalide.');
    const alreadySaved = async () => {
      if (!requestKey) return null;
      const [rows] = await pool.query(
        'SELECT salesOrderID, totalAmount, locationID FROM SalesOrder WHERE locationID = ? AND requestKey = ?',
        [depotOf(req), requestKey]
      );
      return rows[0]
        ? { salesOrderID: rows[0].salesOrderID, totalAmount: Number(rows[0].totalAmount), locationID: rows[0].locationID }
        : null;
    };
    const previous = await alreadySaved();
    if (previous) return res.json({ success: true, ...previous, customerName: sale.customerName, duplicate: true });

    let result;
    try {
      result = await withTransaction(async (conn) => {
      const locationID = depotOf(req);
      const ids = sale.lines.map((l) => l.itemID);

      // 1. Verrouiller les produits et relire les prix en base (jamais ceux du client).
      const [itemRows] = await conn.query(
        'SELECT itemID, itemName, unit, unitPrice FROM Item WHERE itemID IN (?) AND locationID = ? AND isActive = TRUE ORDER BY itemID FOR UPDATE',
        [ids, locationID]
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

      // 4. Client du dépôt : même nom ET même téléphone = même client.
      const [custRows] = await conn.query(
        'SELECT customerID FROM Customer WHERE locationID = ? AND customerName = ? AND phone <=> ? ORDER BY customerID LIMIT 1',
        [locationID, sale.customerName, sale.customerPhone]
      );
      let customerID;
      if (custRows.length > 0) {
        customerID = custRows[0].customerID;
      } else {
        const [cRes] = await conn.query(
          'INSERT INTO Customer (customerName, contactPerson, phone, address, customerType, locationID) VALUES (?, ?, ?, ?, ?, ?)',
          [sale.customerName, sale.customerName, sale.customerPhone, null, 'Individual', locationID]
        );
        customerID = cRes.insertId;
      }

      const [soRes] = await conn.query(
        'INSERT INTO SalesOrder (customerID, subtotal, tax, discount, totalAmount, status, createdBy, notes, locationID, requestKey, paymentMethod) VALUES (?, ?, 0, ?, ?, ?, ?, ?, ?, ?, ?)',
        [customerID, subtotal, sale.discount, totalAmount, 'Completed', actor, sale.notes, locationID, requestKey, sale.paymentMethod]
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

      await audit(conn, req, 'vente', {
        targetType: 'facture',
        targetID: salesOrderID,
        details: { total: totalAmount, remise: sale.discount, lignes: sale.lines.length, paiement: sale.paymentMethod },
      });
      return { salesOrderID, totalAmount, locationID };
      });
    } catch (err) {
      // Deux envois simultanés de la même vente : le second bute sur la clé unique.
      if (err.code === 'ER_DUP_ENTRY' && requestKey) {
        const saved = await alreadySaved();
        if (saved) return res.json({ success: true, ...saved, customerName: sale.customerName, duplicate: true });
      }
      throw err;
    }

    res.json({ success: true, ...result, customerName: sale.customerName });
  })
);

// ==================== JOURNAL D'AUDIT ====================
/**
 * Administrateur : le journal de son dépôt. Super admin : ses propres actions, la vie des dépôts
 * (création, suspension) et les comptes sans dépôt ; jamais l'activité interne d'un dépôt.
 */
app.get(
  '/api/audit',
  authMiddleware,
  requireAdmin,
  asyncHandler(async (req, res) => {
    const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 100, 1), 500);
    let rows;
    if (isSuper(req.user)) {
      [rows] = await pool.query(
        `SELECT auditID, createdAt, actorName, actorRole, locationID, action, targetType, targetID, details
         FROM AuditLog
         WHERE actorRole = 'SUPER_ADMIN' OR action LIKE 'depot.%' OR locationID IS NULL
         ORDER BY auditID DESC LIMIT ?`,
        [limit]
      );
    } else {
      if (!req.user.locationID) return res.json({ success: true, entries: [] });
      [rows] = await pool.query(
        `SELECT auditID, createdAt, actorName, actorRole, locationID, action, targetType, targetID, details
         FROM AuditLog WHERE locationID = ? ORDER BY auditID DESC LIMIT ?`,
        [depotOf(req), limit]
      );
    }
    res.json({
      success: true,
      entries: rows.map((r) => {
        let details = null;
        try {
          details = r.details ? JSON.parse(r.details) : null;
        } catch {
          details = null;
        }
        return { ...r, details };
      }),
    });
  })
);

// ==================== EXCEL EXPORT DATA ====================
app.get(
  '/api/exports/data',
  authMiddleware,
  requireDepot('ADMIN'),
  asyncHandler(async (req, res) => {
    const locationID = depotOf(req);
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

    const itemWhere = ['i.isActive = TRUE', 'i.locationID = ?'];
    const itemParams = [locationID];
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
      LEFT JOIN Stock s ON i.itemID = s.itemID AND s.locationID = ?
      WHERE ${itemWhere.join(' AND ')}
      GROUP BY i.itemID, i.itemName, c.categoryName, i.unit, i.unitPrice, i.reorderLevel
      ORDER BY c.categoryName ASC, i.itemName ASC
    `,
      [locationID, ...itemParams]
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
      'SELECT itemID, COALESCE(SUM(quantity), 0) AS currentStock FROM Stock WHERE locationID = ? GROUP BY itemID',
      [locationID]
    );
    const stockMap = new Map(allStocks.map((s) => [Number(s.itemID), Number(s.currentStock || 0)]));

    const movWhere = ['(sm.fromLocationID = ? OR sm.toLocationID = ?)', 'i.locationID = ?'];
    const movParams = [locationID, locationID, locationID];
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
      // Anciens transferts (avant la séparation des dépôts) : + ou - selon le sens.
      let signedDelta;
      if (movementType === 'Transfert') {
        signedDelta = Number(m.toLocationID) === locationID ? qty : -qty;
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

    const salesWhere = ['so.locationID = ?'];
    const salesParams = [locationID];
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
