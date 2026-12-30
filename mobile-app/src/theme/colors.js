/**
 * Couleurs de l’application (mode clair et sombre).
 *
 * Bleu principal #2563EB. En mode clair, les couleurs d'état utilisées comme TEXTE
 * sont des teintes plus foncées que les teintes de base (#10B981, #F59E0B, #EF4444),
 * pour garder un contraste lisible (au moins 4,5:1). Les teintes de base restent
 * disponibles en « …Solid » pour les pastilles, points et fonds pleins.
 */
export const lightColors = {
  // Couleur principale
  primary: '#2563EB',
  primaryLight: '#3B82F6',
  primarySoft: '#EFF6FF',
  primaryAction: '#2563EB',
  primaryPressed: '#1D4ED8',
  brandNavy: '#0B1220',

  // Accent (stock disponible)
  accent: '#047857',
  accentSoft: '#ECFDF5',

  // Fonds, textes et bordures
  bg: '#F6F8FB',
  surface: '#FFFFFF',
  surfaceMuted: '#F1F5F9',
  surfaceRaised: '#FFFFFF',
  text: '#0F172A',
  textSecondary: '#475569',
  textMuted: '#64748B',
  border: '#E2E8F0',
  borderStrong: '#CBD5E1',
  focus: '#2563EB',

  // Barre latérale (ordinateur)
  sidebar: '#0B1220',
  sidebarText: '#E2E8F0',
  sidebarMuted: '#94A3B8',
  sidebarActive: '#162235',

  // États
  success: '#047857',
  successSolid: '#10B981',
  successSoft: '#ECFDF5',
  warning: '#B45309',
  warningSolid: '#F59E0B',
  warningSoft: '#FFFBEB',
  danger: '#DC2626',
  dangerSolid: '#EF4444',
  dangerSoft: '#FEF2F2',

  // Voiles et texte sur fond coloré
  scrim: 'rgba(11, 18, 32, 0.5)',
  onPrimary: '#FFFFFF',
  ripple: 'rgba(37, 99, 235, 0.12)',
  skeleton: '#E9EEF5',
};

export const darkColors = {
  // Couleur principale
  primary: '#60A5FA',
  primaryLight: '#93C5FD',
  primarySoft: 'rgba(37, 99, 235, 0.18)',
  primaryAction: '#2563EB',
  primaryPressed: '#1D4ED8',
  brandNavy: '#162235',

  // Accent (stock disponible)
  accent: '#34D399',
  accentSoft: 'rgba(16, 185, 129, 0.16)',

  // Fonds, textes et bordures
  bg: '#0B1220',
  surface: '#162235',
  surfaceMuted: '#101A2B',
  surfaceRaised: '#1C2A40',
  text: '#F1F5F9',
  textSecondary: '#CBD5E1',
  textMuted: '#94A3B8',
  border: '#23324A',
  borderStrong: '#31435F',
  focus: '#60A5FA',

  // Barre latérale (ordinateur)
  sidebar: '#0B1220',
  sidebarText: '#E2E8F0',
  sidebarMuted: '#94A3B8',
  sidebarActive: '#162235',

  // États
  success: '#34D399',
  successSolid: '#10B981',
  successSoft: 'rgba(16, 185, 129, 0.16)',
  warning: '#FBBF24',
  warningSolid: '#F59E0B',
  warningSoft: 'rgba(245, 158, 11, 0.16)',
  danger: '#F87171',
  dangerSolid: '#EF4444',
  dangerSoft: 'rgba(239, 68, 68, 0.16)',

  // Voiles et texte sur fond coloré
  scrim: 'rgba(0, 0, 0, 0.6)',
  onPrimary: '#FFFFFF',
  ripple: 'rgba(96, 165, 250, 0.2)',
  skeleton: '#1F2D44',
};

// Valeur par défaut pour les styles statiques
export const colors = lightColors;
