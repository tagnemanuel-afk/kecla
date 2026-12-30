import React, { useMemo } from 'react';
import { FlatList, RefreshControl, StyleSheet, Text, View, useWindowDimensions } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { fmtFCFA } from '../constants';
import { Card, EmptyState, Input } from '../components';
import { ProductCard } from '../components/ProductCard';
import { radius, spacing, typography, useTheme } from '../theme';

function greeting() {
  const h = new Date().getHours();
  return h < 18 ? 'Bonjour' : 'Bonsoir';
}

function isLowStock(item) {
  return Number(item.currentStock || 0) <= Number(item.reorderLevel || 0);
}

/**
 * Tableau de bord : indicateurs, catégories compactes et liste des produits
 * (stock faible / rupture en premier).
 */
export function DashboardScreen({
  summary,
  categoryStats,
  filteredItems,
  search,
  setSearch,
  loading,
  refreshing,
  onRefresh,
  onNavigate,
  onEditItem,
  onDeleteItem,
  userName,
  canManage = true,
}) {
  const { colors } = useTheme();
  const { width } = useWindowDimensions();
  const isMobile = width < 768;

  const sortedItems = useMemo(
    () =>
      [...filteredItems].sort((a, b) => {
        const lowDiff = Number(isLowStock(b)) - Number(isLowStock(a));
        if (lowDiff !== 0) return lowDiff;
        return String(a.itemName || '').localeCompare(String(b.itemName || ''), 'fr');
      }),
    [filteredItems]
  );

  // L'en-tête est un élément (et non une fonction recréée à chaque rendu) :
  // le champ de recherche garde ainsi le focus pendant la saisie.
  const header = (
    <View style={styles.header}>
      {userName ? (
        <Text style={[styles.greeting, { color: colors.text }]}>
          {greeting()}, {String(userName).split(' ')[0]}
        </Text>
      ) : null}

      <View style={[styles.hero, { backgroundColor: colors.primaryAction }]}>
        <Text style={[styles.heroLabel, { color: colors.onPrimary }]}>Valeur du stock</Text>
        <Text style={[styles.heroValue, { color: colors.onPrimary }]} numberOfLines={1} adjustsFontSizeToFit>
          {fmtFCFA(summary.totalValue)}
        </Text>
        <View style={styles.heroStats}>
          <View style={styles.heroStat}>
            <Text style={[styles.heroStatNum, { color: colors.onPrimary }]}>{summary.totalItems}</Text>
            <Text style={[styles.heroStatLabel, { color: colors.onPrimary }]}>produits</Text>
          </View>
          <View style={[styles.heroDivider, { backgroundColor: colors.onPrimary }]} />
          <View style={styles.heroStat}>
            <Text style={[styles.heroStatNum, { color: colors.onPrimary }]}>{summary.totalUnits}</Text>
            <Text style={[styles.heroStatLabel, { color: colors.onPrimary }]}>unités en stock</Text>
          </View>
        </View>
      </View>

      {summary.lowStockItems > 0 ? (
        <View style={[styles.alert, { backgroundColor: colors.warningSoft, borderColor: colors.warning }]}>
          <Ionicons name="alert-circle-outline" size={20} color={colors.warning} />
          <Text style={[styles.alertText, { color: colors.text }]}>
            {summary.lowStockItems === 1
              ? '1 produit est presque épuisé.'
              : `${summary.lowStockItems} produits sont presque épuisés.`}{' '}
            <Text style={{ color: colors.textMuted }}>Ils sont en haut de la liste.</Text>
          </Text>
        </View>
      ) : null}

      <View>
        <Text style={[styles.sectionTitle, { color: colors.text }]}>Catégories</Text>
        <View style={styles.catGrid}>
          {categoryStats.map((cat) => (
            <Card
              key={cat.key}
              onPress={() => onNavigate('category', cat.key)}
              style={[styles.catCard, isMobile && styles.catCardMobile]}
            >
              <View style={[styles.catIconWrap, { backgroundColor: colors.primarySoft }]}>
                <Ionicons name={cat.iconName || 'cube-outline'} size={18} color={colors.primary} />
              </View>
              <View style={styles.catText}>
                <Text style={[styles.catCardTitle, { color: colors.text }]} numberOfLines={1}>
                  {cat.label}
                </Text>
                <Text style={[styles.catCardSub, { color: colors.textMuted }]} numberOfLines={1}>
                  {cat.totalQty} u. • {cat.items.length} {cat.items.length > 1 ? 'produits' : 'produit'}
                </Text>
              </View>
            </Card>
          ))}
        </View>
      </View>

      <View style={styles.searchHeader}>
        <Text style={[styles.sectionTitle, styles.noMargin, { color: colors.text }]}>Produits</Text>
        <Input
          containerStyle={[styles.searchInputWrap, isMobile && styles.searchInputMobile]}
          placeholder="Rechercher un produit"
          value={search}
          onChangeText={setSearch}
          returnKeyType="search"
          autoCorrect={false}
        />
      </View>
    </View>
  );

  const hasSearchQuery = search.trim().length > 0;

  return (
    <FlatList
      data={sortedItems}
      keyExtractor={(item) => String(item.itemID)}
      renderItem={({ item }) => <ProductCard item={item} onEdit={onEditItem} onDelete={onDeleteItem} />}
      ListHeaderComponent={header}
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
            title="Aucun produit enregistré"
            description={canManage ? 'Touchez « Ajouter » pour choisir une catégorie et enregistrer vos produits.' : 'Aucun produit n’a encore été enregistré dans ce dépôt.'}
            actionLabel={canManage ? 'Ajouter un produit' : undefined}
            onAction={canManage ? () => onNavigate('new') : undefined}
          />
        )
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
    gap: spacing.lg,
    marginBottom: spacing.md,
  },
  greeting: {
    ...typography.display,
  },
  hero: {
    borderRadius: radius.xl,
    padding: spacing.xl,
  },
  heroLabel: {
    ...typography.callout,
    opacity: 0.8,
  },
  heroValue: {
    fontSize: 30,
    lineHeight: 36,
    fontWeight: '800',
    ...typography.tabular,
    marginTop: spacing.xs,
  },
  heroStats: {
    flexDirection: 'row',
    alignItems: 'center',
    marginTop: spacing.lg,
    gap: spacing.lg,
  },
  heroStat: {
    flexDirection: 'row',
    alignItems: 'baseline',
    gap: spacing.xs,
  },
  heroStatNum: {
    ...typography.title2,
    ...typography.tabular,
  },
  heroStatLabel: {
    ...typography.caption,
    opacity: 0.8,
  },
  heroDivider: {
    width: 1,
    height: 16,
    opacity: 0.3,
  },
  alert: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
    borderWidth: 1,
    borderRadius: radius.lg,
    padding: spacing.md,
  },
  alertText: {
    ...typography.body,
    flex: 1,
  },
  sectionTitle: {
    ...typography.headline,
    marginBottom: spacing.sm,
  },
  noMargin: {
    marginBottom: 0,
  },
  catGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.sm,
  },
  catCard: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
    flexGrow: 1,
    flexBasis: '30%',
    minWidth: 180,
    padding: spacing.sm + 2,
  },
  catCardMobile: {
    flexBasis: '45%',
    minWidth: 0,
  },
  catIconWrap: {
    width: 32,
    height: 32,
    borderRadius: radius.md,
    alignItems: 'center',
    justifyContent: 'center',
  },
  catText: {
    flex: 1,
    minWidth: 0,
  },
  catCardTitle: {
    ...typography.callout,
  },
  catCardSub: {
    ...typography.caption,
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
  searchInputMobile: {
    width: '100%',
  },
  separator: {
    height: spacing.md,
  },
});
