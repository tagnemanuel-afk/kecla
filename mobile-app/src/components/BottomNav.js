import React from 'react';
import { Platform, Pressable, StyleSheet, Text, View, useWindowDimensions } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { colors, shadows, spacing, typography } from '../theme';

const TABS = [
  { key: 'dashboard', label: 'Accueil', icon: 'grid-outline', activeIcon: 'grid' },
  { key: 'category', label: 'Catégories', icon: 'layers-outline', activeIcon: 'layers' },
  { key: 'new', label: 'Ajouter', icon: 'add-circle-outline', activeIcon: 'add-circle' },
  { key: 'pos', label: 'Caisse', icon: 'receipt-outline', activeIcon: 'receipt' },
  { key: 'history', label: 'Historique', icon: 'time-outline', activeIcon: 'time' },
];

/**
 * Mobile bottom navigation bar with safe-area bottom inset handling.
 */
export function BottomNav({ activeScreen, onNavigate }) {
  const insets = useSafeAreaInsets();
  const { width } = useWindowDimensions();
  const isNarrow = width < 360;
  const bottomPadding = Math.max(insets.bottom, spacing.sm);

  return (
    <View
      style={[
        styles.container,
        shadows.md,
        { paddingBottom: bottomPadding },
      ]}
    >
      {TABS.map((tab) => {
        const isActive = activeScreen === tab.key;
        return (
          <Pressable
            key={tab.key}
            onPress={() => onNavigate(tab.key)}
            accessibilityRole="tab"
            accessibilityState={{ selected: isActive }}
            style={({ pressed }) => [
              styles.tab,
              pressed && styles.tabPressed,
            ]}
          >
            <Ionicons
              name={isActive ? tab.activeIcon : tab.icon}
              size={isNarrow ? 20 : 22}
              color={isActive ? colors.primary : colors.textMuted}
            />
            <Text
              style={[
                styles.label,
                isNarrow && styles.labelNarrow,
                isActive && styles.labelActive,
              ]}
              numberOfLines={1}
              adjustsFontSizeToFit
              minimumFontScale={0.8}
            >
              {tab.label}
            </Text>
          </Pressable>
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flexDirection: 'row',
    backgroundColor: colors.surface,
    borderTopWidth: 1,
    borderTopColor: colors.border,
    paddingTop: spacing.sm,
    paddingHorizontal: spacing.xs,
    ...Platform.select({
      web: {
        boxShadow: '0 -2px 10px rgba(17, 24, 39, 0.06)',
      },
    }),
  },
  tab: {
    flex: 1,
    minHeight: 48,
    alignItems: 'center',
    justifyContent: 'center',
    gap: 2,
  },
  tabPressed: {
    opacity: 0.7,
  },
  label: {
    ...typography.caption,
    fontSize: 11,
    color: colors.textMuted,
  },
  labelNarrow: {
    fontSize: 10,
  },
  labelActive: {
    color: colors.primary,
    fontWeight: '700',
  },
});
