/**
 * Catalogue des boissons vendues au Cameroun, rangées par catégorie et par fournisseur.
 * Les prix sont des PRIX DE DÉPART à vérifier : le super admin fixe les vrais prix (« Prix du
 * catalogue ») et chaque dépôt peut ensuite changer le prix pour lui.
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
// Bière : un seul conditionnement, le casier de 12 grandes bouteilles.
const CASIER_65 = (price) => f('65cl', ['Casier 12'], price);
const CASIER_60 = (price) => f('60cl', ['Casier 12'], price);
const CASIER_50 = (price) => f('50cl', ['Casier 12'], price);

export const DRINK_CATALOGUE = [
  // ==================== BIÈRES ====================
  // Bière : uniquement des casiers de grandes bouteilles (65 cl ou 60 cl, et 50 cl quand la
  // marque n'existe qu'en 50 cl). Ni canettes ni 33 cl. Prix = prix d'un casier en FCFA.
  // Repère : casier 12 x 65 cl Castel / Mützig / 33 Export à 9 000 FCFA (Carrefour Cameroun, 2025).
  // Les autres prix sont des estimations : le super admin les fixe dans « Prix du catalogue ».
  brand('sabc-castel', 'Castel Beer', SABC, 'Bières', [
    v('castel-lager', 'Castel Beer', 'Bière blonde', [CASIER_65(9000)]),
    v('castel-lite', 'Castel Lite', 'Bière légère', [CASIER_50(6000)]),
  ]),
  brand('sabc-33-export', '33 Export', SABC, 'Bières', [v('33-export-blonde', '33 Export', 'Bière blonde', [CASIER_65(9000)])]),
  brand('sabc-mutzig', 'Mützig', SABC, 'Bières', [v('mutzig-blonde', 'Mützig', 'Bière blonde', [CASIER_65(9000)])]),
  brand('sabc-beaufort', 'Beaufort', SABC, 'Bières', [
    v('beaufort-lager', 'Beaufort Lager', 'Lager', [CASIER_65(9000)]),
    v('beaufort-light', 'Beaufort Light', 'Light', [CASIER_65(9000)]),
  ]),
  brand('sabc-doppel', 'Doppel Munich', SABC, 'Bières', [v('doppel-brune', 'Doppel Munich', 'Bière brune', [CASIER_65(9000)])]),
  brand('sabc-isenbeck', 'Isenbeck', SABC, 'Bières', [v('isenbeck-blonde', 'Isenbeck', 'Bière blonde', [CASIER_65(9000)])]),
  brand('sabc-guinness', 'Guinness', SABC, 'Bières', [
    v('guinness-fes', 'Guinness Foreign Extra Stout', 'Stout', [CASIER_65(12000)]),
    v('guinness-smooth', 'Guinness Smooth', 'Smooth', [CASIER_65(9000)]),
  ]),
  brand('sabc-harp', 'Harp', SABC, 'Bières', [v('harp-lager', 'Harp', 'Lager', [CASIER_60(8400), CASIER_65(9000)])]),
  brand('sabc-orijin', 'Orijin', SABC, 'Bières', [v('orijin-bitters', 'Orijin', 'Bitters aux herbes', [CASIER_60(9000), CASIER_65(9600)])]),
  brand('ucb-kadji', 'Kadji', UCB, 'Bières', [v('kadji-malt', 'Kadji', '100% malt', [CASIER_65(9000)])]),
  brand('ucb-k44', 'K44', UCB, 'Bières', [v('k44-blonde', 'K44', 'Blonde premium', [CASIER_50(6000)])]),
  brand('ucb-king-beer', 'King Beer', UCB, 'Bières', [v('king-beer-blonde', 'King Beer', 'Bière blonde', [CASIER_65(9000)])]),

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

/**
 * Clé stable d'un article du catalogue (marque, format, conditionnement). Sert à retrouver
 * le prix fixé par le super admin et les produits des dépôts qui en viennent.
 */
export function catalogueKey(variantId, size, packaging) {
  return `${variantId}:${size}:${packaging}`.toLowerCase().replace(/\s+/g, '-');
}

/** Tous les articles du catalogue, à plat (pour l'écran « Prix du catalogue »). */
export function catalogueEntries() {
  const out = [];
  for (const b of DRINK_CATALOGUE) {
    for (const vr of b.variants) {
      for (const fm of vr.formats) {
        for (const pkg of fm.packaging) {
          out.push({
            key: catalogueKey(vr.id, fm.size, pkg),
            category: b.category,
            brand: b.brand,
            itemName: buildCatalogueItemName(vr.name, fm.size),
            unit: pkg,
            // Le prix de départ du fichier ne vaut que pour le premier conditionnement
            // (souvent la bouteille) ; les autres attendent un prix du super admin.
            provisionalPrice: pkg === fm.packaging[0] ? fm.provisionalPrice : null,
          });
        }
      }
    }
  }
  return out;
}

export function buildCatalogueItemName(variantName, size) {
  return `${variantName} ${size}`.trim();
}
