// Fonctions pures de validation : testables sans base de données.

class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
    this.expose = true;
  }
}

function isPositiveInt(n) {
  return Number.isInteger(n) && n > 0;
}

function parseId(value) {
  const n = Number(value);
  return isPositiveInt(n) ? n : null;
}

// Plafonds de bon sens : un prix ou une quantité au-delà est forcément une erreur de saisie.
const MAX_PRICE = 100000000; // 100 millions FCFA
const MAX_QUANTITY = 1000000;
// Moyens de paiement acceptés à la caisse.
const PAYMENT_METHODS = ['ESPECES', 'ORANGE_MONEY', 'MTN_MOMO'];

const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;
function isValidDate(str) {
  if (!DATE_RE.test(str)) return false;
  const d = new Date(`${str}T00:00:00Z`);
  return !Number.isNaN(d.getTime()) && d.toISOString().slice(0, 10) === str;
}

function cleanString(value, maxLen = 255) {
  if (typeof value !== 'string') return '';
  return value.trim().slice(0, maxLen);
}

/**
 * Valide le corps d'une vente. Les prix ne sont PAS acceptés depuis le client :
 * seule la liste { itemID, quantity } est retenue. Les doublons sont fusionnés.
 */
function parseSaleRequest(body = {}) {
  const customerName = cleanString(body.customerName, 200);
  if (!customerName) throw new HttpError(400, 'Le nom du client est obligatoire.');

  const customerPhone = cleanString(body.customerPhone, 20) || null;

  const { items } = body;
  if (!Array.isArray(items) || items.length === 0) {
    throw new HttpError(400, 'Ajoutez au moins une boisson à la facture.');
  }
  if (items.length > 200) throw new HttpError(400, 'Trop de lignes sur la facture.');

  const merged = new Map();
  for (const line of items) {
    const itemID = parseId(line && line.itemID);
    const quantity = Number(line && line.quantity);
    if (!itemID) throw new HttpError(400, 'Produit invalide dans la facture.');
    if (!isPositiveInt(quantity) || quantity > 100000) {
      throw new HttpError(400, 'Chaque quantité doit être un entier positif.');
    }
    merged.set(itemID, (merged.get(itemID) || 0) + quantity);
  }

  const discount = Number(body.discountAmount || 0);
  if (!Number.isFinite(discount) || discount < 0) {
    throw new HttpError(400, 'La remise doit être un montant positif.');
  }

  const paymentMethod = body.paymentMethod == null || body.paymentMethod === '' ? 'ESPECES' : String(body.paymentMethod);
  if (!PAYMENT_METHODS.includes(paymentMethod)) throw new HttpError(400, 'Moyen de paiement invalide.');

  return {
    customerName,
    customerPhone,
    lines: Array.from(merged, ([itemID, quantity]) => ({ itemID, quantity })),
    discount,
    paymentMethod,
    notes: cleanString(body.notes, 1000),
  };
}

/** Valide une demande d'ajustement de stock. Renvoie { itemID, change, movementType, reason }. */
function parseAdjustRequest(body = {}) {
  const itemID = parseId(body.itemID);
  if (!itemID) throw new HttpError(400, 'Produit requis.');

  let reason = cleanString(body.reason, 500);
  let change;

  if (body.operationType !== undefined) {
    const qty = Number(body.quantity);
    if (!isPositiveInt(qty) || qty > MAX_QUANTITY) throw new HttpError(400, 'La quantité doit être un entier positif.');
    if (!reason) throw new HttpError(400, 'Un motif d’ajustement est obligatoire.');
    if (body.operationType === 'entry') change = qty;
    else if (body.operationType === 'exit') change = -qty;
    else throw new HttpError(400, 'Type d’opération invalide (entry ou exit).');
  } else {
    change = Number(body.delta || 0);
    if (!Number.isInteger(change) || change === 0 || Math.abs(change) > MAX_QUANTITY) {
      throw new HttpError(400, 'Variation de stock invalide.');
    }
    if (!reason) reason = 'Ajustement manuel';
  }

  return { itemID, change, movementType: change > 0 ? 'Entrée' : 'Sortie', reason };
}

/** Valide la création / modification d'un produit. */
function parseItemRequest(body = {}) {
  const itemName = cleanString(body.itemName, 200);
  const unit = cleanString(body.unit, 50);
  const unitPrice = Number(body.unitPrice);
  if (!itemName || !unit || body.unitPrice == null || body.unitPrice === '') {
    throw new HttpError(400, 'Nom, prix et conditionnement requis.');
  }
  if (!Number.isFinite(unitPrice) || unitPrice < 0 || unitPrice > MAX_PRICE) {
    throw new HttpError(400, 'Le prix doit être un nombre positif.');
  }
  const reorderLevel = body.reorderLevel == null ? 5 : Number(body.reorderLevel);
  if (!Number.isInteger(reorderLevel) || reorderLevel < 0 || reorderLevel > MAX_QUANTITY) {
    throw new HttpError(400, 'Le seuil d’alerte doit être un entier positif.');
  }
  const initialStock = body.initialStock == null ? 0 : Number(body.initialStock);
  if (!Number.isInteger(initialStock) || initialStock < 0 || initialStock > MAX_QUANTITY) {
    throw new HttpError(400, 'Le stock initial doit être un entier positif.');
  }
  return {
    itemName,
    unit,
    unitPrice,
    reorderLevel,
    initialStock,
    categoryName: cleanString(body.categoryName, 100),
    description: cleanString(body.description, 1000),
    catalogKey: parseCatalogKey(body.catalogKey),
    // Prix proposé à l'écran quand le catalogue n'a pas encore de prix fixé (sert à savoir
    // si le dépôt a choisi son propre prix).
    suggestedPrice:
      Number.isFinite(Number(body.suggestedPrice)) && Number(body.suggestedPrice) > 0
        ? Number(body.suggestedPrice)
        : null,
  };
}

/** Clé d'un article du catalogue (ex. « castel-lager:65cl:casier-12 ») ; null si absente. */
function parseCatalogKey(value) {
  if (value == null || value === '') return null;
  const key = String(value).trim().toLowerCase();
  if (key.length > 120 || !/^[a-z0-9][a-z0-9:,.\-]*$/.test(key)) {
    throw new HttpError(400, 'Article du catalogue invalide.');
  }
  return key;
}

/** Liste de prix du catalogue envoyée par le super admin : [{ key, price }]. */
function parseCataloguePrices(body = {}) {
  const list = Array.isArray(body.prices) ? body.prices : null;
  if (!list || list.length === 0 || list.length > 500) {
    throw new HttpError(400, 'Liste de prix invalide.');
  }
  return list.map((p) => {
    const key = parseCatalogKey(p?.key);
    const price = Number(p?.price);
    if (!key) throw new HttpError(400, 'Article du catalogue manquant.');
    if (!Number.isFinite(price) || price <= 0 || price > MAX_PRICE) {
      throw new HttpError(400, 'Chaque prix doit être un nombre positif.');
    }
    return { key, price: Math.round(price) };
  });
}

/**
 * Type d'un mouvement : colonne movementType si présente, sinon déduit de
 * l'ancien format texte du motif (lignes créées avant la migration).
 */
function classifyMovement(movementType, reason) {
  if (['Entrée', 'Sortie', 'Vente', 'Transfert'].includes(movementType)) {
    return movementType;
  }
  const r = reason || '';
  if (r.startsWith('[Entrée]')) return 'Entrée';
  if (r.startsWith('Vente')) return 'Vente';
  return 'Sortie';
}

/**
 * Répartit une sortie de `qty` sur plusieurs lignes de stock (ordre FIFO).
 * Renvoie [{ stockID, take, newQuantity }] ou lève une erreur si insuffisant.
 */
function allocateExit(stockRows, qty) {
  const available = stockRows.reduce((s, r) => s + Number(r.quantity || 0), 0);
  if (available < qty) {
    throw new HttpError(400, `Stock insuffisant : disponible ${available}, demandé ${qty}.`);
  }
  let remaining = qty;
  const plan = [];
  for (const row of stockRows) {
    if (remaining === 0) break;
    const q = Number(row.quantity || 0);
    if (q <= 0) continue;
    const take = Math.min(q, remaining);
    plan.push({ stockID: row.stockID, batchID: row.batchID, locationID: row.locationID, take, newQuantity: q - take });
    remaining -= take;
  }
  return plan;
}

module.exports = {
  HttpError,
  PAYMENT_METHODS,
  isValidDate,
  parseId,
  parseSaleRequest,
  parseAdjustRequest,
  parseItemRequest,
  parseCatalogKey,
  parseCataloguePrices,
  classifyMovement,
  allocateExit,
};
