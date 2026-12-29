// ATTENTION : ce script SUPPRIME toutes les tables puis recrée une base vide.
// Usage : node init-db.js --force
// En production (NODE_ENV=production), il faut en plus CONFIRM_RESET=keclasarl_stock.
const fs = require('fs');
const path = require('path');
const mysql = require('mysql2/promise');
const config = require('./config');

async function init() {
  if (!process.argv.includes('--force')) {
    console.error(
      'Ce script efface TOUTES les données de la base "' + config.db.database + '".\n' +
        'Relancez avec : node init-db.js --force'
    );
    process.exit(1);
  }
  if (process.env.NODE_ENV === 'production' && process.env.CONFIRM_RESET !== config.db.database) {
    console.error(
      'Refusé en production. Pour confirmer, définissez CONFIRM_RESET=' + config.db.database
    );
    process.exit(1);
  }

  const { database, ...connCfg } = config.db;
  if (!/^[A-Za-z0-9_]+$/.test(database)) throw new Error('DB_NAME invalide.');
  // Le schéma est écrit pour keclasarl_stock : on l'adapte à DB_NAME.
  const sql = fs
    .readFileSync(path.join(__dirname, 'database_schema.sql'), 'utf8')
    .replace(/\bkeclasarl_stock\b/g, database);
  const conn = await mysql.createConnection({ ...connCfg, multipleStatements: true });
  await conn.query(sql);
  await conn.end();
  console.log(`Base de données ${database} initialisée (vierge, prête à remplir).`);
  process.exit(0);
}

init().catch((err) => {
  console.error('Erreur initialisation MySQL:', err.message);
  process.exit(1);
});
