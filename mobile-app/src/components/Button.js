import React from 'react';
import { ActivityIndicator, Pressable, StyleSheet, Text } from 'react-native';
import { font, radius, spacing, typography, useTheme } from '../theme';
import { triggerImpact, useReducedMotion } from '../utils/feedback';

const SIZE_STYLES = {
  sm: {
    minHeight: 36,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.xs,
    textStyle: typography.caption,
  },
  md: {
    minHeight: 44,
    paddingHorizontal: spacing.lg,
    paddingVertical: spacing.sm,
    textStyle: typography.callout,
  },
  lg: {
    minHeight: 52,
    paddingHorizontal: spacing.xl,
    paddingVertical: spacing.md,
    textStyle: typography.headline,
  },
};

/**
 * Bouton de l’application.
 */
export function Button({
  title,
  onPress,
  variant = 'primary',
  size = 'md',
  loading = false,
  disabled = false,
  haptic = true,
  leftIcon = null,
  style,
  textStyle,
}) {
  const { colors, isDark } = useTheme();
  const reducedMotion = useReducedMotion();

  const variantMap = {
    primary: {
      container: { backgroundColor: colors.primaryAction },
      pressed: { backgroundColor: colors.primaryPressed },
      text: { color: colors.onPrimary },
      spinner: colors.onPrimary,
    },
    accent: {
      container: { backgroundColor: colors.accent },
      // Vert clair en mode sombre : texte foncé pour rester lisible.
      text: { color: isDark ? colors.bg : colors.onPrimary },
      spinner: isDark ? colors.bg : colors.onPrimary,
    },
    secondary: {
      container: {
        backgroundColor: colors.primarySoft,
        borderWidth: 1,
        borderColor: isDark ? 'rgba(96, 165, 250, 0.25)' : '#DBEAFE',
      },
      text: { color: colors.primary },
      spinner: colors.primary,
    },
    ghost: {
      container: {
        backgroundColor: colors.surface,
        borderWidth: 1,
        borderColor: colors.borderStrong,
      },
      text: { color: colors.text },
      spinner: colors.text,
    },
    danger: {
      container: { backgroundColor: colors.danger },
      text: { color: colors.onPrimary },
      spinner: colors.onPrimary,
    },
  };

  const v = variantMap[variant] || variantMap.primary;
  const s = SIZE_STYLES[size] || SIZE_STYLES.md;
  const isDisabled = disabled || loading;

  const handlePress = () => {
    if (isDisabled) return;
    if (haptic) triggerImpact();
    onPress?.();
  };

  return (
    <Pressable
      onPress={handlePress}
      disabled={isDisabled}
      android_ripple={{ color: colors.ripple }}
      accessibilityRole="button"
      accessibilityState={{ disabled: isDisabled, busy: loading }}
      style={({ pressed }) => [
        styles.base,
        v.container,
        {
          minHeight: s.minHeight,
          paddingHorizontal: s.paddingHorizontal,
          paddingVertical: s.paddingVertical,
        },
        pressed && !isDisabled && v.pressed,
        pressed && !isDisabled && (reducedMotion ? styles.pressedReduced : styles.pressed),
        isDisabled && styles.disabled,
        style,
      ]}
    >
      {loading ? (
        <ActivityIndicator size="small" color={v.spinner} />
      ) : (
        <>
          {leftIcon}
          <Text style={[s.textStyle, v.text, styles.label, textStyle]}>{title}</Text>
        </>
      )}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  base: {
    borderRadius: radius.md,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: spacing.sm,
  },
  label: {
    textAlign: 'center',
    ...font('600'),
  },
  pressed: {
    opacity: 0.92,
    transform: [{ scale: 0.985 }],
  },
  pressedReduced: {
    opacity: 0.92,
  },
  disabled: {
    opacity: 0.45,
  },
});
