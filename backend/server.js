const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const pool = require('./db');

const app = express();
const PORT = process.env.PORT || 3001;
const JWT_SECRET = process.env.JWT_SECRET || 'keclasarl_jouvence_secret_2026';

app.use(cors());
app.use(express.json());

// Auth Middleware
function authMiddleware(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) return res.status(401).json({ success: false, message: 'Authentification requise.' });
  try {
    req.user = jwt.verify(token, JWT_SECRET);
    next();
  } catch {
    return res.status(401).json({ success: false, message: 'Session expirée. Veuillez vous reconnecter.' });
  }
}

// Health check
app.get('/api/health', async (req, res) => {
  try {
    await pool.query('SELECT 1');
    res.json({ success: true, app: 'KeclaSARL Yaoundé Jouvence', db: 'MySQL OK' });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Erreur MySQL : ' + err.message });
  }
});

// ==================== AUTH ====================
app.post('/api/auth/register', async (req, res) => {
  try {
    const { userID, name, email, password } = req.body;
    if (!userID || !name || !email || !password || password.length < 6) {
      return res.status(400).json({ success: false, message: 'Tous les champs sont requis (mot de passe min. 6 caractères).' });
    }
    const [existing] = await pool.query('SELECT adminID FROM Admin WHERE userID = ? OR email = ?', [userID.trim(), email.trim()]);
    if (existing.length > 0) {
      return res.status(409).json({ success: false, message: 'Identifiant ou email déjà utilisé.' });
    }
    const hash = await bcrypt.hash(password, 10);
    const [result] = await pool.query(
      'INSERT INTO Admin (userID, password, name, email, role, isActive) VALUES (?, ?, ?, ?, ?, TRUE)',
      [userID.trim(), hash, name.trim(), email.trim(), 'ADMIN']
    );
    const user = { adminID: result.insertId, userID: userID.trim(), name: name.trim(), email: email.trim(), role: 'ADMIN' };
    const token = jwt.sign(user, JWT_SECRET, { expiresIn: '7d' });
    res.json({ success: true, token, user });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

app.post('/api/auth/login', async (req, res) => {
  try {
    const { userID, password } = req.body;
    if (!userID || !password) {
      return res.status(400).json({ success: false, message: 'Identifiant et mot de passe requis.' });
    }
    const [rows] = await pool.query('SELECT * FROM Admin WHERE userID = ? AND isActive = TRUE', [userID.trim()]);
    if (rows.length === 0) {
      return res.status(401).json({ success: false, message: 'Identifiant ou mot de passe incorrect.' });
    }
    const admin = rows[0];
    const ok = await bcrypt.compare(password, admin.password);
    if (!ok) {
      return res.status(401).json({ success: false, message: 'Identifiant ou mot de passe incorrect.' });
    }
    await pool.query('UPDATE Admin SET lastLogin = CURRENT_TIMESTAMP WHERE adminID = ?', [admin.adminID]);
    const user = { adminID: admin.adminID, userID: admin.userID, name: admin.name, email: admin.email, role: admin.role };
    const token = jwt.sign(user, JWT_SECRET, { expiresIn: '7d' });
    res.json({ success: true, token, user });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// ==================== DASHBOARD & ITEMS ====================
app.get('/api/dashboard', authMiddleware, async (req, res) => {
  try {
    const [items] = await pool.query(`
      SELECT i.itemID, i.categoryID, c.categoryName, i.itemName, i.description, i.barcode,
             i.unitPrice, i.unit, i.reorderLevel, COALESCE(SUM(s.quantity), 0) AS currentStock
      FROM Item i
      LEFT JOIN Category c ON i.categoryID = c.categoryID
      LEFT JOIN Stock s ON i.itemID = s.itemID
      WHERE i.isActive = TRUE
      GROUP BY i.itemID
      ORDER BY i.itemName ASC
    `);
    const totalItems = items.length;
    const totalUnits = items.reduce((sum, it) => sum + Number(it.currentStock || 0), 0);
    const totalValue = items.reduce((sum, it) => sum + Number(it.currentStock || 0) * Number(it.unitPrice || 0), 0);
    const lowStockItems = items.filter((it) => Number(it.currentStock) <= Number(it.reorderLevel)).length;

    res.json({
      success: true,
      summary: { totalItems, totalUnits, totalValue, lowStockItems },
      items
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

app.get('/api/categories', authMiddleware, async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM Category WHERE isActive = TRUE ORDER BY categoryName');
    res.json({ success: true, categories: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

app.post('/api/categories', authMiddleware, async (req, res) => {
  try {
    const { categoryName, description } = req.body;
    if (!categoryName) return res.status(400).json({ success: false, message: 'Nom de catégorie requis.' });
    const [result] = await pool.query('INSERT INTO Category (categoryName, description) VALUES (?, ?)', [categoryName.trim(), description || '']);
    res.json({ success: true, categoryID: result.insertId });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

async function ensureDefaultLocationAndBatch(conn, itemID, initialQty, unitPrice) {
  let [locs] = await conn.query('SELECT locationID FROM Location WHERE isActive = TRUE LIMIT 1');
  let locationID;
  if (locs.length === 0) {
    const [locRes] = await conn.query(
      'INSERT INTO Location (locationName, locationType, address) VALUES (?, ?, ?)',
      ['Dépôt Principal Jouvence', 'Entrepôt Principal', 'Yaoundé, Quartier Jouvence']
    );
    locationID = locRes.insertId;
  } else {
    locationID = locs[0].locationID;
  }

  const batchNumber = 'LOT-' + itemID + '-' + Date.now();
  const [batchRes] = await conn.query(
    'INSERT INTO Batch (itemID, batchNumber, manufacturingDate, expirationDate, quantity, purchasePrice, storageConditions) VALUES (?, ?, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 180 DAY), ?, ?, ?)',
    [itemID, batchNumber, initialQty, unitPrice, 'Dépôt Boissons']
  );

  await conn.query(
    'INSERT INTO Stock (itemID, batchID, locationID, quantity, status) VALUES (?, ?, ?, ?, ?)',
    [itemID, batchRes.insertId, locationID, initialQty, 'Available']
  );

  return { locationID, batchID: batchRes.insertId };
}

app.post('/api/items', authMiddleware, async (req, res) => {
  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();
    const { itemName, categoryName, unitPrice, unit, reorderLevel, initialStock, description } = req.body;
    if (!itemName || unitPrice == null || !unit) {
      await conn.rollback();
      return res.status(400).json({ success: false, message: 'Nom, prix et unité requis.' });
    }

    const catLabel = (categoryName && categoryName.trim()) || 'Boissons Générales';
    let [cats] = await conn.query('SELECT categoryID FROM Category WHERE categoryName = ?', [catLabel]);
    let categoryID;
    if (cats.length === 0) {
      const [cRes] = await conn.query('INSERT INTO Category (categoryName, description) VALUES (?, ?)', [catLabel, 'Catégorie boissons']);
      categoryID = cRes.insertId;
    } else {
      categoryID = cats[0].categoryID;
    }

    const [itemRes] = await conn.query(
      'INSERT INTO Item (categoryID, itemName, description, unitPrice, unit, reorderLevel, isActive) VALUES (?, ?, ?, ?, ?, ?, TRUE)',
      [categoryID, itemName.trim(), description || '', Number(unitPrice), unit.trim(), Number(reorderLevel || 5)]
    );
    const itemID = itemRes.insertId;
    const qty = Math.max(0, Number(initialStock || 0));
    await ensureDefaultLocationAndBatch(conn, itemID, qty, Number(unitPrice));

    await conn.commit();
    res.json({ success: true, itemID });
  } catch (err) {
    await conn.rollback();
    res.status(500).json({ success: false, message: err.message });
  } finally {
    conn.release();
  }
});

app.put('/api/items/:id', authMiddleware, async (req, res) => {
  try {
    const { itemName, categoryName, unitPrice, unit, reorderLevel, description } = req.body;
    if (!itemName || unitPrice == null || !unit) {
      return res.status(400).json({ success: false, message: 'Nom, prix et conditionnement requis.' });
    }

    if (categoryName && categoryName.trim()) {
      const catLabel = categoryName.trim();
      let [cats] = await pool.query('SELECT categoryID FROM Category WHERE categoryName = ?', [catLabel]);
      let categoryID;
      if (cats.length === 0) {
        const [cRes] = await pool.query('INSERT INTO Category (categoryName, description) VALUES (?, ?)', [catLabel, 'Catégorie boissons']);
        categoryID = cRes.insertId;
      } else {
        categoryID = cats[0].categoryID;
      }
      await pool.query(
        'UPDATE Item SET categoryID = ?, itemName = ?, unitPrice = ?, unit = ?, reorderLevel = ?, description = ? WHERE itemID = ?',
        [categoryID, itemName.trim(), Number(unitPrice), unit.trim(), Number(reorderLevel || 5), description || '', req.params.id]
      );
    } else {
      await pool.query(
        'UPDATE Item SET itemName = ?, unitPrice = ?, unit = ?, reorderLevel = ?, description = ? WHERE itemID = ?',
        [itemName.trim(), Number(unitPrice), unit.trim(), Number(reorderLevel || 5), description || '', req.params.id]
      );
    }
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

app.delete('/api/items/:id', authMiddleware, async (req, res) => {
  try {
    await pool.query('UPDATE Item SET isActive = FALSE WHERE itemID = ?', [req.params.id]);
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

app.post('/api/stock/adjust', authMiddleware, async (req, res) => {
  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();
    const { itemID, delta, operationType, quantity, reason } = req.body;
    if (!itemID) {
      await conn.rollback();
      return res.status(400).json({ success: false, message: 'Produit requis.' });
    }

    let change;
    let adjType;
    let cleanReason = typeof reason === 'string' ? reason.trim() : '';

    if (operationType !== undefined) {
      const qty = Number(quantity);
      if (!Number.isFinite(qty) || qty <= 0 || !Number.isInteger(qty)) {
        await conn.rollback();
        return res.status(400).json({ success: false, message: 'La quantité doit être un entier positif.' });
      }
      if (!cleanReason) {
        await conn.rollback();
        return res.status(400).json({ success: false, message: 'Un motif d’ajustement est obligatoire.' });
      }
      if (operationType === 'entry') {
        change = qty;
        adjType = 'Entrée';
      } else if (operationType === 'exit') {
        change = -qty;
        adjType = 'Sortie';
      } else {
        await conn.rollback();
        return res.status(400).json({ success: false, message: 'Type d’opération invalide (entry ou exit).' });
      }
    } else {
      change = Number(delta || 0);
      if (!Number.isFinite(change) || change === 0) {
        await conn.rollback();
        return res.status(400).json({ success: false, message: 'Variation de stock invalide.' });
      }
      adjType = change > 0 ? 'Entrée' : 'Sortie';
      if (!cleanReason) cleanReason = 'Ajustement manuel';
    }

    const [stocks] = await conn.query(
      'SELECT stockID, batchID, locationID, quantity FROM Stock WHERE itemID = ? ORDER BY stockID ASC LIMIT 1',
      [itemID]
    );

    let previousStock = 0;
    let newQty;
    let batchID;
    let locationID;

    if (stocks.length === 0) {
      if (change < 0) {
        await conn.rollback();
        return res.status(400).json({ success: false, message: 'Stock insuffisant pour cette sortie (stock actuel : 0).' });
      }
      const [itemRows] = await conn.query('SELECT unitPrice FROM Item WHERE itemID = ?', [itemID]);
      const price = itemRows.length ? itemRows[0].unitPrice : 0;
      const created = await ensureDefaultLocationAndBatch(conn, itemID, change, price);
      batchID = created.batchID;
      locationID = created.locationID;
      newQty = change;
    } else {
      previousStock = Number(stocks[0].quantity);
      newQty = previousStock + change;
      if (newQty < 0) {
        await conn.rollback();
        return res.status(400).json({
          success: false,
          message: `Stock insuffisant : disponible ${previousStock}, sortie demandée ${Math.abs(change)}.`,
        });
      }
      batchID = stocks[0].batchID;
      locationID = stocks[0].locationID;
      await conn.query(
        'UPDATE Stock SET quantity = ?, lastUpdated = CURRENT_TIMESTAMP WHERE stockID = ?',
        [newQty, stocks[0].stockID]
      );
    }

    const actor = (req.user && (req.user.name || req.user.userID)) || 'KeclaSARL';

    await conn.query(
      'INSERT INTO StockAdjustment (itemID, batchID, locationID, quantityChange, adjustmentType, reason, adjustedBy, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [itemID, batchID, locationID, change, adjType, cleanReason, actor, 'Completed']
    );

    await conn.query(
      'INSERT INTO StockMovement (itemID, batchID, fromLocationID, toLocationID, quantity, movedBy, reason, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [itemID, batchID, locationID, locationID, Math.abs(change), actor, `[${adjType}] ${cleanReason}`, 'Completed']
    );

    await conn.commit();
    res.json({ success: true, previousStock, newStock: newQty });
  } catch (err) {
    await conn.rollback();
    res.status(500).json({ success: false, message: err.message });
  } finally {
    conn.release();
  }
});

// ==================== SALES & INVOICES ====================
app.get('/api/sales', authMiddleware, async (req, res) => {
  try {
    const [orders] = await pool.query(`
      SELECT so.salesOrderID, so.orderDate, so.subtotal, so.discount, so.totalAmount,
             so.status, so.createdBy, so.notes, c.customerName,
             inv.invoiceID, COALESCE(inv.status, so.status) AS paymentStatus
      FROM SalesOrder so
      JOIN Customer c ON so.customerID = c.customerID
      LEFT JOIN Invoice inv ON so.salesOrderID = inv.salesOrderID
      ORDER BY so.orderDate DESC
      LIMIT 50
    `);
    res.json({ success: true, orders });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

app.get('/api/sales/:id', authMiddleware, async (req, res) => {
  try {
    const [orders] = await pool.query(`
      SELECT so.*, c.customerName, c.phone, c.address,
             inv.invoiceID, COALESCE(inv.status, so.status) AS paymentStatus,
             inv.amountPaid, inv.balance
      FROM SalesOrder so
      JOIN Customer c ON so.customerID = c.customerID
      LEFT JOIN Invoice inv ON so.salesOrderID = inv.salesOrderID
      WHERE so.salesOrderID = ?
    `, [req.params.id]);
    if (orders.length === 0) return res.status(404).json({ success: false, message: 'Facture introuvable.' });

    const [items] = await pool.query(`
      SELECT soi.*, i.itemName, i.unit
      FROM SalesOrderItem soi
      JOIN Item i ON soi.itemID = i.itemID
      WHERE soi.salesOrderID = ?
    `, [req.params.id]);

    res.json({ success: true, order: orders[0], items });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

app.post('/api/sales', authMiddleware, async (req, res) => {
  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();
    const { customerName, items, discountAmount = 0, notes = '' } = req.body;
    const cleanCustomer = (customerName || '').trim();
    if (!cleanCustomer) {
      await conn.rollback();
      return res.status(400).json({ success: false, message: 'Le nom du client est obligatoire.' });
    }
    if (!Array.isArray(items) || items.length === 0) {
      await conn.rollback();
      return res.status(400).json({ success: false, message: 'Ajoutez au moins une boisson à la facture.' });
    }

    let [custRows] = await conn.query('SELECT customerID FROM Customer WHERE customerName = ?', [cleanCustomer]);
    let customerID;
    if (custRows.length === 0) {
      const [cRes] = await conn.query(
        'INSERT INTO Customer (customerName, contactPerson, phone, address, customerType) VALUES (?, ?, ?, ?, ?)',
        [cleanCustomer, cleanCustomer, '600000000', 'Yaoundé, Jouvence', 'Individual']
      );
      customerID = cRes.insertId;
    } else {
      customerID = custRows[0].customerID;
    }

    let subtotal = 0;
    for (const line of items) {
      subtotal += Number(line.quantity) * Number(line.unitPrice);
    }
    const discount = Number(discountAmount || 0);
    const totalAmount = Math.max(0, subtotal - discount);

    const [soRes] = await conn.query(
      'INSERT INTO SalesOrder (customerID, subtotal, tax, discount, totalAmount, status, createdBy, notes) VALUES (?, ?, 0, ?, ?, ?, ?, ?)',
      [customerID, subtotal, discount, totalAmount, 'Completed', req.user.name || 'KeclaSARL', notes]
    );
    const salesOrderID = soRes.insertId;

    for (const line of items) {
      const qty = Number(line.quantity);
      const unitPrice = Number(line.unitPrice);
      const [batchRows] = await conn.query('SELECT batchID FROM Batch WHERE itemID = ? ORDER BY batchID ASC LIMIT 1', [line.itemID]);
      if (batchRows.length === 0) {
        await ensureDefaultLocationAndBatch(conn, line.itemID, 0, unitPrice);
      }
      const [bRows2] = await conn.query('SELECT batchID FROM Batch WHERE itemID = ? ORDER BY batchID ASC LIMIT 1', [line.itemID]);
      const batchID = bRows2[0].batchID;

      await conn.query(
        'INSERT INTO SalesOrderItem (salesOrderID, itemID, batchID, quantity, unitPrice, discount, totalPrice) VALUES (?, ?, ?, ?, ?, 0, ?)',
        [salesOrderID, line.itemID, batchID, qty, unitPrice, qty * unitPrice]
      );

      // Decrement stock safely
      const [stockRows] = await conn.query('SELECT stockID, locationID, quantity FROM Stock WHERE itemID = ? ORDER BY stockID ASC LIMIT 1', [line.itemID]);
      if (stockRows.length > 0) {
        const newQty = Math.max(0, Number(stockRows[0].quantity) - qty);
        await conn.query('UPDATE Stock SET quantity = ?, lastUpdated = CURRENT_TIMESTAMP WHERE stockID = ?', [newQty, stockRows[0].stockID]);
        await conn.query(
          'INSERT INTO StockMovement (itemID, batchID, fromLocationID, toLocationID, quantity, movedBy, reason, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
          [line.itemID, batchID, stockRows[0].locationID, stockRows[0].locationID, qty, req.user.name || 'KeclaSARL', `Vente #FAC-${salesOrderID}`, 'Completed']
        );
      }
    }

    await conn.query(
      'INSERT INTO Invoice (salesOrderID, customerID, dueDate, subtotal, tax, totalAmount, amountPaid, balance, status) VALUES (?, ?, CURDATE(), ?, 0, ?, ?, 0, ?)',
      [salesOrderID, customerID, subtotal, totalAmount, totalAmount, 'Paid']
    );

    await conn.commit();
    res.json({ success: true, salesOrderID, totalAmount, customerName: cleanCustomer });
  } catch (err) {
    await conn.rollback();
    res.status(500).json({ success: false, message: err.message });
  } finally {
    conn.release();
  }
});

// ==================== EXCEL EXPORT DATA ====================
app.get('/api/exports/data', authMiddleware, async (req, res) => {
  try {
    const { startDate, endDate, categoryName, itemID } = req.query;
    const dateRegex = /^\d{4}-\d{2}-\d{2}$/;

    if (startDate && !dateRegex.test(startDate)) {
      return res.status(400).json({ success: false, message: 'Format de date de début invalide (AAAA-MM-JJ).' });
    }
    if (endDate && !dateRegex.test(endDate)) {
      return res.status(400).json({ success: false, message: 'Format de date de fin invalide (AAAA-MM-JJ).' });
    }
    if (startDate && endDate && startDate > endDate) {
      return res.status(400).json({ success: false, message: 'La date de début doit précéder la date de fin.' });
    }

    const itemWhere = ['i.isActive = TRUE'];
    const itemParams = [];
    if (categoryName && categoryName.trim()) {
      itemWhere.push('c.categoryName = ?');
      itemParams.push(categoryName.trim());
    }
    if (itemID && Number(itemID) > 0) {
      itemWhere.push('i.itemID = ?');
      itemParams.push(Number(itemID));
    }

    const [catalogueRows] = await pool.query(`
      SELECT i.itemID, i.itemName, c.categoryName, i.unit, i.unitPrice, i.reorderLevel,
             COALESCE(SUM(s.quantity), 0) AS currentStock
      FROM Item i
      JOIN Category c ON i.categoryID = c.categoryID
      LEFT JOIN Stock s ON i.itemID = s.itemID
      WHERE ${itemWhere.join(' AND ')}
      GROUP BY i.itemID, i.itemName, c.categoryName, i.unit, i.unitPrice, i.reorderLevel
      ORDER BY c.categoryName ASC, i.itemName ASC
    `, itemParams);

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

    // Current stock map for movement previous/resulting stock reconstruction
    const [allStocks] = await pool.query(`
      SELECT itemID, COALESCE(SUM(quantity), 0) AS currentStock
      FROM Stock
      GROUP BY itemID
    `);
    const stockMap = new Map();
    for (const s of allStocks) {
      stockMap.set(Number(s.itemID), Number(s.currentStock || 0));
    }

    // Fetch all movements for matching items so previous/resulting stock is exact
    const movWhere = ['1=1'];
    const movParams = [];
    if (categoryName && categoryName.trim()) {
      movWhere.push('c.categoryName = ?');
      movParams.push(categoryName.trim());
    }
    if (itemID && Number(itemID) > 0) {
      movWhere.push('sm.itemID = ?');
      movParams.push(Number(itemID));
    }

    const [rawMovements] = await pool.query(`
      SELECT sm.movementID, sm.itemID, sm.quantity, sm.movementDate, sm.movedBy, sm.reason,
             i.itemName, i.unit, c.categoryName
      FROM StockMovement sm
      JOIN Item i ON sm.itemID = i.itemID
      JOIN Category c ON i.categoryID = c.categoryID
      WHERE ${movWhere.join(' AND ')}
      ORDER BY sm.movementDate DESC, sm.movementID DESC
    `, movParams);

    const runningByItem = new Map(stockMap);
    const enrichedMovements = rawMovements.map((m) => {
      const id = Number(m.itemID);
      const qty = Number(m.quantity || 0);
      const reasonStr = m.reason || '';
      let movementType = 'Sortie';
      let signedDelta = -qty;
      if (reasonStr.startsWith('[Entrée]')) {
        movementType = 'Entrée';
        signedDelta = qty;
      } else if (reasonStr.startsWith('Vente')) {
        movementType = 'Vente';
        signedDelta = -qty;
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
        reason: reasonStr,
        movedBy: m.movedBy || '',
      };
    });

    const movements = enrichedMovements.filter((m) => {
      const d = new Date(m.movementDate).toISOString().slice(0, 10);
      if (startDate && d < startDate) return false;
      if (endDate && d > endDate) return false;
      return true;
    });

    // Sales history & items
    const salesWhere = ['1=1'];
    const salesParams = [];
    if (startDate) {
      salesWhere.push('DATE(so.orderDate) >= ?');
      salesParams.push(startDate);
    }
    if (endDate) {
      salesWhere.push('DATE(so.orderDate) <= ?');
      salesParams.push(endDate);
    }
    if (categoryName && categoryName.trim()) {
      salesWhere.push('cat.categoryName = ?');
      salesParams.push(categoryName.trim());
    }
    if (itemID && Number(itemID) > 0) {
      salesWhere.push('soi.itemID = ?');
      salesParams.push(Number(itemID));
    }

    const [saleLines] = await pool.query(`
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
    `, salesParams);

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
      if (!byCategoryMap.has(catKey)) {
        byCategoryMap.set(catKey, { categoryName: catKey, quantity: 0, revenue: 0 });
      }
      const catEntry = byCategoryMap.get(catKey);
      catEntry.quantity += q;
      catEntry.revenue += lineTotal;
    }

    const sales = Array.from(salesMap.values()).map((s) => ({
      ...s,
      productsText: s.products.join(', '),
    }));

    const isItemFiltered = Boolean((categoryName && categoryName.trim()) || (itemID && Number(itemID) > 0));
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

    res.json({
      success: true,
      catalogue,
      inventory,
      movements,
      sales,
      revenueSummary,
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`KeclaSARL API démarrée sur http://localhost:${PORT}`);
});
