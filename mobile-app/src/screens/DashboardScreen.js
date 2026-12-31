import React, { useMemo } from 'react';
import { FlatList, Pressable, RefreshControl, StyleSheet, Text, View, useWindowDimensions } from 'react-native';
import { Icon } from '../components/Icon';
import { fmtFCFA, paymentLabel } from '../constants';
import { Badge, Card, EmptyState, Input, SalesChart, SkeletonList } from '../components';
import { ProductCard } from '../components/ProductCard';
import { font, radius, spacing, typography, useTheme } from '../theme';

function greeting() {
  const h = new Date().getHours();
  return h < 18 ? 'Bonjour' : 'Bonsoir';
}

function isLowStock(item) {
  return Number(item.currentStock || 0) <= Number(item.reorderLevel || 0);
}

const todayLabel = () =>
  new Date().toLocaleDateString('fr-FR', { weekday: 'long', day: 'numeric', month: 'long' });

const timeLabel = (d) => {
  const date = new Date(d);
  const sameDay = date.toDateString() === new Date().toDateString();
  return sameDay
    ? date.toLocaleTimeString('fr-FR', { hour: '2-digit', minute: '2-digit' })
    : date.toLocaleDateString('fr-FR', { day: 'numeric', month: 'short' });
};

/**
 * Accueil : indicateurs clés, ventes de la semaine, dernières ventes, produits à réapprovisionner,
 * catégories, puis la liste des produits (stock faible en premier).
 * Les blocs « ventes » n'apparaissent que pour les comptes qui ont accès à la caisse.
 */
export function DashboardScreen({
  summary,
  sales,
  onOpenSale,
  categoryStats,
  filteredItems,
  allItems,
  search,
  setSearch,
  loading,
  refreshing,
  onRefresh,
  onNavigate,
  onEditItem,
  onDeleteItem,
  onQuickStock,
  userName,
  canManage = true,
}) {
  const { colors } = useTheme();
  const { width } = useWindowDimensions();
  const isMobile = width < 768;
  const wide = width >= 1100;

  const sortedItems = useMemo(
    () =>
      [...filteredItems].sort((a, b) => {
        const lowDiff = Number(isLowStock(b)) - Number(isLowStock(a));
        if (lowDiff !== 0) return lowDiff;
        return String(a.itemName || '').localeCompare(String(b.itemName || ''), 'fr');
      }),
    [filteredItems]
  );

  const lowItems = useMemo(
    () =>
      (allItems || filteredItems)
        .filter(isLowStock)
        .sort((a, b) => Number(a.currentStock) - Number(b.currentStock))
        .slice(0, 6),
    [allItems, filteredItems]
  );

  const weekTotal = sales ? sales.last7.reduce((s, d) => s + d.total, 0) : 0;
  const yesterday = sales ? sales.last7[sales.last7.length - 2] : null;

  const kpis = [
    sales && {
      key: 'today',
      label: 'Ventes du jour',
      value: fmtFCFA(sales.today.total),
      sub: `${sales.today.count} ${sales.today.count > 1 ? 'ventes' : 'vente'}${
        yesterday && !isMobile ? ` · hier ${fmtFCFA(yesterday.total)}` : ''
      }`,
      icon: 'receipt-outline',
    },
    {
      key: 'value',
      label: 'Valeur du stock',
      value: fmtFCFA(summary.totalValue),
      sub: 'au prix de vente',
      icon: 'wallet-outline',
    },
    {
      key: 'items',
      label: 'Produits en stock',
      value: String(summary.totalItems),
      sub: `${summary.totalUnits} unités`,
      icon: 'cube-outline',
    },
    {
      key: 'low',
      label: 'Stock faible',
      value: String(summary.lowStockItems),
      sub: summary.lowStockItems > 0 ? 'à réapprovisionner' : 'tout va bien',
      icon: summary.lowStockItems > 0 ? 'warning-outline' : 'checkmark-circle',
      tone: summary.lowStockItems > 0 ? 'warning' : 'success',
    },
  ].filter(Boolean);

  // L'en-tête est un élément (et non une fonction recréée à chaque rendu) :
  // le champ de recherche garde ainsi le focus pendant la saisie.
  const header = (
    <View style={styles.header}>
      <View>
        {userName ? (
          <Text style={[styles.greeting, { color: colors.text }]}>
            {greeting()}, {String(userName).split(' ')[0]}
          </Text>
        ) : null}
        <Text style={[styles.date, { color: colors.textMuted }]}>{todayLabel()}</Text>
      </View>

      <View style={styles.kpiGrid}>
        {kpis.map((k) => (
          <View
            key={k.key}
            style={[
              styles.kpi,
              { backgroundColor: colors.surface, borderColor: colors.border },
              { flexBasis: isMobile ? '46%' : kpis.length === 4 ? '22%' : '30%' },
            ]}
            accessible
            accessibilityLabel={`${k.label} : ${k.value}, ${k.sub}`}
          >
            <View style={styles.kpiTop}>
              <Text style={[styles.kpiLabel, { color: colors.textSecondary }]} numberOfLines={1}>
                {k.label}
              </Text>
              <Icon
                name={k.icon}
                size={16}
                color={k.tone === 'warning' ? colors.warning : k.tone === 'success' ? colors.success : colors.textMuted}
              />
            </View>
            <Text
              style={[
                styles.kpiValue,
                isMobile && styles.kpiValueMobile,
                { color: k.tone === 'warning' ? colors.warning : colors.text },
              ]}
              numberOfLines={1}
              adjustsFontSizeToFit
              minimumFontScale={0.7}
            >
              {k.value}
            </Text>
            <Text style={[styles.kpiSub, { color: colors.textMuted }]} numberOfLines={1}>
              {k.sub}
            </Text>
          </View>
        ))}
      </View>

      {sales ? (
        <View style={[styles.duo, wide && styles.duoWide]}>
          <Card style={[styles.panel, wide && styles.panelChart]}>
            <View style={styles.panelHeader}>
              <Text style={[styles.panelTitle, { color: colors.text }]}>Ventes des 7 derniers jours</Text>
              <Text style={[styles.panelMeta, { color: colors.textMuted }]}>{fmtFCFA(weekTotal)}</Text>
            </View>
            <SalesChart days={sales.last7} />
          </Card>

          <Card style={[styles.panel, wide && styles.panelSide]} padded={false}>
            <View style={[styles.panelHeader, styles.panelHeaderPadded]}>
              <Text style={[styles.panelTitle, { color: colors.text }]}>Dernières ventes</Text>
              <Pressable
                onPress={() => onNavigate('history')}
                accessibilityRole="button"
                hitSlop={8}
                style={({ pressed }) => [styles.link, pressed && { opacity: 0.6 }]}
              >
                <Text style={[styles.linkText, { color: colors.primary }]}>Tout voir</Text>
                <Icon name="chevron-forward" size={14} color={colors.primary} />
              </Pressable>
            </View>
            {sales.recent.length === 0 ? (
              <Text style={[styles.emptyLine, { color: colors.textMuted }]}>Aucune vente pour le moment.</Text>
            ) : (
              sales.recent.map((s, i) => (
                <Pressable
                  key={s.salesOrderID}
                  onPress={onOpenSale ? () => onOpenSale(s.salesOrderID) : undefined}
                  accessibilityRole="button"
                  accessibilityLabel={`Facture FAC-${s.salesOrderID}, ${s.customerName}, ${fmtFCFA(s.totalAmount)}`}
                  style={({ pressed, hovered }) => [
                    styles.saleRow,
                    { borderTopColor: colors.border },
                    i === 0 && { borderTopWidth: 0 },
                    (pressed || hovered) && { backgroundColor: colors.surfaceMuted },
                  ]}
                >
                  <View style={styles.flex1}>
                    <Text style={[styles.saleName, { color: colors.text }]} numberOfLines={1}>
                      {s.customerName}
                    </Text>
                    <Text style={[styles.saleMeta, { color: colors.textMuted }]} numberOfLines={1}>
                      FAC-{s.salesOrderID} · {timeLabel(s.orderDate)}
                      {paymentLabel(s.paymentMethod) ? ` · ${paymentLabel(s.paymentMethod)}` : ''}
                    </Text>
                  </View>
                  <Text style={[styles.saleAmount, { color: colors.text }]}>{fmtFCFA(s.totalAmount)}</Text>
                </Pressable>
              ))
            )}
          </Card>
        </View>
      ) : null}

      {lowItems.length > 0 ? (
        <Card style={[styles.lowCard, { borderColor: colors.border }]}>
          <View style={styles.panelHeader}>
            <View style={styles.rowGap}>
              <Icon name="warning-outline" size={16} color={colors.warning} />
              <Text style={[styles.panelTitle, { color: colors.text }]}>À réapprovisionner</Text>
            </View>
            <Text style={[styles.panelMeta, { color: colors.textMuted }]}>
              {summary.lowStockItems} {summary.lowStockItems > 1 ? 'produits' : 'produit'}
            </Text>
          </View>
          <View style={styles.lowList}>
            {lowItems.map((it) => {
              const stock = Number(it.currentStock || 0);
              return (
                <View key={it.itemID} style={[styles.lowItem, { backgroundColor: colors.surfaceMuted }]}>
                  <View style={styles.flex1}>
                    <Text style={[styles.lowName, { color: colors.text }]} numberOfLines={1}>
                      {it.itemName}
                    </Text>
                    <Text style={[styles.lowSub, { color: colors.textMuted }]} numberOfLines={1}>
                      Seuil : {it.reorderLevel} · {it.unit}
                    </Text>
                  </View>
                  <Badge dot label={stock <= 0 ? 'Rupture' : `${stock} restant${stock > 1 ? 's' : ''}`} variant={stock <= 0 ? 'danger' : 'warning'} />
                </View>
              );
            })}
          </View>
        </Card>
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
              <View style={[styles.catIconWrap, { backgroundColor: colors.surfaceMuted }]}>
                <Icon name={cat.iconName || 'cube-outline'} size={18} color={colors.textSecondary} />
              </View>
              <View style={styles.catText}>
                <Text style={[styles.catCardTitle, { color: colors.text }]} numberOfLines={1}>
                  {cat.label}
                </Text>
                <Text style={[styles.catCardSub, { color: colors.textMuted }]} numberOfLines={1}>
                  {cat.totalQty} u. · {cat.items.length} {cat.items.length > 1 ? 'produits' : 'produit'}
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
          leftIcon="search-outline"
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
      renderItem={({ item }) => (
        <ProductCard item={item} onEdit={onEditItem} onDelete={onDeleteItem} onQuickStock={onQuickStock} showCategory />
      )}
      ListHeaderComponent={header}
      ListEmptyComponent={
        loading ? (
          <SkeletonList rows={4} />
        ) : hasSearchQuery ? (
          <EmptyState
            icon="search-outline"
            title="Aucun résultat"
            description={`Aucun produit ne correspond à « ${search.trim()} ».`}
          />
        ) : (
          <EmptyState
            icon="cube-outline"
            title="Aucun produit enregistré"
            description={
              canManage
                ? 'Touchez « Ajouter » pour choisir une catégorie et enregistrer vos produits.'
                : 'Aucun produit n’a encore été enregistré dans ce dépôt.'
            }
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
  flex1: { flex: 1, minWidth: 0 },
  rowGap: { flexDirection: 'row', alignItems: 'center', gap: spacing.sm },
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
  date: {
    ...typography.bodySmall,
    marginTop: 2,
    textTransform: 'capitalize',
  },

  // Indicateurs
  kpiGrid: { flexDirection: 'row', flexWrap: 'wrap', gap: spacing.md },
  kpi: {
    flexGrow: 1,
    minWidth: 0,
    borderWidth: 1,
    borderRadius: radius.lg,
    padding: spacing.lg,
  },
  kpiTop: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', gap: spacing.sm },
  kpiLabel: { ...typography.caption, ...font('600'), flex: 1 },
  kpiValue: { ...typography.title1, fontSize: 22, lineHeight: 28, ...font('700'), ...typography.tabular, marginTop: spacing.sm },
  kpiValueMobile: { fontSize: 17, lineHeight: 24 },
  kpiSub: { ...typography.caption, marginTop: 2 },

  // Graphique + dernières ventes
  duo: { gap: spacing.lg },
  duoWide: { flexDirection: 'row', alignItems: 'stretch' },
  panel: {},
  panelChart: { flex: 1.5 },
  panelSide: { flex: 1 },
  panelHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: spacing.sm,
    marginBottom: spacing.md,
  },
  panelHeaderPadded: { paddingHorizontal: spacing.lg, paddingTop: spacing.lg, marginBottom: spacing.xs },
  panelTitle: { ...typography.headline },
  panelMeta: { ...typography.caption, ...typography.tabular },
  link: { flexDirection: 'row', alignItems: 'center', gap: 2, minHeight: 32 },
  linkText: { ...typography.callout },
  emptyLine: { ...typography.bodySmall, padding: spacing.lg },
  saleRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.md,
    paddingHorizontal: spacing.lg,
    paddingVertical: spacing.md,
    minHeight: 56,
    borderTopWidth: 1,
  },
  saleName: { ...typography.callout },
  saleMeta: { ...typography.caption, marginTop: 2 },
  saleAmount: { ...typography.callout, ...font('700'), ...typography.tabular },

  // Réapprovisionnement
  lowCard: {},
  lowList: { flexDirection: 'row', flexWrap: 'wrap', gap: spacing.sm },
  lowItem: {
    flexGrow: 1,
    flexBasis: 260,
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
    borderRadius: radius.md,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    minHeight: 52,
  },
  lowName: { ...typography.callout },
  lowSub: { ...typography.caption, marginTop: 1 },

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
