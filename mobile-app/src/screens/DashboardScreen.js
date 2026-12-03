import React from 'react';
import { ActivityIndicator, FlatList, StyleSheet, Text, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { fmtFCFA } from '../constants';
import { Badge, Card, EmptyState, Input } from '../components';
import { ProductCard } from '../components/ProductCard';
import { spacing, typography, useTheme } from '../theme';

/**
 * Theme-aware dashboard screen showing KPIs, category overview, and searchable FlatList of products.
 */
export function DashboardScreen({
  summary,
  categoryStats,
  filteredItems,
  search,
  setSearch,
  loading,
  onNavigate,
  onEditItem,
  onDeleteItem,
}) {
  const { colors } = useTheme();

  const renderHeader = () => (
    <View style={styles.header}>
      <View style={styles.kpiGrid}>
        <Card style={styles.kpiCard}>
          <Text style={[styles.kpiLabel, { color: colors.textMuted }]}>Références</Text>
          <Text style={[styles.kpiVal, { color: colors.text }]}>{summary.totalItems}</Text>
        </Card>
        <Card style={styles.kpiCard}>
          <Text style={[styles.kpiLabel, { color: colors.textMuted }]}>Stock Total</Text>
          <Text style={[styles.kpiVal, { color: colors.text }]}>{summary.totalUnits}</Text>
        </Card>
        <Card style={styles.kpiCard}>
          <Text style={[styles.kpiLabel, { color: colors.textMuted }]}>Valeur Stock</Text>
          <Text style={[styles.kpiVal, styles.kpiValuePrimary, { color: colors.primary }]}>
            {fmtFCFA(summary.totalValue)}
          </Text>
        </Card>
        <Card style={styles.kpiCard}>
          <Text style={[styles.kpiLabel, { color: colors.textMuted }]}>Stock Faible</Text>
          <Text style={[styles.kpiVal, { color: colors.warning }]}>
            {summary.lowStockItems}
          </Text>
        </Card>
      </View>

      <Card>
        <Text style={[styles.sectionTitle, { color: colors.text }]}>
          Catégories du Magasin (cliquez pour voir les détails)
        </Text>
        <View style={styles.catGrid}>
          {categoryStats.map((cat) => (
            <Card
              key={cat.key}
              onPress={() => onNavigate('category', cat.key)}
              style={[styles.catCard, { backgroundColor: colors.bg }]}
            >
              <View style={styles.rowBetween}>
                <View style={[styles.catIconWrap, { backgroundColor: colors.primarySoft }]}>
                  <Ionicons name={cat.iconName || 'cube-outline'} size={20} color={colors.primary} />
                </View>
                <Badge label={`${cat.totalQty} en stock`} variant="primary" />
              </View>
              <Text style={[styles.catCardTitle, { color: colors.text }]}>{cat.label}</Text>
              <Text style={[styles.catCardSub, { color: colors.textMuted }]}>
                {cat.items.length} produit(s) • {fmtFCFA(cat.totalVal)}
              </Text>
            </Card>
          ))}
        </View>
      </Card>

      <Card style={styles.searchCard}>
        <View style={styles.searchHeader}>
          <Text style={[styles.sectionTitle, { marginBottom: 0, color: colors.text }]}>
            Tous les Produits
          </Text>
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
    gap: spacing.sm,
  },
  kpiCard: {
    flex: 1,
    minWidth: 135,
    padding: spacing.md,
  },
  kpiLabel: {
    ...typography.overline,
  },
  kpiVal: {
    ...typography.title1,
    ...typography.tabular,
    marginTop: spacing.xs,
  },
  kpiValuePrimary: {
    fontSize: 15,
    ...typography.tabular,
  },
  sectionTitle: {
    ...typography.headline,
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
    gap: spacing.xs + 2,
  },
  rowBetween: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  catIconWrap: {
    width: 32,
    height: 32,
    borderRadius: 6,
    alignItems: 'center',
    justifyContent: 'center',
  },
  catCardTitle: {
    ...typography.headline,
  },
  catCardSub: {
    ...typography.caption,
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
