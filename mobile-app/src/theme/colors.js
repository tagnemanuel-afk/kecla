/**
 * KECLA SARL Industrial POS/ERP Color System
 * Supports Light Mode and Dark Mode palettes.
 */
export const lightColors = {
  // Primary & Brand
  primary: '#334155',
  primaryLight: '#475569',
  primarySoft: '#F1F5F9',
  brandNavy: '#0F2942',
  primaryAction: '#0F2942',

  // Operational Accent (Stock Green)
  accent: '#059669',
  accentSoft: '#ECFDF5',

  // Neutrals & Surfaces
  bg: '#F8FAFC',
  surface: '#FFFFFF',
  surfaceMuted: '#F2F3F4',
  text: '#0F172A',
  textSecondary: '#475569',
  textMuted: '#64748B',
  border: '#E6E8EA',
  borderStrong: '#CBD5E1',

  // Sidebar / Dark Chrome
  sidebar: '#0F2942',
  sidebarText: '#E2E8F0',
  sidebarMuted: '#94A3B8',

  // Semantic Status
  success: '#059669',
  successSoft: '#ECFDF5',
  warning: '#D97706',
  warningSoft: '#FFFBEB',
  danger: '#DC2626',
  dangerSoft: '#FEF2F2',

  // Overlays & Inverse
  scrim: 'rgba(15, 23, 42, 0.45)',
  onPrimary: '#FFFFFF',
  ripple: 'rgba(51, 65, 85, 0.12)',
};

export const darkColors = {
  // Primary & Brand
  primary: '#60A5FA',
  primaryLight: '#93C5FD',
  primarySoft: 'rgba(96, 165, 250, 0.16)',
  brandNavy: '#60A5FA',
  primaryAction: '#2563EB',

  // Operational Accent (Success Green)
  accent: '#34D399',
  accentSoft: 'rgba(52, 211, 153, 0.16)',

  // Neutrals & Surfaces
  bg: '#0B1220',
  surface: '#1E293B',
  surfaceMuted: '#111827',
  text: '#F8FAFC',
  textSecondary: '#CBD5E1',
  textMuted: '#94A3B8',
  border: '#334155',
  borderStrong: '#334155',

  // Sidebar / Dark Chrome
  sidebar: '#111827',
  sidebarText: '#F8FAFC',
  sidebarMuted: '#94A3B8',

  // Semantic Status
  success: '#34D399',
  successSoft: 'rgba(52, 211, 153, 0.16)',
  warning: '#FBBF24',
  warningSoft: 'rgba(251, 191, 36, 0.16)',
  danger: '#F87171',
  dangerSoft: 'rgba(248, 113, 113, 0.16)',

  // Overlays & Inverse
  scrim: 'rgba(0, 0, 0, 0.65)',
  onPrimary: '#FFFFFF',
  ripple: 'rgba(96, 165, 250, 0.2)',
};

// Default fallback for static StyleSheet references
export const colors = lightColors;
