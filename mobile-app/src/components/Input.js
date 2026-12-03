import React, { useState } from 'react';
import { StyleSheet, Text, TextInput, View } from 'react-native';
import { radius, spacing, typography, useTheme } from '../theme';

/**
 * Accessible, theme-aware form input with label, focus ring, helper text, and error state.
 */
export function Input({
  label,
  error,
  helperText,
  containerStyle,
  inputStyle,
  onFocus,
  onBlur,
  ...props
}) {
  const { colors } = useTheme();
  const [focused, setFocused] = useState(false);

  return (
    <View style={[styles.container, containerStyle]}>
      {label ? <Text style={[styles.label, { color: colors.text }]}>{label}</Text> : null}
      <TextInput
        placeholderTextColor={colors.textMuted}
        onFocus={(e) => {
          setFocused(true);
          onFocus?.(e);
        }}
        onBlur={(e) => {
          setFocused(false);
          onBlur?.(e);
        }}
        style={[
          styles.input,
          {
            backgroundColor: colors.surfaceMuted,
            borderColor: colors.borderStrong,
            color: colors.text,
          },
          focused && { borderColor: colors.primary, backgroundColor: colors.surface },
          error && { borderColor: colors.danger, backgroundColor: colors.dangerSoft },
          inputStyle,
        ]}
        {...props}
      />
      {error ? (
        <Text style={[styles.helperText, { color: colors.danger }]}>{error}</Text>
      ) : helperText ? (
        <Text style={[styles.helperText, { color: colors.textMuted }]}>{helperText}</Text>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    marginBottom: spacing.md,
  },
  label: {
    ...typography.caption,
    fontWeight: '600',
    marginBottom: spacing.xs,
  },
  input: {
    minHeight: 44,
    borderWidth: 1.5,
    borderRadius: radius.md,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    ...typography.body,
  },
  helperText: {
    ...typography.caption,
    marginTop: spacing.xs,
  },
});
