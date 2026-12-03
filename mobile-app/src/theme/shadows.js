import { Platform } from 'react-native';

/**
 * Platform-aware shadow/elevation tokens.
 * Uses subtle iOS shadows and Android elevation.
 */
export const shadows = {
  none: {},
  sm: Platform.select({
    ios: {
      shadowColor: '#111827',
      shadowOffset: { width: 0, height: 1 },
      shadowOpacity: 0.06,
      shadowRadius: 3,
    },
    android: {
      elevation: 2,
    },
    default: {
      boxShadow: '0 1px 3px rgba(17, 24, 39, 0.06)',
    },
  }),
  md: Platform.select({
    ios: {
      shadowColor: '#111827',
      shadowOffset: { width: 0, height: 4 },
      shadowOpacity: 0.09,
      shadowRadius: 10,
    },
    android: {
      elevation: 5,
    },
    default: {
      boxShadow: '0 4px 12px rgba(17, 24, 39, 0.09)',
    },
  }),
};
