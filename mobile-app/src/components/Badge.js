import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { radius, spacing, typography, useTheme } from '../theme';

/**
 * Compact theme-aware status pill for stock levels, category counts, and tags.
 */
export function Badge({ label, variant = 'neutral', style, textStyle }) {
  const { colors } = useTheme();

  const variants = {
    neutral: { bg: colors.surfaceMuted, text: colors.textSecondary },
    primary: { bg: colors.primarySoft, text: colors.primary },
    accent: { bg: colors.accentSoft, text: colors.accent },
    success: { bg: colors.successSoft, text: colors.success },
    warning: { bg: colors.warningSoft, text: colors.warning },
    danger: { bg: colors.dangerSoft, text: colors.danger },
  };
  const palette = variants[variant] || variants.neutral;

  return (
    <View style={[styles.base, { backgroundColor: palette.bg }, style]}>
      <Text style={[styles.text, { color: palette.text }, textStyle]}>{label}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  base: {
    alignSelf: 'flex-start',
    paddingHorizontal: spacing.sm + 2,
    paddingVertical: spacing.xs,
    borderRadius: radius.full,
  },
  text: {
    ...typography.caption,
    fontWeight: '700',
  },
});
