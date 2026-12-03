/**
 * Semantic typography scale for dense POS/ERP legibility.
 * Includes `tabular` helper for aligned FCFA prices, quantities, and totals.
 */
export const typography = {
  tabular: {
    fontVariant: ['tabular-nums'],
  },
  heroTotal: {
    fontSize: 28,
    lineHeight: 34,
    fontWeight: '700',
    fontVariant: ['tabular-nums'],
  },
  display: {
    fontSize: 22,
    lineHeight: 28,
    fontWeight: '700',
  },
  title1: {
    fontSize: 19,
    lineHeight: 25,
    fontWeight: '700',
  },
  title2: {
    fontSize: 16,
    lineHeight: 22,
    fontWeight: '700',
  },
  headline: {
    fontSize: 15,
    lineHeight: 20,
    fontWeight: '600',
  },
  body: {
    fontSize: 14,
    lineHeight: 20,
    fontWeight: '400',
  },
  callout: {
    fontSize: 13,
    lineHeight: 18,
    fontWeight: '600',
  },
  caption: {
    fontSize: 12,
    lineHeight: 16,
    fontWeight: '500',
  },
  overline: {
    fontSize: 11,
    lineHeight: 14,
    fontWeight: '700',
    letterSpacing: 0.6,
    textTransform: 'uppercase',
  },
};
