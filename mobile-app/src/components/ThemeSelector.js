import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { radius, spacing, typography, useTheme } from '../theme';
import { triggerSelection } from '../utils/feedback';

const OPTIONS = [
  { key: 'light', label: 'Clair', icon: 'sunny-outline' },
  { key: 'dark', label: 'Sombre', icon: 'moon-outline' },
  { key: 'system', label: 'Système', icon: 'phone-portrait-outline' },
];

/**
 * Choix du thème : clair, sombre ou système.
 */
export function ThemeSelector({ compact = false }) {
  const { mode, setMode, colors } = useTheme();

  return (
    <View
      style={[
        styles.row,
        compact && styles.rowCompact,
        {
          backgroundColor: colors.surfaceMuted,
          borderColor: colors.borderStrong,
        },
      ]}
    >
      {OPTIONS.map((opt) => {
        const active = mode === opt.key;
        return (
          <Pressable
            key={opt.key}
            onPress={() => {
              triggerSelection();
              setMode(opt.key);
            }}
            accessibilityRole="radio"
            accessibilityState={{ selected: active }}
            accessibilityLabel={`Thème ${opt.label}`}
            style={({ pressed }) => [
              styles.btn,
              compact && styles.btnCompact,
              active && { backgroundColor: colors.primaryAction },
              pressed && { opacity: 0.78 },
            ]}
          >
            <Ionicons
              name={opt.icon}
              size={14}
              color={active ? colors.onPrimary : colors.textSecondary}
            />
            {!compact && (
              <Text
                style={[
                  styles.label,
                  { color: active ? colors.onPrimary : colors.textSecondary },
                  active && styles.labelActive,
                ]}
              >
                {opt.label}
              </Text>
            )}
          </Pressable>
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  row: {
    flexDirection: 'row',
    borderWidth: 1,
    borderRadius: radius.md,
    padding: 2,
    gap: 2,
  },
  rowCompact: {
    alignSelf: 'flex-start',
  },
  btn: {
    flex: 1,
    minHeight: 34,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 4,
    borderRadius: radius.sm,
    paddingHorizontal: spacing.sm,
  },
  // Sur le web, « flex: 0 » donnait une base de 0 % : les boutons s'écrasaient.
  btnCompact: {
    flexGrow: 0,
    flexShrink: 0,
    flexBasis: 34,
    width: 34,
    paddingHorizontal: 0,
  },
  label: {
    ...typography.caption,
  },
  labelActive: {
    fontWeight: '700',
  },
});
