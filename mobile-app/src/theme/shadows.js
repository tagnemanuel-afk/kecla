import { Platform } from 'react-native';

/**
 * Ombres discrètes : les cartes se distinguent surtout par leur bordure.
 */
const make = (y, blur, opacity, elevation) =>
  Platform.select({
    ios: { shadowColor: '#0B1220', shadowOffset: { width: 0, height: y }, shadowOpacity: opacity, shadowRadius: blur / 2 },
    android: { elevation },
    default: { boxShadow: `0 ${y}px ${blur}px rgba(11, 18, 32, ${opacity})` },
  });

export const shadows = {
  none: {},
  sm: make(1, 2, 0.05, 1),
  md: make(4, 12, 0.07, 3),
  lg: make(12, 32, 0.12, 8),
};
