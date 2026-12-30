/**
 * Couleurs de l’application (mode clair et sombre).
 */
export const lightColors = {
  // Couleur principale
  // Bleu marine du logo, décliné pour le texte / les icônes.
  primary: '#1E3A5F',
  primaryLight: '#2C5282',
  primarySoft: '#EEF3F8',
  brandNavy: '#0F2942',
  primaryAction: '#0F2942',

  // Vert (stock disponible)
  accent: '#059669',
  accentSoft: '#ECFDF5',

  // Fonds, textes et bordures
  bg: '#F3F5F8',
  surface: '#FFFFFF',
  surfaceMuted: '#F1F4F8',
  text: '#0F172A',
  textSecondary: '#475569',
  textMuted: '#64748B',
  border: '#E4E8EE',
  borderStrong: '#D3DAE3',

  // Barre latérale
  sidebar: '#0F2942',
  sidebarText: '#E2E8F0',
  sidebarMuted: '#94A3B8',

  // États (succès, alerte, erreur)
  success: '#059669',
  successSoft: '#ECFDF5',
  warning: '#D97706',
  warningSoft: '#FFFBEB',
  danger: '#DC2626',
  dangerSoft: '#FEF2F2',

  // Voiles et texte sur fond foncé
  scrim: 'rgba(15, 23, 42, 0.45)',
  onPrimary: '#FFFFFF',
  ripple: 'rgba(30, 58, 95, 0.12)',
};

export const darkColors = {
  // Couleur principale
  // Même bleu marine que le mode clair, éclairci pour rester lisible sur fond sombre.
  primary: '#8DB8E8',
  primaryLight: '#B5D2F2',
  primarySoft: 'rgba(141, 184, 232, 0.16)',
  brandNavy: '#8DB8E8',
  primaryAction: '#24578C',

  // Vert (stock disponible)
  accent: '#34D399',
  accentSoft: 'rgba(52, 211, 153, 0.16)',

  // Fonds, textes et bordures
  bg: '#0B1220',
  surface: '#1E293B',
  surfaceMuted: '#111827',
  text: '#F8FAFC',
  textSecondary: '#CBD5E1',
  textMuted: '#94A3B8',
  border: '#334155',
  borderStrong: '#475569',

  // Barre latérale
  sidebar: '#111827',
  sidebarText: '#F8FAFC',
  sidebarMuted: '#94A3B8',

  // États (succès, alerte, erreur)
  success: '#34D399',
  successSoft: 'rgba(52, 211, 153, 0.16)',
  warning: '#FBBF24',
  warningSoft: 'rgba(251, 191, 36, 0.16)',
  danger: '#F87171',
  dangerSoft: 'rgba(248, 113, 113, 0.16)',

  // Voiles et texte sur fond foncé
  scrim: 'rgba(0, 0, 0, 0.65)',
  onPrimary: '#FFFFFF',
  ripple: 'rgba(141, 184, 232, 0.2)',
};

// Valeur par défaut pour les styles statiques
export const colors = lightColors;
