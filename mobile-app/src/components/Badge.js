import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { font, radius, spacing, typography, useTheme } from '../theme';

/**
 * Petite pastille (stock, statut, compteur). `dot` ajoute un point de couleur devant le texte.
 */
export function Badge({ label, variant = 'neutral', dot = false, style, textStyle }) {
  const { colors } = useTheme();

  const variants = {
    neutral: { bg: colors.surfaceMuted, text: colors.textSecondary, dot: colors.textMuted },
    primary: { bg: colors.primarySoft, text: colors.primary, dot: colors.primary },
    accent: { bg: colors.accentSoft, text: colors.accent, dot: colors.successSolid },
    success: { bg: colors.successSoft, text: colors.success, dot: colors.successSolid },
    warning: { bg: colors.warningSoft, text: colors.warning, dot: colors.warningSolid },
    danger: { bg: colors.dangerSoft, text: colors.danger, dot: colors.dangerSolid },
  };
  const palette = variants[variant] || variants.neutral;

  return (
    <View style={[styles.base, { backgroundColor: palette.bg }, style]}>
      {dot ? <View style={[styles.dot, { backgroundColor: palette.dot }]} /> : null}
      <Text style={[styles.text, { color: palette.text }, textStyle]}>{label}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  base: {
    alignSelf: 'flex-start',
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    paddingHorizontal: spacing.sm + 2,
    paddingVertical: 3,
    borderRadius: radius.full,
  },
  dot: {
    width: 6,
    height: 6,
    borderRadius: 3,
  },
  text: {
    ...typography.caption,
    ...font('600'),
  },
});
