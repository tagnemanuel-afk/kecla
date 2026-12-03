import React from 'react';
import { ActivityIndicator, FlatList, StyleSheet, Text, View } from 'react-native';
import { fmtFCFA } from '../constants';
import { Badge, Card, EmptyState, Input } from '../components';
import { ProductCard } from '../components/ProductCard';
import { colors, spacing, typography } from '../theme';

/**
 * Dashboard screen showing KPIs, category overview, and searchable FlatList of products.
 */
export function DashboardScreen({
  summary,
  categoryStats,
  filteredItems,
  search,
  setSearch,
  loading,
  onNavigate,
  onAdjustStock,
  onEditItem,
  onDeleteItem,
}) {
  const renderHeader = () => (
    <View style={styles.header}>
      <View style={styles.kpiGrid}>
        <Card style={styles.kpiCard}>
          <Text style={styles.kpiLabel}>Références</Text>
          <Text style={styles.kpiVal}>{summary.totalItems}</Text>
        </Card>
        <Card style={styles.kpiCard}>
          <Text style={styles.kpiLabel}>Stock Total</Text>
          <Text style={styles.kpiVal}>{summary.totalUnits}</Text>
        </Card>
        <Card style={styles.kpiCard}>
          <Text style={styles.kpiLabel}>Valeur Stock</Text>
          <Text style={[styles.kpiVal, styles.kpiValuePrimary]}>
            {fmtFCFA(summary.totalValue)}
          </Text>
        </Card>
        <Card style={styles.kpiCard}>
          <Text style={styles.kpiLabel}>Stock Faible</Text>
          <Text style={[styles.kpiVal, { color: colors.warning }]}>
            {summary.lowStockItems}
          </Text>
        </Card>
      </View>

      <Card>
        <Text style={styles.sectionTitle}>
          Catégories du Magasin (cliquez pour voir les détails)
        </Text>
        <View style={styles.catGrid}>
          {categoryStats.map((cat) => (
            <Card
              key={cat.key}
              onPress={() => onNavigate('category', cat.key)}
              style={styles.catCard}
            >
              <View style={styles.rowBetween}>
                <Text style={styles.catIcon}>{cat.icon}</Text>
                <Badge label={`${cat.totalQty} en stock`} variant="primary" />
              </View>
              <Text style={styles.catCardTitle}>{cat.label}</Text>
              <Text style={styles.catCardSub}>
                {cat.items.length} produit(s) • {fmtFCFA(cat.totalVal)}
              </Text>
            </Card>
          ))}
        </View>
      </Card>

      <Card style={styles.searchCard}>
        <View style={styles.searchHeader}>
          <Text style={[styles.sectionTitle, { marginBottom: 0 }]}>Tous les Produits</Text>
          <Input
            containerStyle={styles.searchInputWrap}
            placeholder="Rechercher (Kadji, Jus, RT...)"
            value={search}
            onChangeText={setSearch}
          />
        </View>
        {loading ? <ActivityIndicator size="large" color={colors.primary} /> : null}
      </Card>
    </View>
  );

  const hasSearchQuery = search.trim().length > 0;

  return (
    <FlatList
      data={filteredItems}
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
        loading ? null : hasSearchQuery ? (
          <EmptyState
            icon="search-outline"
            title="Aucun résultat"
            description={`Aucun produit ne correspond à « ${search.trim()} ».`}
          />
        ) : (
          <EmptyState
            icon="cube-outline"
            title="Votre magasin est vide"
            description="Cliquez sur « + Nouvel Enregistrement » pour choisir une catégorie (Bières, Jus, Alcool Mix...) et ajouter vos produits."
            actionLabel="➕ Nouvel Enregistrement"
            onAction={() => onNavigate('new')}
          />
        )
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
    gap: spacing.lg,
    marginBottom: spacing.md,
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
    ...typography.overline,
    color: colors.textMuted,
    textTransform: 'none',
    letterSpacing: 0,
  },
  kpiVal: {
    ...typography.title1,
    color: colors.text,
    marginTop: spacing.xs,
  },
  kpiValuePrimary: {
    fontSize: 15,
    color: colors.primary,
  },
  sectionTitle: {
    ...typography.headline,
    color: colors.text,
    marginBottom: spacing.md,
  },
  catGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.md,
  },
  catCard: {
    flex: 1,
    minWidth: 160,
    backgroundColor: colors.bg,
    gap: spacing.xs + 2,
  },
  rowBetween: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  catIcon: {
    fontSize: 24,
  },
  catCardTitle: {
    ...typography.headline,
    color: colors.text,
  },
  catCardSub: {
    ...typography.caption,
    color: colors.textMuted,
  },
  searchCard: {
    paddingBottom: spacing.md,
  },
  searchHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    flexWrap: 'wrap',
    gap: spacing.sm,
  },
  searchInputWrap: {
    minWidth: 220,
    marginBottom: 0,
  },
  separator: {
    height: spacing.md,
  },
});
