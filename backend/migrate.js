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

    // 4. (Retiré) Il n'y a plus de dépôt créé d'office : chaque administrateur crée le sien.

    // 5. Dépôt du compte (NULL = super admin, ou administrateur qui n'a pas encore créé son dépôt).
    if (!(await columnExists(conn, 'Admin', 'locationID'))) {
      await conn.query('ALTER TABLE Admin ADD COLUMN locationID INT NULL');
      await conn.query(
        'ALTER TABLE Admin ADD CONSTRAINT fk_admin_location FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT'
      );
      console.log('[migrate] Admin.locationID ajouté.');
    }
    // Rôles : SUPER_ADMIN, ADMIN (administrateur d'un dépôt), MAGASINIER, CAISSIER.
    // Un rôle inconnu reçoit le rôle le plus limité.
    await conn.query(
      "UPDATE Admin SET role = 'CAISSIER' WHERE role NOT IN ('SUPER_ADMIN', 'ADMIN', 'MAGASINIER', 'CAISSIER')"
    );
    await conn.query("UPDATE Admin SET locationID = NULL WHERE role = 'SUPER_ADMIN'");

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

    // 7. Produits et clients appartiennent à un dépôt (chaque dépôt est séparé des autres).
    if (!(await columnExists(conn, 'Item', 'locationID'))) {
      await conn.query('ALTER TABLE Item ADD COLUMN locationID INT NULL');
      await conn.query(
        'ALTER TABLE Item ADD CONSTRAINT fk_item_location FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT'
      );
      await conn.query('CREATE INDEX idx_item_location ON Item(locationID)');
      console.log('[migrate] Item.locationID ajouté.');
    }
    await conn.query('UPDATE Item SET locationID = (SELECT MIN(locationID) FROM Location) WHERE locationID IS NULL');
    if (!(await columnExists(conn, 'Customer', 'locationID'))) {
      await conn.query('ALTER TABLE Customer ADD COLUMN locationID INT NULL');
      await conn.query(
        'ALTER TABLE Customer ADD CONSTRAINT fk_customer_location FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT'
      );
      await conn.query('CREATE INDEX idx_customer_location ON Customer(locationID)');
      console.log('[migrate] Customer.locationID ajouté.');
    }
    await conn.query(`UPDATE Customer c SET c.locationID = COALESCE(
        (SELECT MIN(so.locationID) FROM SalesOrder so WHERE so.customerID = c.customerID),
        (SELECT MIN(locationID) FROM Location))
      WHERE c.locationID IS NULL`);

    // 8. Deux dépôts peuvent avoir le même nom, deux produits le même code-barres.
    for (const idx of await uniqueIndexesOn(conn, 'Location', 'locationName')) {
      await conn.query(`ALTER TABLE Location DROP INDEX \`${idx}\``);
      console.log(`[migrate] Index unique Location.${idx} supprimé.`);
    }
    for (const idx of await uniqueIndexesOn(conn, 'Item', 'barcode')) {
      await conn.query(`ALTER TABLE Item DROP INDEX \`${idx}\``);
      console.log(`[migrate] Index unique Item.${idx} supprimé.`);
    }

    // 9. Révocation des sessions (changement de mot de passe, désactivation).
    if (!(await columnExists(conn, 'Admin', 'tokensValidAfter'))) {
      await conn.query('ALTER TABLE Admin ADD COLUMN tokensValidAfter DATETIME NULL');
      console.log('[migrate] Admin.tokensValidAfter ajouté.');
    }

    // 10. Une vente envoyée deux fois (double clic, réseau lent) n'est enregistrée qu'une fois.
    if (!(await columnExists(conn, 'SalesOrder', 'requestKey'))) {
      await conn.query('ALTER TABLE SalesOrder ADD COLUMN requestKey VARCHAR(64) NULL');
      await conn.query('CREATE UNIQUE INDEX uq_salesorder_request ON SalesOrder(locationID, requestKey)');
      console.log('[migrate] SalesOrder.requestKey ajouté.');
    }

    // 12. Moyen de paiement de la vente (espèces par défaut pour les ventes déjà enregistrées).
    if (!(await columnExists(conn, 'SalesOrder', 'paymentMethod'))) {
      await conn.query("ALTER TABLE SalesOrder ADD COLUMN paymentMethod VARCHAR(20) NOT NULL DEFAULT 'ESPECES'");
      console.log('[migrate] SalesOrder.paymentMethod ajouté.');
    }

    // 11. Journal des actions sensibles.
    await conn.query(`CREATE TABLE IF NOT EXISTS AuditLog (
      auditID BIGINT AUTO_INCREMENT PRIMARY KEY,
      createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
      adminID INT NULL,
      actorName VARCHAR(100) NULL,
      actorRole VARCHAR(50) NULL,
      locationID INT NULL,
      action VARCHAR(50) NOT NULL,
      targetType VARCHAR(30) NULL,
      targetID INT NULL,
      details TEXT,
      ip VARCHAR(64) NULL,
      INDEX idx_audit_location (locationID, createdAt),
      INDEX idx_audit_created (createdAt)
    ) ENGINE=InnoDB`);

    // 13. Catalogue : prix par défaut fixés par le super admin, et lien produit -> article du catalogue.
    //     priceIsCustom = le dépôt a choisi son propre prix (il ne suit plus le prix du catalogue).
    await conn.query(`CREATE TABLE IF NOT EXISTS CataloguePrice (
      catalogKey VARCHAR(120) PRIMARY KEY,
      price DECIMAL(10,2) NOT NULL,
      updatedBy VARCHAR(100) NULL,
      updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    ) ENGINE=InnoDB`);
    if (!(await columnExists(conn, 'Item', 'catalogKey'))) {
      await conn.query('ALTER TABLE Item ADD COLUMN catalogKey VARCHAR(120) NULL');
      await conn.query('ALTER TABLE Item ADD COLUMN priceIsCustom BOOLEAN NOT NULL DEFAULT FALSE');
      await conn.query('CREATE INDEX idx_item_catalog ON Item(catalogKey)');
      console.log('[migrate] Item.catalogKey et Item.priceIsCustom ajoutés.');
    }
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
