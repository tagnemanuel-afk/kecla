import React from 'react';
import { ActivityIndicator, Pressable, StyleSheet, Text } from 'react-native';
import { radius, spacing, typography, useTheme } from '../theme';
import { triggerImpact, useReducedMotion } from '../utils/feedback';

const SIZE_STYLES = {
  md: {
    minHeight: 44,
    paddingHorizontal: spacing.lg,
    paddingVertical: spacing.sm,
    textStyle: typography.callout,
  },
  lg: {
    minHeight: 50,
    paddingHorizontal: spacing.xl,
    paddingVertical: spacing.md,
    textStyle: typography.headline,
  },
};

/**
 * Reusable accessible button with >=44pt touch target, theme support, press feedback, and haptics.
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
  const { colors } = useTheme();
  const reducedMotion = useReducedMotion();

  const variantMap = {
    primary: {
      container: { backgroundColor: colors.primaryAction },
      text: { color: colors.onPrimary },
      spinner: colors.onPrimary,
    },
    accent: {
      container: { backgroundColor: colors.accent },
      text: { color: '#0B1220' === colors.bg ? '#0B1220' : colors.onPrimary },
      spinner: '#0B1220' === colors.bg ? '#0B1220' : colors.onPrimary,
    },
    secondary: {
      container: {
        backgroundColor: colors.primarySoft,
        borderWidth: 1,
        borderColor: colors.borderStrong,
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
  },
  pressed: {
    opacity: 0.88,
    transform: [{ scale: 0.98 }],
  },
  pressedReduced: {
    opacity: 0.88,
  },
  disabled: {
    opacity: 0.5,
  },
});
