const fs = require('fs');
const path = require('path');
const mysql = require('mysql2/promise');
const pool = require('./db');

async function init() {
  const schemaPath = path.join(__dirname, 'database_schema.sql');
  const sql = fs.readFileSync(schemaPath, 'utf8');
  const cfg = pool.pool.config.connectionConfig;
  const conn = await mysql.createConnection({
    host: cfg.host,
    port: cfg.port,
    user: cfg.user,
    password: cfg.password,
    allowPublicKeyRetrieval: cfg.allowPublicKeyRetrieval,
    multipleStatements: true
  });
  await conn.query(sql);
  await conn.end();
  console.log('Base de données keclasarl_stock initialisée avec succès (vierge, prête à remplir).');
  process.exit(0);
}

init().catch((err) => {
  console.error('Erreur initialisation MySQL:', err.message);
  process.exit(1);
});
