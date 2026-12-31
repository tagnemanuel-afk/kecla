const test = require('node:test');
const assert = require('node:assert/strict');
const {
  HttpError,
  isValidDate,
  parseSaleRequest,
  parseAdjustRequest,
  parseItemRequest,
  parseCatalogKey,
  parseCataloguePrices,
  classifyMovement,
  allocateExit,
} = require('../lib/validation');

test('parseSaleRequest : ignore les prix envoyés par le client et fusionne les doublons', () => {
  const sale = parseSaleRequest({
    customerName: '  Jean  ',
    items: [
      { itemID: 3, quantity: 2, unitPrice: 1 },
      { itemID: 3, quantity: 1 },
      { itemID: 5, quantity: 4 },
    ],
  });
  assert.equal(sale.customerName, 'Jean');
  assert.equal(sale.customerPhone, null);
  assert.deepEqual(sale.lines, [
    { itemID: 3, quantity: 3 },
    { itemID: 5, quantity: 4 },
  ]);
  assert.ok(!('unitPrice' in sale.lines[0]));
});

test('parseSaleRequest : refuse quantités négatives, nulles ou décimales', () => {
  for (const quantity of [-1, 0, 1.5, 'abc', null]) {
    assert.throws(
      () => parseSaleRequest({ customerName: 'A', items: [{ itemID: 1, quantity }] }),
      HttpError,
      `quantité ${quantity}`
    );
  }
});

test('parseSaleRequest : refuse client vide, panier vide, produit invalide, remise négative', () => {
  assert.throws(() => parseSaleRequest({ customerName: ' ', items: [{ itemID: 1, quantity: 1 }] }), HttpError);
  assert.throws(() => parseSaleRequest({ customerName: 'A', items: [] }), HttpError);
  assert.throws(() => parseSaleRequest({ customerName: 'A', items: [{ itemID: 'x', quantity: 1 }] }), HttpError);
  assert.throws(
    () => parseSaleRequest({ customerName: 'A', items: [{ itemID: 1, quantity: 1 }], discountAmount: -5 }),
    HttpError
  );
});

test('parseAdjustRequest : entrée, sortie, motif obligatoire', () => {
  assert.deepEqual(parseAdjustRequest({ itemID: 1, operationType: 'entry', quantity: 5, reason: 'Livraison' }), {
    itemID: 1,
    change: 5,
    movementType: 'Entrée',
    reason: 'Livraison',
  });
  assert.equal(parseAdjustRequest({ itemID: 1, operationType: 'exit', quantity: 2, reason: 'Casse' }).change, -2);
  assert.throws(() => parseAdjustRequest({ itemID: 1, operationType: 'exit', quantity: 2, reason: '' }), HttpError);
  assert.throws(() => parseAdjustRequest({ itemID: 1, operationType: 'other', quantity: 2, reason: 'x' }), HttpError);
  assert.throws(() => parseAdjustRequest({ itemID: 1, delta: 1.5 }), HttpError);
});

test('parseItemRequest : valide prix et seuil', () => {
  const item = parseItemRequest({ itemName: 'Castel', unit: 'Casier 12', unitPrice: '9000' });
  assert.equal(item.unitPrice, 9000);
  assert.equal(item.reorderLevel, 5);
  assert.throws(() => parseItemRequest({ itemName: 'Castel', unit: 'Casier 12', unitPrice: -1 }), HttpError);
  assert.throws(() => parseItemRequest({ itemName: '', unit: 'Casier 12', unitPrice: 1 }), HttpError);
});

test('allocateExit : répartit sur plusieurs lots en FIFO', () => {
  const rows = [
    { stockID: 1, batchID: 10, locationID: 1, quantity: 3 },
    { stockID: 2, batchID: 11, locationID: 1, quantity: 0 },
    { stockID: 3, batchID: 12, locationID: 1, quantity: 5 },
  ];
  assert.deepEqual(allocateExit(rows, 6), [
    { stockID: 1, batchID: 10, locationID: 1, take: 3, newQuantity: 0 },
    { stockID: 3, batchID: 12, locationID: 1, take: 3, newQuantity: 2 },
  ]);
});

test('allocateExit : refuse une sortie supérieure au stock total', () => {
  assert.throws(() => allocateExit([{ stockID: 1, quantity: 3 }], 4), /disponible 3, demandé 4/);
  assert.throws(() => allocateExit([], 1), HttpError);
});

test('classifyMovement : colonne explicite prioritaire, sinon ancien format', () => {
  assert.equal(classifyMovement('Vente', '[Entrée] x'), 'Vente');
  assert.equal(classifyMovement(null, '[Entrée] Livraison'), 'Entrée');
  assert.equal(classifyMovement(null, 'Vente #FAC-3'), 'Vente');
  assert.equal(classifyMovement(null, '[Sortie] Casse'), 'Sortie');
});

test('isValidDate : refuse les dates impossibles', () => {
  assert.ok(isValidDate('2026-02-28'));
  assert.ok(!isValidDate('2026-02-30'));
  assert.ok(!isValidDate('28/02/2026'));
});

test('classifyMovement : reconnaît les transferts entre dépôts', () => {
  assert.equal(classifyMovement('Transfert', 'Transfert A → B'), 'Transfert');
});

test('parseSaleRequest : moyen de paiement (espèces par défaut, liste fermée)', () => {
  const base = { customerName: 'Bar', items: [{ itemID: 1, quantity: 1 }] };
  assert.equal(parseSaleRequest(base).paymentMethod, 'ESPECES');
  assert.equal(parseSaleRequest({ ...base, paymentMethod: 'ORANGE_MONEY' }).paymentMethod, 'ORANGE_MONEY');
  assert.equal(parseSaleRequest({ ...base, paymentMethod: 'MTN_MOMO' }).paymentMethod, 'MTN_MOMO');
  assert.throws(() => parseSaleRequest({ ...base, paymentMethod: 'BITCOIN' }), HttpError);
});

test('parseCatalogKey : clé du catalogue', () => {
  assert.equal(parseCatalogKey('Castel-Lager:65cl:Casier-12'), 'castel-lager:65cl:casier-12');
  assert.equal(parseCatalogKey(''), null);
  assert.throws(() => parseCatalogKey("x'; DROP TABLE Item;--"), /invalide/);
});

test('parseCataloguePrices : prix positifs seulement', () => {
  assert.deepEqual(parseCataloguePrices({ prices: [{ key: 'castel-lager:65cl:casier-12', price: '9000' }] }), [
    { key: 'castel-lager:65cl:casier-12', price: 9000 },
  ]);
  assert.throws(() => parseCataloguePrices({ prices: [] }), /invalide/);
  assert.throws(() => parseCataloguePrices({ prices: [{ key: 'a:1:b', price: 0 }] }), /positif/);
  assert.throws(() => parseCataloguePrices({ prices: [{ key: 'a:1:b', price: -5 }] }), /positif/);
});
