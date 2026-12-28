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

    // 4. Il faut au moins un dépôt.
    const [[{ nLoc }]] = await conn.query('SELECT COUNT(*) AS nLoc FROM Location');
    if (nLoc === 0) {
      await conn.query(
        "INSERT INTO Location (locationName, locationType, address) VALUES ('Dépôt Principal Jouvence', 'Dépôt', 'Yaoundé, Quartier Jouvence')"
      );
      console.log('[migrate] Dépôt principal créé.');
    }

    // 5. Dépôt de rattachement des comptes (NULL = gérant, accès à tous les dépôts).
    if (!(await columnExists(conn, 'Admin', 'locationID'))) {
      await conn.query('ALTER TABLE Admin ADD COLUMN locationID INT NULL');
      await conn.query(
        'ALTER TABLE Admin ADD CONSTRAINT fk_admin_location FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT'
      );
      console.log('[migrate] Admin.locationID ajouté.');
    }
    // Rôles : SUPER_ADMIN (tous les dépôts), ADMIN (chef d'un dépôt), CAISSIER.
    // Un ancien gérant sans dépôt devient super admin ; un rôle inconnu aussi.
    await conn.query(
      "UPDATE Admin SET role = 'SUPER_ADMIN', locationID = NULL WHERE (role = 'ADMIN' AND locationID IS NULL) OR role NOT IN ('SUPER_ADMIN', 'ADMIN', 'CAISSIER')"
    );

    // 6. Chaque vente est liée à un dépôt ; les anciennes vont au premier dépôt.
    if (!(await columnExists(conn, 'SalesOrder', 'locationID'))) {
      await conn.query('ALTER TABLE SalesOrder ADD COLUMN locationID INT NULL');
      await conn.query(
        'ALTER TABLE SalesOrder ADD CONSTRAINT fk_salesorder_location FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT'
      );
      await conn.query('CREATE INDEX idx_salesorder_location ON SalesOrder(locationID)');
      console.log('[migrate] SalesOrder.locationID ajouté.');
    }
    await conn.query(
      'UPDATE SalesOrder SET locationID = (SELECT MIN(locationID) FROM Location) WHERE locationID IS NULL'
    );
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
