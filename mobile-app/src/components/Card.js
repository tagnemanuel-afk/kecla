import React from 'react';
import { Pressable, StyleSheet, View } from 'react-native';
import { radius, shadows, spacing, useTheme } from '../theme';
import { useReducedMotion } from '../utils/feedback';

/**
 * Carte (bloc blanc arrondi).
 */
export function Card({
  children,
  onPress,
  padded = true,
  elevated = false,
  style,
}) {
  const { colors } = useTheme();
  const reducedMotion = useReducedMotion();

  const cardStyle = [
    styles.base,
    {
      backgroundColor: colors.surface,
      borderColor: colors.border,
    },
    padded && styles.padded,
    shadows.sm,
    elevated && shadows.md,
    style,
  ];

  if (onPress) {
    return (
      <Pressable
        onPress={onPress}
        android_ripple={{ color: colors.ripple }}
        accessibilityRole="button"
        style={({ pressed }) => [
          cardStyle,
          pressed && (reducedMotion ? styles.pressedReduced : styles.pressed),
        ]}
      >
        {children}
      </Pressable>
    );
  }

  return <View style={cardStyle}>{children}</View>;
}

const styles = StyleSheet.create({
  base: {
    borderRadius: radius.lg,
    borderWidth: 1,
  },
  padded: {
    padding: spacing.lg,
  },
  pressed: {
    opacity: 0.92,
    transform: [{ scale: 0.99 }],
  },
  pressedReduced: {
    opacity: 0.92,
  },
});
