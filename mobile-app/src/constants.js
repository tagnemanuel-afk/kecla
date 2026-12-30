export const CATEGORIES = [
  {
    key: 'Bières',
    label: 'Bières',
    iconName: 'beer-outline',
    desc: 'Kadji, 33 Export, Beaufort, Castel, Mützig, Guinness...',
    defaultUnit: 'Casier 12',
    units: ['Casier 12', 'Casier 24', 'Pack 6', 'Palette'],
  },
  {
    key: 'Jus & Sodas',
    label: 'Jus & Sodas',
    iconName: 'cafe-outline',
    desc: 'Top, Djino, Planet, Coca-Cola, Jus naturels...',
    defaultUnit: 'Pack 6',
    units: ['Pack 6', 'Pack 12', 'Casier 12', 'Casier 24', 'Carton 12'],
  },
  {
    key: 'Alcool Mix',
    label: 'Alcool Mix & Spiritueux',
    iconName: 'wine-outline',
    desc: 'Booster, Vody, RT, Whisky, Vins, Liqueurs...',
    defaultUnit: 'Carton 12',
    units: ['Carton 12', 'Pack 6', 'Casier 24', 'Bouteille', 'Palette'],
  },
  {
    key: 'Eaux Minérales',
    label: 'Eaux Minérales',
    iconName: 'water-outline',
    desc: 'Aquabelle, Tangui, Supermont, Semme...',
    defaultUnit: 'Pack 6',
    units: ['Pack 6', 'Pack 12', 'Palette'],
  },
  {
    key: 'Énergisantes & Malts',
    label: 'Énergisantes & Malts',
    iconName: 'flash-outline',
    desc: 'Malta Guinness, XXL Energy, Red Bull...',
    defaultUnit: 'Casier 24',
    units: ['Casier 24', 'Pack 6', 'Pack 12', 'Carton 24'],
  },
  {
    key: 'Autres Boissons',
    label: 'Autres Boissons',
    iconName: 'cube-outline',
    desc: 'Autres produits & boissons diverses',
    defaultUnit: 'Carton 12',
    units: ['Carton 12', 'Pack 6', 'Casier 12', 'Bouteille', 'Palette'],
  },
];

const normalize = (s) =>
  s
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '');

// Règles par mot entier (ou début de mot) pour éviter les faux positifs
// (ex. « yaourt » ne doit pas tomber dans Alcool à cause de « rt »).
const CATEGORY_RULES = [
  { index: 0, words: ['biere', 'bieres', 'beer'], prefixes: [] },
  { index: 1, words: ['jus', 'soda', 'sodas', 'gazeuse', 'gazeuses'], prefixes: [] },
  {
    index: 2,
    words: ['alcool', 'alcools', 'rt', 'vin', 'vins', 'whisky', 'liqueur', 'liqueurs'],
    prefixes: ['spirit'],
  },
  { index: 3, words: ['eau', 'eaux'], prefixes: [] },
  { index: 4, words: [], prefixes: ['energ', 'malt'] },
];

export const getCategoryMeta = (catName) => {
  if (!catName) return CATEGORIES[CATEGORIES.length - 1];
  const norm = normalize(catName);
  const exact = CATEGORIES.find((c) => normalize(c.key) === norm || normalize(c.label) === norm);
  if (exact) return exact;
  const words = norm.split(/[^a-z0-9]+/).filter(Boolean);
  for (const rule of CATEGORY_RULES) {
    if (words.some((w) => rule.words.includes(w) || rule.prefixes.some((p) => w.startsWith(p)))) {
      return CATEGORIES[rule.index];
    }
  }
  return CATEGORIES[CATEGORIES.length - 1];
};

export const fmtFCFA = (n) => `${Math.round(Number(n || 0)).toLocaleString('fr-FR')} FCFA`;

// Libellé du moyen de paiement enregistré avec la vente.
const PAYMENT_LABELS = { ESPECES: 'Espèces', ORANGE_MONEY: 'Orange Money', MTN_MOMO: 'MTN MoMo' };
export const paymentLabel = (code) => PAYMENT_LABELS[code] || '';
