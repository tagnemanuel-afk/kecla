// Migrations idempotentes appliquées au démarrage du serveur.
// Elles ne suppriment aucune donnée.
const pool = require('./db');

async function columnExists(conn, table, column) {
  const [rows] = await conn.query(
    `SELECT 1 FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND COLUMN_NAME = ?`,
    [table, column]
  );
  return rows.length > 0;
}

async function uniqueIndexesOn(conn, table, column) {
  const [rows] = await conn.query(
    `SELECT DISTINCT INDEX_NAME FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND COLUMN_NAME = ?
       AND NON_UNIQUE = 0 AND INDEX_NAME <> 'PRIMARY'`,
    [table, column]
  );
  return rows.map((r) => r.INDEX_NAME);
}

async function indexExists(conn, table, indexName) {
  const [rows] = await conn.query(
    `SELECT 1 FROM information_schema.STATISTICS
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND INDEX_NAME = ?`,
    [table, indexName]
  );
  return rows.length > 0;
}

async function migrate() {
  const conn = await pool.getConnection();
  try {
    // 1. Type de mouvement explicite (au lieu de le deviner depuis le motif).
    if (!(await columnExists(conn, 'StockMovement', 'movementType'))) {
      await conn.query('ALTER TABLE StockMovement ADD COLUMN movementType VARCHAR(20) NULL AFTER quantity');
      await conn.query(`UPDATE StockMovement SET movementType = CASE
          WHEN reason LIKE '[Entrée]%' THEN 'Entrée'
          WHEN reason LIKE 'Vente%' THEN 'Vente'
          ELSE 'Sortie' END
        WHERE movementType IS NULL`);
      console.log('[migrate] StockMovement.movementType ajouté et rempli.');
    }

    // 2. Plusieurs clients peuvent porter le même nom.
    for (const idx of await uniqueIndexesOn(conn, 'Customer', 'customerName')) {
      await conn.query(`ALTER TABLE Customer DROP INDEX \`${idx}\``);
      console.log(`[migrate] Index unique Customer.${idx} supprimé.`);
    }
    if (!(await indexExists(conn, 'Customer', 'idx_customer_name'))) {
      await conn.query('CREATE INDEX idx_customer_name ON Customer(customerName)');
    }

    // 3. Retirer le faux numéro de téléphone inséré automatiquement.
    await conn.query("UPDATE Customer SET phone = NULL WHERE phone = '600000000'");
  } finally {
    conn.release();
  }
}

module.exports = migrate;

if (require.main === module) {
  migrate()
    .then(() => {
      console.log('Migrations terminées.');
      process.exit(0);
    })
    .catch((err) => {
      console.error('Erreur de migration :', err.message);
      process.exit(1);
    });
}
