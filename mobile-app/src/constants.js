export const COLORS = {
  primary: '#1E4D4B',
  primaryLight: '#2E6F6C',
  primarySoft: '#EBF4F3',
  accent: '#D48C46',
  bg: '#F4F6F5',
  card: '#FFFFFF',
  sidebar: '#142F2E',
  sidebarText: '#E2ECEB',
  sidebarMuted: '#9CB8B6',
  text: '#111827',
  muted: '#6B7280',
  border: '#E5E7EB',
  success: '#059669',
  successSoft: '#ECFDF5',
  warning: '#D97706',
  warningSoft: '#FFFBEB',
  danger: '#DC2626',
  dangerSoft: '#FEF2F2',
};

export const CATEGORIES = [
  {
    key: 'Bières',
    label: 'Bières',
    icon: '🍺',
    iconName: 'beer-outline',
    desc: 'Kadji, 33 Export, Beaufort, Castel, Mützig, Guinness...',
    defaultUnit: 'Casier 12',
    units: ['Casier 12', 'Casier 24', 'Pack 6', 'Palette'],
  },
  {
    key: 'Jus & Sodas',
    label: 'Jus & Sodas',
    icon: '🥤',
    iconName: 'cafe-outline',
    desc: 'Top, Djino, Planet, Coca-Cola, Jus naturels...',
    defaultUnit: 'Pack 6',
    units: ['Pack 6', 'Pack 12', 'Casier 12', 'Casier 24', 'Carton 12'],
  },
  {
    key: 'Alcool Mix',
    label: 'Alcool Mix & Spiritueux',
    icon: '🥃',
    iconName: 'wine-outline',
    desc: 'Booster, Vody, RT, Whisky, Vins, Liqueurs...',
    defaultUnit: 'Carton 12',
    units: ['Carton 12', 'Pack 6', 'Casier 24', 'Bouteille', 'Palette'],
  },
  {
    key: 'Eaux Minérales',
    label: 'Eaux Minérales',
    icon: '💧',
    iconName: 'water-outline',
    desc: 'Tangui, Supermont, Madiba, Semme...',
    defaultUnit: 'Pack 6',
    units: ['Pack 6', 'Pack 12', 'Palette'],
  },
  {
    key: 'Énergisantes & Malts',
    label: 'Énergisantes & Malts',
    icon: '⚡',
    iconName: 'flash-outline',
    desc: 'Malta Guinness, 3X Energy, XXL...',
    defaultUnit: 'Casier 24',
    units: ['Casier 24', 'Pack 6', 'Pack 12', 'Carton 24'],
  },
  {
    key: 'Autres Boissons',
    label: 'Autres Boissons',
    icon: '🍾',
    iconName: 'cube-outline',
    desc: 'Autres produits & boissons diverses',
    defaultUnit: 'Carton 12',
    units: ['Carton 12', 'Pack 6', 'Casier 12', 'Bouteille', 'Palette'],
  },
];

export const getCategoryMeta = (catName) => {
  if (!catName) return CATEGORIES[CATEGORIES.length - 1];
  const lower = catName.toLowerCase();
  const exact = CATEGORIES.find((c) => c.key.toLowerCase() === lower || c.label.toLowerCase() === lower);
  if (exact) return exact;
  if (lower.includes('bière') || lower.includes('biere')) return CATEGORIES[0];
  if (lower.includes('jus') || lower.includes('soda') || lower.includes('gazeuse')) return CATEGORIES[1];
  if (lower.includes('alcool') || lower.includes('spirit') || lower.includes('rt') || lower.includes('vin')) return CATEGORIES[2];
  if (lower.includes('eau')) return CATEGORIES[3];
  if (lower.includes('énerg') || lower.includes('energ') || lower.includes('malt')) return CATEGORIES[4];
  return CATEGORIES[CATEGORIES.length - 1];
};

export const fmtFCFA = (n) => `${Math.round(Number(n || 0)).toLocaleString('fr-FR')} FCFA`;
