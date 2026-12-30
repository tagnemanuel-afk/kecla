import React from 'react';
import { Platform, Pressable, StyleSheet, Text, View, useWindowDimensions } from 'react-native';
import { Icon } from './Icon';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { font, shadows, spacing, typography, useTheme } from '../theme';

const TABS = [
  { key: 'dashboard', label: 'Accueil', icon: 'grid-outline', activeIcon: 'grid' },
  { key: 'category', label: 'Catégories', icon: 'layers-outline', activeIcon: 'layers' },
  { key: 'new', label: 'Ajouter', icon: 'add-circle-outline', activeIcon: 'add-circle' },
  { key: 'pos', label: 'Caisse', icon: 'receipt-outline', activeIcon: 'receipt' },
  { key: 'history', label: 'Historique', icon: 'time-outline', activeIcon: 'time' },
];

/**
 * Barre de navigation du bas (téléphone).
 */
export function BottomNav({ activeScreen, onNavigate, hiddenTabs = [], tabs = TABS }) {
  const { colors } = useTheme();
  const insets = useSafeAreaInsets();
  const { width } = useWindowDimensions();
  const isNarrow = width < 360;
  const bottomPadding = Math.max(insets.bottom, spacing.sm);

  return (
    <View
      style={[
        styles.container,
        shadows.md,
        {
          backgroundColor: colors.surface,
          borderTopColor: colors.border,
          paddingBottom: bottomPadding,
        },
      ]}
    >
      {tabs.filter((t) => !hiddenTabs.includes(t.key)).map((tab) => {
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
            <View
              style={[styles.indicator, { backgroundColor: isActive ? colors.primaryAction : 'transparent' }]}
            />
            <View style={[styles.iconPill, isActive && { backgroundColor: colors.primarySoft }]}>
            <Icon
              name={isActive ? tab.activeIcon : tab.icon}
              size={isNarrow ? 20 : 22}
              color={isActive ? colors.primary : colors.textMuted}
            />
            </View>
            <Text
              style={[
                styles.label,
                { color: isActive ? colors.primary : colors.textMuted },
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
    borderTopWidth: 1,
    paddingTop: spacing.sm,
    paddingHorizontal: spacing.xs,
    ...Platform.select({
      web: {
        boxShadow: '0 -1px 0 rgba(11, 18, 32, 0.04), 0 -6px 16px rgba(11, 18, 32, 0.05)',
      },
    }),
  },
  tab: {
    flex: 1,
    minHeight: 52,
    alignItems: 'center',
    justifyContent: 'center',
    gap: 2,
  },
  indicator: {
    position: 'absolute',
    top: -spacing.sm,
    width: 28,
    height: 3,
    borderBottomLeftRadius: 3,
    borderBottomRightRadius: 3,
  },
  iconPill: {
    paddingHorizontal: 14,
    paddingVertical: 3,
    borderRadius: 999,
  },
  tabPressed: {
    opacity: 0.7,
  },
  label: {
    ...typography.caption,
    fontSize: 11,
  },
  labelNarrow: {
    fontSize: 10,
  },
  labelActive: {
    ...font('600'),
  },
});
