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
    const { itemName, unitPrice, unit, reorderLevel, description } = req.body;
    await pool.query(
      'UPDATE Item SET itemName = ?, unitPrice = ?, unit = ?, reorderLevel = ?, description = ? WHERE itemID = ?',
      [itemName.trim(), Number(unitPrice), unit.trim(), Number(reorderLevel || 5), description || '', req.params.id]
    );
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
    const { itemID, delta } = req.body;
    const change = Number(delta || 0);
    const [stocks] = await conn.query('SELECT stockID, quantity FROM Stock WHERE itemID = ? ORDER BY stockID ASC LIMIT 1', [itemID]);
    if (stocks.length === 0) {
      const [itemRows] = await conn.query('SELECT unitPrice FROM Item WHERE itemID = ?', [itemID]);
      const price = itemRows.length ? itemRows[0].unitPrice : 0;
      await ensureDefaultLocationAndBatch(conn, itemID, Math.max(0, change), price);
    } else {
      const newQty = Math.max(0, Number(stocks[0].quantity) + change);
      await conn.query('UPDATE Stock SET quantity = ?, lastUpdated = CURRENT_TIMESTAMP WHERE stockID = ?', [newQty, stocks[0].stockID]);
    }
    await conn.commit();
    res.json({ success: true });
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
      SELECT so.salesOrderID, so.orderDate, so.totalAmount, so.status, so.createdBy, so.notes,
             c.customerName
      FROM SalesOrder so
      JOIN Customer c ON so.customerID = c.customerID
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
      SELECT so.*, c.customerName, c.phone, c.address
      FROM SalesOrder so
      JOIN Customer c ON so.customerID = c.customerID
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
      const [stockRows] = await conn.query('SELECT stockID, quantity FROM Stock WHERE itemID = ? ORDER BY stockID ASC LIMIT 1', [line.itemID]);
      if (stockRows.length > 0) {
        const newQty = Math.max(0, Number(stockRows[0].quantity) - qty);
        await conn.query('UPDATE Stock SET quantity = ?, lastUpdated = CURRENT_TIMESTAMP WHERE stockID = ?', [newQty, stockRows[0].stockID]);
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

app.listen(PORT, '0.0.0.0', () => {
  console.log(`KeclaSARL API démarrée sur http://localhost:${PORT}`);
});
