import { Platform } from 'react-native';

/**
 * Police Inter, chargée au démarrage (voir fonts.js).
 * Chaque graisse est une police à part : sur Android, une police personnalisée ne sait pas
 * passer en gras toute seule. `font('600')` donne donc la bonne famille.
 */
export const FONT_FAMILIES = {
  400: 'Inter_400Regular',
  500: 'Inter_500Medium',
  600: 'Inter_600SemiBold',
  700: 'Inter_700Bold',
};

export function font(weight = '400') {
  const w = String(weight === 'bold' ? 700 : weight === 'normal' ? 400 : weight);
  const fontFamily = FONT_FAMILIES[w] || FONT_FAMILIES[w >= 700 ? 700 : 400];
  // Sur le web, garder fontWeight aide le navigateur si la police n'est pas encore chargée.
  return Platform.OS === 'web' ? { fontFamily, fontWeight: w } : { fontFamily };
}

const tabular = { fontVariant: ['tabular-nums'] };

/**
 * Échelle de texte : sobre, lisible, sans tailles démesurées.
 */
export const typography = {
  tabular,
  heroTotal: { fontSize: 30, lineHeight: 36, letterSpacing: -0.6, ...font('700'), ...tabular },
  display: { fontSize: 24, lineHeight: 30, letterSpacing: -0.4, ...font('700') },
  title1: { fontSize: 20, lineHeight: 26, letterSpacing: -0.3, ...font('600') },
  title2: { fontSize: 17, lineHeight: 24, letterSpacing: -0.2, ...font('600') },
  headline: { fontSize: 15, lineHeight: 21, ...font('600') },
  body: { fontSize: 14, lineHeight: 21, ...font('400') },
  bodySmall: { fontSize: 13, lineHeight: 19, ...font('400') },
  callout: { fontSize: 13.5, lineHeight: 19, ...font('600') },
  caption: { fontSize: 12.5, lineHeight: 17, ...font('500') },
  overline: { fontSize: 11, lineHeight: 14, letterSpacing: 0.6, textTransform: 'uppercase', ...font('600') },
};
