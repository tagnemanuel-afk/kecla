import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { radius, spacing, typography, useTheme } from '../theme';
import { triggerSelection } from '../utils/feedback';

/**
 * Rangée de choix (un seul sélectionné) : options = [{ key, label }].
 */
export function ChoiceChips({ label, options, value, onChange, style }) {
  const { colors } = useTheme();
  return (
    <View style={[styles.wrap, style]}>
      {label ? <Text style={[styles.label, { color: colors.text }]}>{label}</Text> : null}
      <View style={styles.row}>
        {options.map((opt) => {
          const active = opt.key === value;
          return (
            <Pressable
              key={String(opt.key)}
              onPress={() => {
                triggerSelection();
                onChange(opt.key);
              }}
              accessibilityRole="radio"
              accessibilityState={{ selected: active }}
              style={({ pressed }) => [
                styles.chip,
                {
                  borderColor: active ? colors.primaryAction : colors.border,
                  backgroundColor: active ? colors.primaryAction : colors.surfaceMuted,
                },
                pressed && { opacity: 0.8 },
              ]}
            >
              <Text style={[styles.text, { color: active ? colors.onPrimary : colors.text }, active && styles.textActive]}>
                {opt.label}
              </Text>
            </Pressable>
          );
        })}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: {
    marginBottom: spacing.md,
  },
  label: {
    ...typography.caption,
    fontWeight: '600',
    marginBottom: spacing.xs,
  },
  row: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.xs + 2,
  },
  chip: {
    minHeight: 38,
    justifyContent: 'center',
    paddingHorizontal: spacing.md,
    borderRadius: radius.full,
    borderWidth: 1,
  },
  text: {
    ...typography.callout,
    fontWeight: '500',
  },
  textActive: {
    fontWeight: '700',
  },
});
