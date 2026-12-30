// Protections transverses : en-têtes HTTP, verrouillage après échecs de connexion, journal d'audit.

/**
 * En-têtes de sécurité pour une API JSON (aucune page HTML n'est servie ici).
 * En production, HSTS impose HTTPS au navigateur.
 */
function securityHeaders({ isDev }) {
  return (req, res, next) => {
    res.set({
      'X-Content-Type-Options': 'nosniff',
      'X-Frame-Options': 'DENY',
      'Referrer-Policy': 'no-referrer',
      'Cross-Origin-Resource-Policy': 'cross-origin',
      'Content-Security-Policy': "default-src 'none'; frame-ancestors 'none'",
      'Cache-Control': 'no-store',
    });
    if (!isDev) res.set('Strict-Transport-Security', 'max-age=31536000; includeSubDomains');
    next();
  };
}

/** En production, refuse les requêtes arrivées en HTTP simple (derrière le proxy Railway). */
function requireHttps({ isDev }) {
  return (req, res, next) => {
    if (isDev || req.secure || req.path === '/api/health') return next();
    res.status(403).json({ success: false, message: 'HTTPS obligatoire.' });
  };
}

/**
 * Verrouillage par identifiant : après `maxFailures` échecs, l'identifiant est bloqué
 * pendant `lockMs`, quelle que soit l'adresse IP (complète la limite par IP).
 */
function createLoginGuard({ maxFailures = 5, lockMs = 15 * 60 * 1000 } = {}) {
  const entries = new Map();
  const keyOf = (userID) => String(userID || '').trim().toLowerCase();
  setInterval(() => {
    const now = Date.now();
    for (const [k, e] of entries) if (e.until && e.until <= now) entries.delete(k);
  }, lockMs).unref();
  return {
    /** Millisecondes restantes de blocage, ou 0. */
    lockedFor(userID) {
      const e = entries.get(keyOf(userID));
      if (!e || !e.until) return 0;
      const left = e.until - Date.now();
      if (left <= 0) {
        entries.delete(keyOf(userID));
        return 0;
      }
      return left;
    },
    fail(userID) {
      const k = keyOf(userID);
      const e = entries.get(k) || { count: 0, until: 0 };
      e.count += 1;
      if (e.count >= maxFailures) e.until = Date.now() + lockMs;
      entries.set(k, e);
    },
    success(userID) {
      entries.delete(keyOf(userID));
    },
  };
}

/**
 * Écrit une ligne dans le journal d'audit. Ne fait jamais échouer l'action elle-même :
 * une erreur d'écriture du journal est seulement signalée dans les logs du serveur.
 * `db` peut être le pool ou la connexion d'une transaction (la ligne suit alors la transaction).
 */
async function audit(db, req, action, { targetType = null, targetID = null, details = null, locationID, actor } = {}) {
  const user = actor || req.user || {};
  try {
    await db.query(
      `INSERT INTO AuditLog (adminID, actorName, actorRole, locationID, action, targetType, targetID, details, ip)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        user.adminID || null,
        (user.name || user.userID || null) && String(user.name || user.userID).slice(0, 100),
        user.role || null,
        locationID !== undefined ? locationID : user.locationID || null,
        action,
        targetType,
        targetID || null,
        details ? JSON.stringify(details).slice(0, 2000) : null,
        String(req.ip || '').slice(0, 64) || null,
      ]
    );
  } catch (err) {
    console.error('[audit]', action, err.message);
  }
}

module.exports = { securityHeaders, requireHttps, createLoginGuard, audit };
