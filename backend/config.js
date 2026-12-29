// Configuration centralisée. En dehors du mode développement, les secrets
// doivent obligatoirement venir des variables d'environnement.
const isDev = process.env.NODE_ENV === 'development';

function required(name, devFallback) {
  const value = process.env[name];
  if (value && value.trim()) return value.trim();
  if (isDev && devFallback !== undefined) {
    console.warn(`[config] ${name} absent : valeur de développement utilisée.`);
    return devFallback;
  }
  throw new Error(
    `Variable d'environnement ${name} manquante. ` +
      `Définissez-la (ou lancez avec NODE_ENV=development pour le local).`
  );
}

const JWT_SECRET = required('JWT_SECRET', 'dev_only_secret_change_me');
if (!isDev && JWT_SECRET.length < 32) {
  throw new Error('JWT_SECRET doit contenir au moins 32 caractères.');
}

const config = {
  isDev,
  port: Number(process.env.PORT || 3001),
  jwtSecret: JWT_SECRET,
  jwtExpiresIn: process.env.JWT_EXPIRES_IN || '7d',
  db: {
    host: required('DB_HOST', 'localhost'),
    port: Number(process.env.DB_PORT || 3306),
    user: required('DB_USER', 'root'),
    password: required('DB_PASSWORD', 'root'),
    database: process.env.DB_NAME || 'keclasarl_stock',
    allowPublicKeyRetrieval: process.env.DB_ALLOW_PUBLIC_KEY_RETRIEVAL !== 'false',
  },
  // Liste séparée par des virgules, ex : https://kecla.vercel.app,http://localhost:8081
  corsOrigins: (process.env.CORS_ORIGINS || '')
    .split(',')
    .map((s) => s.trim().replace(/\/+$/, ''))
    .filter(Boolean),
};

module.exports = config;
