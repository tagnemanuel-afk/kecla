import React from 'react';
import { FlatList, ScrollView, StyleSheet, Text, TouchableOpacity, View } from 'react-native';
import { fmtFCFA } from '../constants';
import { Card, EmptyState } from '../components';
import { ProductCard } from '../components/ProductCard';
import { colors, radius, spacing, typography } from '../theme';

/**
 * Category detail screen with horizontal category switcher, KPIs, and FlatList of products.
 */
export function CategoryScreen({
  categoryStats,
  activeCatStats,
  onSelectCategory,
  onAddInCategory,
  onAdjustStock,
  onEditItem,
  onDeleteItem,
}) {
  const renderHeader = () => (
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
              <TouchableOpacity
                key={cat.key}
                onPress={() => onSelectCategory(cat.key)}
                style={[styles.catPill, active && styles.catPillActive]}
              >
                <Text style={[styles.catPillText, active && styles.catPillTextActive]}>
                  {cat.icon} {cat.label} ({cat.totalQty})
                </Text>
              </TouchableOpacity>
            );
          })}
        </ScrollView>
      ) : null}

      <View style={styles.banner}>
        <View style={styles.bannerText}>
          <Text style={styles.bannerTitle}>
            {activeCatStats.icon} {activeCatStats.label}
          </Text>
          <Text style={styles.bannerSub}>{activeCatStats.desc}</Text>
        </View>
        <TouchableOpacity
          onPress={() => onAddInCategory(activeCatStats)}
          style={styles.bannerBtn}
        >
          <Text style={styles.bannerBtnText}>+ Ajouter ici</Text>
        </TouchableOpacity>
      </View>

      <View style={styles.kpiGrid}>
        <Card style={styles.kpiCard}>
          <Text style={styles.kpiLabel}>Produits dans la catégorie</Text>
          <Text style={styles.kpiVal}>{activeCatStats.items.length}</Text>
        </Card>
        <Card style={styles.kpiCard}>
          <Text style={styles.kpiLabel}>Stock Restant</Text>
          <Text style={[styles.kpiVal, { color: colors.primary }]}>
            {activeCatStats.totalQty}
          </Text>
        </Card>
        <Card style={styles.kpiCard}>
          <Text style={styles.kpiLabel}>Valeur Restante</Text>
          <Text style={[styles.kpiVal, { fontSize: 15 }]}>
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
          onAdjustStock={onAdjustStock}
          onEdit={onEditItem}
          onDelete={onDeleteItem}
        />
      )}
      ListHeaderComponent={renderHeader}
      ListEmptyComponent={
        <EmptyState
          icon="wine-outline"
          title={`Aucun produit dans « ${activeCatStats.label} »`}
          description={`Conditionnement par défaut : ${activeCatStats.defaultUnit}`}
          actionLabel={`+ Ajouter dans ${activeCatStats.label}`}
          onAction={() => onAddInCategory(activeCatStats)}
        />
      }
      ItemSeparatorComponent={() => <View style={styles.separator} />}
      contentContainerStyle={styles.listContent}
      keyboardShouldPersistTaps="handled"
      showsVerticalScrollIndicator={false}
    />
  );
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
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    borderRadius: radius.full,
    backgroundColor: colors.surface,
    borderWidth: 1,
    borderColor: colors.border,
  },
  catPillActive: {
    backgroundColor: colors.primarySoft,
    borderColor: colors.primary,
  },
  catPillText: {
    ...typography.caption,
    fontWeight: '600',
    color: colors.textSecondary,
  },
  catPillTextActive: {
    color: colors.primary,
    fontWeight: '700',
  },
  banner: {
    backgroundColor: colors.primary,
    borderRadius: radius.lg,
    padding: spacing.lg,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: spacing.md,
  },
  bannerText: {
    flex: 1,
  },
  bannerTitle: {
    ...typography.title1,
    color: colors.onPrimary,
  },
  bannerSub: {
    ...typography.caption,
    color: colors.primarySoft,
    marginTop: 2,
  },
  bannerBtn: {
    backgroundColor: colors.onPrimary,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    borderRadius: radius.sm,
  },
  bannerBtnText: {
    color: colors.primary,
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
    color: colors.textMuted,
    fontWeight: '600',
  },
  kpiVal: {
    ...typography.title1,
    color: colors.text,
    marginTop: spacing.xs,
  },
  separator: {
    height: spacing.md,
  },
});
