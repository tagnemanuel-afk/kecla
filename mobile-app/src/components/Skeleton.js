import React, { useEffect, useRef } from 'react';
import { Animated, StyleSheet, View } from 'react-native';
import { radius, spacing, useTheme } from '../theme';
import { useReducedMotion } from '../utils/feedback';

/**
 * Bloc gris qui « respire » pendant un chargement. Immobile si l'utilisateur a demandé
 * moins d'animations.
 */
export function Skeleton({ width = '100%', height = 14, rounded = radius.sm, style }) {
  const { colors } = useTheme();
  const reducedMotion = useReducedMotion();
  const opacity = useRef(new Animated.Value(1)).current;

  useEffect(() => {
    if (reducedMotion) return undefined;
    const loop = Animated.loop(
      Animated.sequence([
        Animated.timing(opacity, { toValue: 0.45, duration: 700, useNativeDriver: true }),
        Animated.timing(opacity, { toValue: 1, duration: 700, useNativeDriver: true }),
      ])
    );
    loop.start();
    return () => loop.stop();
  }, [opacity, reducedMotion]);

  return (
    <Animated.View
      accessibilityElementsHidden
      importantForAccessibility="no-hide-descendants"
      style={[{ width, height, borderRadius: rounded, backgroundColor: colors.skeleton, opacity }, style]}
    />
  );
}

/** Squelette d'une liste de cartes produit. */
export function SkeletonList({ rows = 4 }) {
  const { colors } = useTheme();
  return (
    <View accessibilityLabel="Chargement" accessibilityRole="progressbar">
      {Array.from({ length: rows }, (_, i) => (
        <View key={i} style={[styles.row, { backgroundColor: colors.surface, borderColor: colors.border }]}>
          <Skeleton width={40} height={40} rounded={radius.md} />
          <View style={styles.lines}>
            <Skeleton width="60%" height={14} />
            <Skeleton width="35%" height={12} />
          </View>
          <Skeleton width={56} height={24} rounded={radius.full} />
        </View>
      ))}
    </View>
  );
}

const styles = StyleSheet.create({
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.md,
    padding: spacing.md,
    borderRadius: radius.lg,
    borderWidth: 1,
    marginBottom: spacing.sm,
  },
  lines: {
    flex: 1,
    gap: spacing.sm,
  },
});
