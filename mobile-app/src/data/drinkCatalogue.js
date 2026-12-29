/**
 * Catalogue des boissons vendues au Cameroun, rangées par catégorie et par fournisseur.
 * Les prix sont des PRIX DE DÉPART à vérifier : ils restent modifiables à l'ajout.
 * Un produit absent du catalogue s'ajoute avec « Saisie manuelle ».
 */

export const SUPPLIER_COMPANIES = {
  SABC: 'Boissons du Cameroun (SABC)',
  UCB: 'UCB / Kadji',
  OTHER: 'Autres marques',
};

const { SABC, UCB, OTHER } = SUPPLIER_COMPANIES;

const f = (size, packaging, provisionalPrice) => ({ size, packaging, provisionalPrice });
const v = (id, name, label, formats) => ({ id, name, label, formats });
const brand = (id, name, company, category, variants) => ({ id, brand: name, company, category, variants });

// Formats les plus courants (modifiables au moment de l'ajout).
const SODA = [f('35cl', ['Bouteille', 'Casier 24'], 400), f('60cl', ['Bouteille', 'Casier 12'], 500), f('1L', ['Bouteille', 'Pack 6'], 800)];
const SODA_CAN = [f('33cl', ['Canette', 'Pack 6', 'Carton 24'], 500), f('50cl', ['Bouteille', 'Pack 12'], 500), f('1,5L', ['Bouteille', 'Pack 6'], 1000)];
const MIXER = [f('33cl', ['Canette', 'Pack 6', 'Carton 24'], 600), f('50cl', ['Bouteille', 'Pack 12'], 600)];
const JUICE = [f('50cl', ['Bouteille', 'Pack 12'], 500), f('1L', ['Bouteille', 'Pack 6'], 1000)];
const WATER = [f('50cl', ['Bouteille', 'Pack 12'], 250), f('1,5L', ['Bouteille', 'Pack 6'], 400), f('5L', ['Bidon'], 1200)];
const MIX = [f('33cl', ['Bouteille', 'Canette', 'Carton 24'], 600)];

export const DRINK_CATALOGUE = [
  // ==================== BOISSONS DU CAMEROUN (SABC) ====================
  {
    id: 'sabc-33-export',
    brand: '33 Export',
    company: SUPPLIER_COMPANIES.SABC,
    category: 'Bières',
    variants: [
      {
        id: '33-export-blonde',
        name: '33 Export',
        label: 'Bière blonde',
        formats: [
          { size: '33cl', packaging: ['Bouteille', 'Canette', 'Casier 24'], provisionalPrice: 500 },
          { size: '50cl', packaging: ['Canette', 'Casier 24'], provisionalPrice: 700 },
          { size: '65cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 800 },
        ],
      },
    ],
  },
  {
    id: 'sabc-castel',
    brand: 'Castel Beer',
    company: SUPPLIER_COMPANIES.SABC,
    category: 'Bières',
    variants: [
      {
        id: 'castel-lager',
        name: 'Castel Beer',
        label: 'Bière blonde lager',
        formats: [
          { size: '33cl', packaging: ['Bouteille', 'Canette', 'Casier 24'], provisionalPrice: 500 },
          { size: '50cl', packaging: ['Canette', 'Casier 24'], provisionalPrice: 700 },
          { size: '65cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 800 },
        ],
      },
    ],
  },
  {
    id: 'sabc-mutzig',
    brand: 'Mützig',
    company: SUPPLIER_COMPANIES.SABC,
    category: 'Bières',
    variants: [
      {
        id: 'mutzig-blonde',
        name: 'Mützig',
        label: 'Bière blonde',
        formats: [
          { size: '33cl', packaging: ['Bouteille', 'Canette', 'Casier 24'], provisionalPrice: 500 },
          { size: '50cl', packaging: ['Canette', 'Casier 24'], provisionalPrice: 700 },
          { size: '65cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 800 },
        ],
      },
    ],
  },
  {
    id: 'sabc-beaufort',
    brand: 'Beaufort',
    company: SUPPLIER_COMPANIES.SABC,
    category: 'Bières',
    variants: [
      {
        id: 'beaufort-lager',
        name: 'Beaufort Lager',
        label: 'Lager',
        formats: [
          { size: '33cl', packaging: ['Bouteille', 'Canette', 'Casier 24'], provisionalPrice: 500 },
          { size: '50cl', packaging: ['Canette', 'Casier 24'], provisionalPrice: 700 },
          { size: '65cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 800 },
        ],
      },
      {
        id: 'beaufort-light',
        name: 'Beaufort Light',
        label: 'Light',
        formats: [
          { size: '33cl', packaging: ['Bouteille', 'Canette', 'Casier 24'], provisionalPrice: 500 },
          { size: '50cl', packaging: ['Canette', 'Casier 24'], provisionalPrice: 700 },
          { size: '65cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 800 },
        ],
      },
    ],
  },
  {
    id: 'sabc-doppel',
    brand: 'Doppel Munich',
    company: SUPPLIER_COMPANIES.SABC,
    category: 'Bières',
    variants: [
      {
        id: 'doppel-brune',
        name: 'Doppel Munich',
        label: 'Bière brune / forte',
        formats: [
          { size: '33cl', packaging: ['Bouteille', 'Canette', 'Casier 24'], provisionalPrice: 500 },
          { size: '50cl', packaging: ['Canette', 'Casier 24'], provisionalPrice: 700 },
          { size: '65cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 800 },
        ],
      },
    ],
  },
  {
    id: 'sabc-isenbeck',
    brand: 'Isenbeck',
    company: SUPPLIER_COMPANIES.SABC,
    category: 'Bières',
    variants: [
      {
        id: 'isenbeck-blonde',
        name: 'Isenbeck',
        label: 'Bière blonde',
        formats: [
          { size: '65cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 800 },
        ],
      },
    ],
  },
  {
    id: 'sabc-guinness',
    brand: 'Guinness',
    company: SUPPLIER_COMPANIES.SABC,
    category: 'Bières',
    variants: [
      {
        id: 'guinness-fes',
        name: 'Guinness Foreign Extra Stout',
        label: 'Foreign Extra Stout',
        formats: [
          { size: '33cl', packaging: ['Bouteille', 'Casier 24'], provisionalPrice: 650 },
          { size: '65cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 1000 },
        ],
      },
      {
        id: 'guinness-smooth',
        name: 'Guinness Smooth',
        label: 'Smooth',
        formats: [
          { size: '33cl', packaging: ['Bouteille', 'Casier 24'], provisionalPrice: 500 },
          { size: '50cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 700 },
          { size: '65cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 800 },
        ],
      },
    ],
  },
  {
    id: 'sabc-harp',
    brand: 'Harp',
    company: SUPPLIER_COMPANIES.SABC,
    category: 'Bières',
    variants: [
      {
        id: 'harp-lager',
        name: 'Harp',
        label: 'Lager',
        formats: [
          { size: '60cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 700 },
          { size: '65cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 800 },
        ],
      },
    ],
  },
  {
    id: 'sabc-orijin',
    brand: 'Orijin',
    company: SUPPLIER_COMPANIES.SABC,
    category: 'Bières',
    variants: [
      {
        id: 'orijin-bitters',
        name: 'Orijin',
        label: 'Bitters aux herbes',
        formats: [
          { size: '33cl', packaging: ['Bouteille'], provisionalPrice: 500 },
          { size: '60cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 750 },
          { size: '65cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 800 },
        ],
      },
    ],
  },

  // ==================== UCB / KADJI ====================
  {
    id: 'ucb-kadji',
    brand: 'Kadji',
    company: SUPPLIER_COMPANIES.UCB,
    category: 'Bières',
    variants: [
      {
        id: 'kadji-malt',
        name: 'Kadji',
        label: '100% Malt (ex-Kadji Beer)',
        formats: [
          { size: '33cl', packaging: ['Bouteille', 'Casier 24'], provisionalPrice: 500 },
          { size: '65cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 800 },
        ],
      },
    ],
  },
  {
    id: 'ucb-k44',
    brand: 'K44',
    company: SUPPLIER_COMPANIES.UCB,
    category: 'Bières',
    variants: [
      {
        id: 'k44-blonde',
        name: 'K44',
        label: 'Blonde Premium',
        formats: [
          { size: '33cl', packaging: ['Bouteille', 'Casier 24'], provisionalPrice: 500 },
          { size: '50cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 700 },
        ],
      },
    ],
  },
  {
    id: 'ucb-king-beer',
    brand: 'King Beer',
    company: SUPPLIER_COMPANIES.UCB,
    category: 'Bières',
    variants: [
      {
        id: 'king-beer-blonde',
        name: 'King Beer',
        label: 'Bière blonde',
        formats: [
          { size: '65cl', packaging: ['Bouteille', 'Casier 12'], provisionalPrice: 800 },
        ],
      },
    ],
  },

  // ==================== JUS & SODAS ====================
  brand('sabc-top', 'Top', SABC, 'Jus & Sodas', [
    v('top-ananas', 'Top Ananas', 'Ananas', SODA),
    v('top-orange', 'Top Orange', 'Orange', SODA),
    v('top-pamplemousse', 'Top Pamplemousse', 'Pamplemousse', SODA),
    v('top-grenadine', 'Top Grenadine', 'Grenadine', SODA),
  ]),
  brand('sabc-djino', 'Djino', SABC, 'Jus & Sodas', [v('djino-cocktail', 'Djino Cocktail', 'Cocktail de fruits', SODA)]),
  brand('sabc-coca', 'Coca-Cola', SABC, 'Jus & Sodas', [
    v('coca-cola', 'Coca-Cola', 'Original', SODA_CAN),
    v('coca-zero', 'Coca-Cola Zéro', 'Zéro sucre', SODA_CAN),
  ]),
  brand('sabc-fanta', 'Fanta', SABC, 'Jus & Sodas', [
    v('fanta-orange', 'Fanta Orange', 'Orange', SODA_CAN),
    v('fanta-citron', 'Fanta Citron', 'Citron', SODA_CAN),
  ]),
  brand('sabc-sprite', 'Sprite', SABC, 'Jus & Sodas', [v('sprite', 'Sprite', 'Citron-citron vert', SODA_CAN)]),
  brand('sabc-schweppes', 'Schweppes', SABC, 'Jus & Sodas', [
    v('schweppes-tonic', 'Schweppes Tonic', 'Tonic', MIXER),
    v('schweppes-agrumes', 'Schweppes Agrumes', 'Agrumes', MIXER),
  ]),
  brand('sabc-vimto', 'Vimto', SABC, 'Jus & Sodas', [v('vimto', 'Vimto', 'Fruits rouges', SODA)]),
  brand('ucb-planet', 'Planet', UCB, 'Jus & Sodas', [
    v('planet-ananas', 'Planet Ananas', 'Ananas', SODA),
    v('planet-orange', 'Planet Orange', 'Orange', SODA),
    v('planet-cocktail', 'Planet Cocktail', 'Cocktail de fruits', SODA),
    v('planet-pamplemousse', 'Planet Pamplemousse', 'Pamplemousse', SODA),
  ]),
  brand('autre-folere', 'Jus de foléré', OTHER, 'Jus & Sodas', [v('folere', 'Jus de foléré (bissap)', 'Bissap', JUICE)]),
  brand('autre-gingembre', 'Jus de gingembre', OTHER, 'Jus & Sodas', [v('gingembre', 'Jus de gingembre', 'Gingembre', JUICE)]),

  // ==================== EAUX MINÉRALES ====================
  brand('sabc-aquabelle', 'Aquabelle', SABC, 'Eaux Minérales', [v('aquabelle', 'Aquabelle', 'Eau minérale', WATER)]),
  brand('autre-tangui', 'Tangui', OTHER, 'Eaux Minérales', [v('tangui', 'Tangui', 'Eau minérale', WATER)]),
  brand('autre-supermont', 'Supermont', OTHER, 'Eaux Minérales', [v('supermont', 'Supermont', 'Eau de source', WATER)]),
  brand('autre-semme', 'Semme', OTHER, 'Eaux Minérales', [v('semme', 'Semme', 'Eau de source', WATER)]),

  // ==================== ÉNERGISANTES & MALTS ====================
  brand('sabc-malta', 'Malta Guinness', SABC, 'Énergisantes & Malts', [
    v('malta-guinness', 'Malta Guinness', 'Boisson maltée sans alcool', [
      f('33cl', ['Bouteille', 'Casier 24'], 500),
      f('33cl canette', ['Canette', 'Pack 6', 'Carton 24'], 600),
    ]),
  ]),
  brand('ucb-xxl', 'XXL Energy', UCB, 'Énergisantes & Malts', [
    v('xxl-energy', 'XXL Energy', 'Boisson énergisante', [f('33cl', ['Canette', 'Pack 6', 'Carton 24'], 600)]),
  ]),
  brand('autre-red-bull', 'Red Bull', OTHER, 'Énergisantes & Malts', [
    v('red-bull', 'Red Bull', 'Boisson énergisante', [f('25cl', ['Canette', 'Pack 6', 'Carton 24'], 1000)]),
  ]),

  // ==================== ALCOOL MIX & SPIRITUEUX ====================
  brand('sabc-booster', 'Booster', SABC, 'Alcool Mix', [
    v('booster-cola', 'Booster Cola', 'Cola', MIX),
    v('booster-gin', 'Booster Gin', 'Gin', MIX),
  ]),
  brand('ucb-vody', 'Vody', UCB, 'Alcool Mix', [v('vody', 'Vody', 'Vodka mix', MIX)]),
  brand('autre-smirnoff', 'Smirnoff Ice', OTHER, 'Alcool Mix', [v('smirnoff-ice', 'Smirnoff Ice', 'Vodka citron', MIX)]),
];

/** Marques du catalogue pour une catégorie (clé de CATEGORIES). */
export function catalogueForCategory(categoryKey) {
  return DRINK_CATALOGUE.filter((b) => b.category === categoryKey);
}

export function buildCatalogueItemName(variantName, size) {
  return `${variantName} ${size}`.trim();
}
