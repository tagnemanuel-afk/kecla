// Usage : npm run test:e2e -- http://localhost:3998
// À lancer UNIQUEMENT contre un serveur local en NODE_ENV=development, sur une base vide jetable.
// Jamais contre la production : le script crée des comptes, des produits et des ventes.
const BASE = process.argv[2] || 'http://localhost:3998';
let pass = 0, fail = 0, ipN = 1;
const results = [];
function check(name, cond, extra = '') {
  if (cond) pass++; else fail++;
  results.push(`${cond ? 'OK  ' : 'FAIL'} ${name}${cond ? '' : '  ' + extra}`);
}
async function api(path, { method = 'GET', body, token, headers = {}, ip } = {}) {
  const h = { 'Content-Type': 'application/json', 'X-Forwarded-For': ip || `10.0.${Math.floor(ipN / 250)}.${ipN++ % 250}`, ...headers };
  if (token) h.Authorization = `Bearer ${token}`;
  const r = await fetch(BASE + path, { method, headers: h, body: body ? JSON.stringify(body) : undefined });
  let data = null; try { data = await r.json(); } catch {}
  return { status: r.status, data, headers: r.headers };
}
const login = async (userID, password) => (await api('/api/auth/login', { method: 'POST', body: { userID, password } })).data?.token;
const PW = 'MotDePasse-Test-123';

// --- En-têtes
const health = await api('/api/health');
check('en-tête nosniff', health.headers.get('x-content-type-options') === 'nosniff');
check('en-tête X-Frame-Options DENY', health.headers.get('x-frame-options') === 'DENY');
check('CSP présente', (health.headers.get('content-security-policy') || '').includes("default-src 'none'"));
check('x-powered-by masqué', !health.headers.get('x-powered-by'));
check('pas de cache des réponses API', health.headers.get('cache-control') === 'no-store');

// --- Installation
let r = await api('/api/auth/register', { method: 'POST', body: { userID: 'super', name: 'Super', email: 's@t.cm', password: PW } });
check('premier compte = super admin', r.data?.user?.role === 'SUPER_ADMIN', JSON.stringify(r.data));
const superT = r.data.token;
r = await api('/api/auth/register', { method: 'POST', body: { userID: 'intrus', name: 'X', email: 'x@t.cm', password: PW } });
check('inscription libre refusée ensuite', r.status === 403 || r.status === 401, r.status);

for (const u of ['mere', 'tante']) {
  r = await api('/api/auth/register', { method: 'POST', token: superT, body: { userID: u, name: u, email: `${u}@t.cm`, password: PW, role: 'ADMIN' } });
  check(`super crée l'admin ${u}`, r.data?.user?.role === 'ADMIN', JSON.stringify(r.data));
}
const mereT = await login('mere', PW), tanteT = await login('tante', PW);
r = await api('/api/locations', { method: 'POST', token: mereT, body: { locationName: 'Dépôt Mère', address: 'Jouvence' } });
check('mère crée son dépôt', r.status === 200, JSON.stringify(r.data));
r = await api('/api/locations', { method: 'POST', token: tanteT, body: { locationName: 'Dépôt Tante', address: 'Mvan' } });
check('tante crée son dépôt', r.status === 200, JSON.stringify(r.data));

for (const [u, role] of [['caisse_mere', 'CAISSIER'], ['mag_mere', 'MAGASINIER']]) {
  r = await api('/api/auth/register', { method: 'POST', token: mereT, body: { userID: u, name: u, email: `${u}@t.cm`, password: PW, role } });
  check(`mère crée ${role}`, r.data?.user?.role === role, JSON.stringify(r.data));
}
let caisseT = await login('caisse_mere', PW);
const magT = await login('mag_mere', PW);

// --- Produits et validation
r = await api('/api/items', { method: 'POST', token: magT, body: { itemName: 'Castel', unit: 'Casier 12', unitPrice: 9000, initialStock: 5, categoryName: 'Bières' } });
check('magasinier crée un produit', r.status === 200, JSON.stringify(r.data));
const castel = r.data?.itemID;
r = await api('/api/items', { method: 'POST', token: mereT, body: { itemName: 'Top', unit: 'Casier 12', unitPrice: 4000, initialStock: 50 } });
const top = r.data?.itemID;
r = await api('/api/items', { method: 'POST', token: caisseT, body: { itemName: 'Pirate', unit: 'x', unitPrice: 1 } });
check('caissier ne crée pas de produit', r.status === 403, r.status);
r = await api('/api/items', { method: 'POST', token: mereT, body: { itemName: 'Neg', unit: 'x', unitPrice: -5 } });
check('prix négatif refusé', r.status === 400, r.status);
r = await api('/api/items', { method: 'POST', token: mereT, body: { itemName: 'Huge', unit: 'x', unitPrice: 1e12 } });
check('prix absurde refusé', r.status === 400, r.status);
for (const q of [0, -1, 1.5, 'abc', 5e6]) {
  r = await api('/api/stock/adjust', { method: 'POST', token: mereT, body: { itemID: top, operationType: 'entry', quantity: q, reason: 'test' } });
  check(`quantité invalide refusée (${q})`, r.status === 400, r.status);
}
r = await api('/api/stock/adjust', { method: 'POST', token: caisseT, body: { itemID: top, operationType: 'entry', quantity: 5, reason: 'vol' } });
check('caissier ne modifie pas le stock', r.status === 403, r.status);
r = await api('/api/stock/adjust', { method: 'POST', token: mereT, body: { itemID: top, operationType: 'exit', quantity: 9999, reason: 'x' } });
check('sortie au-delà du stock refusée', r.status >= 400 && r.status < 500, r.status);

// --- Isolation entre dépôts (IDOR)
r = await api('/api/dashboard', { token: tanteT });
check('tante ne voit pas les produits de la mère', Array.isArray(r.data?.items) && r.data.items.length === 0, JSON.stringify(r.data).slice(0, 200));
r = await api(`/api/items/${castel}`, { method: 'PUT', token: tanteT, body: { itemName: 'Volé', unit: 'x', unitPrice: 1 } });
check('tante ne modifie pas un produit de la mère', r.status === 404 || r.status === 403, r.status);
r = await api(`/api/items/${castel}`, { method: 'DELETE', token: tanteT });
check('tante ne supprime pas un produit de la mère', r.status === 404 || r.status === 403, r.status);
r = await api('/api/stock/adjust', { method: 'POST', token: tanteT, body: { itemID: castel, operationType: 'exit', quantity: 1, reason: 'x' } });
check('tante ne touche pas au stock de la mère', r.status === 404 || r.status === 403 || r.status === 400, r.status);
r = await api('/api/sales', { method: 'POST', token: tanteT, body: { customerName: 'X', items: [{ itemID: castel, quantity: 1 }] } });
check('tante ne vend pas un produit de la mère', r.status === 400 || r.status === 404, r.status);
r = await api('/api/dashboard', { token: superT });
check('super admin ne voit pas le stock', r.status === 403, r.status);

// --- Ventes : calcul serveur, remise, doublons
r = await api('/api/sales', { method: 'POST', token: magT, body: { customerName: 'X', items: [{ itemID: top, quantity: 1 }] } });
check('magasinier ne vend pas', r.status === 403, r.status);
r = await api('/api/sales', { method: 'POST', token: caisseT, body: { customerName: 'Bar', items: [{ itemID: top, quantity: 2, unitPrice: 1 }], totalAmount: 1 } });
check('prix envoyés par le client ignorés (total = 8000)', r.data?.totalAmount === 8000, JSON.stringify(r.data));
r = await api('/api/sales', { method: 'POST', token: caisseT, body: { customerName: 'Bar', discountAmount: 999999, items: [{ itemID: top, quantity: 1 }] } });
check('remise > sous-total refusée', r.status === 400, r.status);
r = await api('/api/sales', { method: 'POST', token: caisseT, body: { customerName: 'Bar', discountAmount: -100, items: [{ itemID: top, quantity: 1 }] } });
check('remise négative refusée', r.status === 400, r.status);
r = await api('/api/sales', { method: 'POST', token: caisseT, body: { customerName: 'Bar', discountAmount: 1000, items: [{ itemID: top, quantity: 2 }] } });
check('remise valide appliquée (7000)', r.data?.totalAmount === 7000, JSON.stringify(r.data));
r = await api('/api/sales', { method: 'POST', token: caisseT, headers: { 'Idempotency-Key': "x'; DROP" }, body: { customerName: 'Bar', items: [{ itemID: top, quantity: 1 }] } });
check('clé de vente invalide refusée', r.status === 400, r.status);

const stockOf = async (id) => (await api('/api/dashboard', { token: mereT })).data.items.find((i) => i.itemID === id);
const before = await stockOf(top);
const key = 'cle-test-' + Date.now();
const body = { customerName: 'Double clic', items: [{ itemID: top, quantity: 3 }] };
const a1 = await api('/api/sales', { method: 'POST', token: caisseT, headers: { 'Idempotency-Key': key }, body });
const a2 = await api('/api/sales', { method: 'POST', token: caisseT, headers: { 'Idempotency-Key': key }, body });
check('même clé → même facture', a1.data?.salesOrderID && a1.data.salesOrderID === a2.data?.salesOrderID && a2.data.duplicate === true, JSON.stringify([a1.data, a2.data]));
const key2 = 'cle-par-' + Date.now();
const par = await Promise.all(Array.from({ length: 6 }, () => api('/api/sales', { method: 'POST', token: caisseT, headers: { 'Idempotency-Key': key2 }, body })));
const ids = new Set(par.map((p) => p.data?.salesOrderID));
check('6 envois simultanés même clé → 1 seule facture', ids.size === 1 && !ids.has(undefined), JSON.stringify(par.map((p) => [p.status, p.data?.salesOrderID])));
const after = await stockOf(top);
const fld = ['currentStock', 'totalStock', 'quantity'].find((f) => before && f in before);
check('stock décrémenté une seule fois par clé (−6)', fld && Number(before[fld]) - Number(after[fld]) === 6, JSON.stringify({ fld, b: before?.[fld], a: after?.[fld] }));

// Ventes concurrentes sur un stock de 5
const conc = await Promise.all(Array.from({ length: 10 }, () => api('/api/sales', { method: 'POST', token: caisseT, body: { customerName: 'Rush', items: [{ itemID: castel, quantity: 1 }] } })));
const okN = conc.filter((c) => c.status === 200).length;
const c2 = await stockOf(castel);
check('10 ventes simultanées sur 5 en stock → 5 réussies, stock 0', okN === 5 && Number(c2[fld]) === 0, JSON.stringify({ okN, s: c2?.[fld] }));

// --- Journal d'audit
r = await api('/api/audit', { token: mereT });
const acts = new Set((r.data?.entries || []).map((e) => e.action));
check('journal mère : ventes, stock, produits', acts.has('vente') && acts.has('produit.creation') && acts.has('depot.creation'), [...acts].join(','));
r = await api('/api/audit', { token: tanteT });
check('journal tante sans les ventes de la mère', !(r.data?.entries || []).some((e) => e.action === 'vente'), JSON.stringify(r.data).slice(0, 200));
r = await api('/api/audit', { token: superT });
const sActs = (r.data?.entries || []).map((e) => e.action);
check('journal super : dépôts oui, ventes non', sActs.includes('depot.creation') && !sActs.includes('vente') && !sActs.includes('stock.entree'), sActs.join(','));
r = await api('/api/audit', { token: caisseT });
check('caissier ne lit pas le journal', r.status === 403, r.status);

// --- Révocation des sessions
const list = (await api('/api/users', { token: mereT })).data.users;
const caisseID = list.find((u) => u.userID === 'caisse_mere').adminID;
await new Promise((res) => setTimeout(res, 1100)); // iat est en secondes
r = await api(`/api/users/${caisseID}`, { method: 'PATCH', token: mereT, body: { password: 'Nouveau-Mot-De-Passe-1' } });
check('mère réinitialise le mot de passe du caissier', r.status === 200, JSON.stringify(r.data));
r = await api('/api/auth/me', { token: caisseT });
check('ancienne session du caissier coupée', r.status === 401, r.status);
await new Promise((res) => setTimeout(res, 1100));
caisseT = await login('caisse_mere', 'Nouveau-Mot-De-Passe-1');
r = await api('/api/auth/me', { token: caisseT });
check('nouvelle session du caissier valide', r.status === 200, r.status);

// --- Verrouillage après échecs
for (let i = 0; i < 5; i++) await api('/api/auth/login', { method: 'POST', body: { userID: 'tante', password: 'faux-mot-de-passe' } });
r = await api('/api/auth/login', { method: 'POST', body: { userID: 'tante', password: PW } });
check('identifiant verrouillé après 5 échecs (même bon mot de passe)', r.status === 429 && r.headers.get('retry-after'), r.status);
r = await api('/api/auth/login', { method: 'POST', body: { userID: 'mere', password: PW } });
check('les autres comptes ne sont pas bloqués', r.status === 200, r.status);
r = await api('/api/auth/login', { method: 'POST', body: { userID: 'inconnu', password: 'x' } });
check('identifiant inconnu : même message', r.status === 401 && /incorrect/.test(r.data?.message || ''), JSON.stringify(r.data));

// --- Suspension
const deps = (await api('/api/locations', { token: superT })).data.locations;
const mereDep = deps.find((d) => d.locationName === 'Dépôt Mère').locationID;
r = await api(`/api/locations/${mereDep}`, { method: 'PATCH', token: superT, body: { isActive: false } });
r = await api('/api/auth/me', { token: caisseT });
check('dépôt suspendu → équipe déconnectée', r.status === 401, r.status);
r = await api('/api/stock/adjust', { method: 'POST', token: superT, body: { itemID: top, operationType: 'entry', quantity: 1, reason: 'x' } });
check('super admin ne modifie pas le stock', r.status === 403, r.status);

console.log(results.join('\n'));
console.log(`\n${pass} réussis, ${fail} échoués`);
process.exit(fail ? 1 : 0);
