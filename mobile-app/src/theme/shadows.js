import { Platform } from 'react-native';

/**
 * Minimal Swiss/Industrial elevation tokens.
 * Prefers crisp 1px borders over heavy drop shadows.
 */
export const shadows = {
  none: {},
  sm: Platform.select({
    ios: {
      shadowColor: '#0F172A',
      shadowOffset: { width: 0, height: 1 },
      shadowOpacity: 0.04,
      shadowRadius: 2,
    },
    android: {
      elevation: 1,
    },
    default: {
      boxShadow: '0 1px 2px rgba(15, 23, 42, 0.04)',
    },
  }),
  md: Platform.select({
    ios: {
      shadowColor: '#0F172A',
      shadowOffset: { width: 0, height: 2 },
      shadowOpacity: 0.08,
      shadowRadius: 6,
    },
    android: {
      elevation: 3,
    },
    default: {
      boxShadow: '0 2px 8px rgba(15, 23, 42, 0.08)',
    },
  }),
};
