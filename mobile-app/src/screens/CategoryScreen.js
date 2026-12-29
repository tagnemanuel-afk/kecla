import React from 'react';
import { FlatList, Pressable, RefreshControl, ScrollView, StyleSheet, Text, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { fmtFCFA } from '../constants';
import { Card, EmptyState } from '../components';
import { ProductCard } from '../components/ProductCard';
import { radius, spacing, typography, useTheme } from '../theme';
import { triggerSelection } from '../utils/feedback';

/**
 * Détail d’une catégorie.
 */
export function CategoryScreen({
  categoryStats,
  activeCatStats,
  onSelectCategory,
  onAddInCategory,
  onEditItem,
  onDeleteItem,
  refreshing,
  onRefresh,
}) {
  const { colors } = useTheme();

  // Élément stable (pas une fonction) : évite de recréer l'en-tête à chaque rendu.
  const header = (
    <View style={styles.header}>
      {categoryStats ? (
        <ScrollView
          horizontal
          showsHorizontalScrollIndicator={false}
          contentContainerStyle={styles.catPillsRow}
        >
          {categoryStats.map((cat) => {
            const active = cat.key === activeCatStats.key;
            return (
              <Pressable
                key={cat.key}
                onPress={() => {
                  triggerSelection();
                  onSelectCategory(cat.key);
                }}
                accessibilityRole="tab"
                accessibilityState={{ selected: active }}
                style={({ pressed }) => [
                  styles.catPill,
                  {
                    backgroundColor: active ? colors.primarySoft : colors.surface,
                    borderColor: active ? colors.primary : colors.borderStrong,
                  },
                  pressed && { opacity: 0.75 },
                ]}
              >
                <Ionicons
                  name={cat.iconName || 'cube-outline'}
                  size={14}
                  color={active ? colors.primary : colors.textSecondary}
                />
                <Text
                  style={[
                    styles.catPillText,
                    { color: active ? colors.primary : colors.textSecondary },
                    active && { fontWeight: '700' },
                  ]}
                >
                  {cat.label} ({cat.totalQty})
                </Text>
              </Pressable>
            );
          })}
        </ScrollView>
      ) : null}

      <View style={[styles.banner, { backgroundColor: colors.primaryAction }]}>
        <View style={styles.bannerText}>
          <View style={styles.bannerTitleRow}>
            <Ionicons
              name={activeCatStats.iconName || 'cube-outline'}
              size={22}
              color={colors.onPrimary}
            />
            <Text style={[styles.bannerTitle, { color: colors.onPrimary }]}>
              {activeCatStats.label}
            </Text>
          </View>
          <Text style={[styles.bannerSub, { color: colors.onPrimary, opacity: 0.85 }]}>
            {activeCatStats.desc}
          </Text>
        </View>
        {onAddInCategory ? (
        <Pressable
          onPress={() => onAddInCategory(activeCatStats)}
          accessibilityRole="button"
          style={({ pressed }) => [
            styles.bannerBtn,
            { backgroundColor: colors.onPrimary },
            pressed && { opacity: 0.85 },
          ]}
        >
          <Text style={[styles.bannerBtnText, { color: colors.primaryAction }]}>
            Ajouter
          </Text>
        </Pressable>
        ) : null}
      </View>

      <View style={styles.kpiGrid}>
        <Card style={styles.kpiCard}>
          <Text style={[styles.kpiLabel, { color: colors.textMuted }]}>
            Produits
          </Text>
          <Text style={[styles.kpiVal, { color: colors.text }]}>
            {activeCatStats.items.length}
          </Text>
        </Card>
        <Card style={styles.kpiCard}>
          <Text style={[styles.kpiLabel, { color: colors.textMuted }]}>En stock</Text>
          <Text style={[styles.kpiVal, { color: colors.primary }]}>
            {activeCatStats.totalQty}
          </Text>
        </Card>
        <Card style={styles.kpiCard}>
          <Text style={[styles.kpiLabel, { color: colors.textMuted }]}>Valeur</Text>
          <Text style={[styles.kpiVal, { fontSize: 15, color: colors.text }]}>
            {fmtFCFA(activeCatStats.totalVal)}
          </Text>
        </Card>
      </View>
    </View>
  );

  return (
    <FlatList
      data={activeCatStats.items}
      keyExtractor={(item) => String(item.itemID)}
      renderItem={({ item }) => (
        <ProductCard
          item={item}
          onEdit={onEditItem}
          onDelete={onDeleteItem}
        />
      )}
      ListHeaderComponent={header}
      ListEmptyComponent={
        <EmptyState
          icon="wine-outline"
          title={`Aucun produit dans « ${activeCatStats.label} »`}
          description={`Conditionnement par défaut : ${activeCatStats.defaultUnit}`}
          actionLabel={onAddInCategory ? `Ajouter dans ${activeCatStats.label}` : undefined}
          onAction={onAddInCategory ? () => onAddInCategory(activeCatStats) : undefined}
        />
      }
      refreshControl={
        onRefresh ? (
          <RefreshControl
            refreshing={Boolean(refreshing)}
            onRefresh={onRefresh}
            colors={[colors.primaryAction]}
            tintColor={colors.primary}
          />
        ) : undefined
      }
      ItemSeparatorComponent={Separator}
      contentContainerStyle={styles.listContent}
      keyboardShouldPersistTaps="handled"
      showsVerticalScrollIndicator={false}
    />
  );
}

function Separator() {
  return <View style={styles.separator} />;
}

const styles = StyleSheet.create({
  listContent: {
    padding: spacing.lg,
    paddingBottom: spacing['3xl'],
  },
  header: {
    gap: spacing.md,
    marginBottom: spacing.md,
  },
  catPillsRow: {
    gap: spacing.sm,
    paddingVertical: 2,
  },
  catPill: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.xs,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    borderRadius: radius.full,
    borderWidth: 1,
  },
  catPillText: {
    ...typography.caption,
    fontWeight: '600',
  },
  banner: {
    borderRadius: radius.lg,
    padding: spacing.md,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: spacing.md,
  },
  bannerText: {
    flex: 1,
  },
  bannerTitleRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
  },
  bannerTitle: {
    ...typography.title1,
  },
  bannerSub: {
    ...typography.caption,
    marginTop: 2,
  },
  bannerBtn: {
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    borderRadius: radius.sm,
  },
  bannerBtnText: {
    ...typography.caption,
    fontWeight: '700',
  },
  kpiGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.md,
  },
  kpiCard: {
    flex: 1,
    minWidth: 135,
    padding: spacing.md,
  },
  kpiLabel: {
    ...typography.caption,
    fontWeight: '600',
  },
  kpiVal: {
    ...typography.title1,
    ...typography.tabular,
    marginTop: spacing.xs,
  },
  separator: {
    height: spacing.md,
  },
});
