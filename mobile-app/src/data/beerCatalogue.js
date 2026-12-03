/**
 * Initial Cameroon Beer Catalogue for KECLA SARL (Jouvence, Yaoundé).
 * Strictly limited to two suppliers/companies:
 *   1. Boissons du Cameroun (SABC) — includes Guinness per KECLA's commercial organization.
 *   2. Union Camerounaise de Brasseries (UCB / Kadji).
 *
 * All selling prices (FCFA) are PROVISIONAL baseline suggestions and remain editable.
 * Purchase prices and stock quantities are never invented.
 */

export const SUPPLIER_COMPANIES = {
  SABC: 'Boissons du Cameroun (SABC)',
  UCB: 'UCB / Kadji',
};

export const BEER_CATALOGUE = [
  // ==================== BOISSONS DU CAMEROUN (SABC) ====================
  {
    id: 'sabc-33-export',
    brand: '33 Export',
    company: SUPPLIER_COMPANIES.SABC,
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
];

/**
 * Format canonical product name without duplicating brand text.
 */
export function buildCatalogueItemName(variantName, size) {
  return `${variantName} ${size}`.trim();
}
