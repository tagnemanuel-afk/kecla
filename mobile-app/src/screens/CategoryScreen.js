import React, { useMemo, useState } from 'react';
import { FlatList, Platform, Pressable, RefreshControl, ScrollView, StyleSheet, Text, View, useWindowDimensions } from 'react-native';
import { Icon } from '../components/Icon';
import { fmtFCFA, getCategoryMeta } from '../constants';
import { Badge, Button, EmptyState, Input, SkeletonList } from '../components';
import { ProductCard, stockStatus } from '../components/ProductCard';
import { font, radius, spacing, typography, useTheme } from '../theme';
import { triggerSelection } from '../utils/feedback';

const TABLE_MIN = 1000;

function Chip({ label, count, active, onPress, icon, tone }) {
  const { colors } = useTheme();
  const toneColor = tone ? colors[tone] : colors.primary;
  return (
    <Pressable
      onPress={() => {
        triggerSelection();
        onPress();
      }}
      accessibilityRole="tab"
      accessibilityState={{ selected: active }}
      style={({ pressed, hovered }) => [
        styles.chip,
        {
          backgroundColor: active ? colors.text : colors.surface,
          borderColor: active ? colors.text : colors.border,
        },
        !active && hovered && { borderColor: colors.borderStrong },
        pressed && { opacity: 0.8 },
        Platform.OS === 'web' && { cursor: 'pointer' },
      ]}
    >
      {icon ? <Icon name={icon} size={14} color={active ? colors.surface : tone ? toneColor : colors.textSecondary} /> : null}
      <Text style={[styles.chipText, { color: active ? colors.surface : colors.textSecondary }]}>{label}</Text>
      {count != null ? (
        <Text style={[styles.chipCount, { color: active ? colors.surface : colors.textMuted }]}>{count}</Text>
      ) : null}
    </Pressable>
  );
}

function TableRow({ item, onEdit, onDelete, onQuickStock, first }) {
  const { colors } = useTheme();
  const meta = getCategoryMeta(item.categoryName);
  const status = stockStatus(item);
  const stock = Number(item.currentStock || 0);
  const action = (icon, label, onPress, danger) => (
    <Pressable
      onPress={onPress}
      accessibilityRole="button"
      accessibilityLabel={label}
      style={({ pressed, hovered }) => [
        styles.tIconBtn,
        { cursor: 'pointer' },
        (pressed || hovered) && { backgroundColor: danger ? colors.dangerSoft : colors.surfaceMuted },
      ]}
    >
      <Icon name={icon} size={17} color={danger ? colors.danger : colors.textSecondary} />
    </Pressable>
  );
  return (
    <Pressable
      onPress={onEdit ? () => onEdit(item) : undefined}
      disabled={!onEdit}
      accessibilityRole={onEdit ? 'button' : undefined}
      accessibilityLabel={`${item.itemName}, ${stock} en stock, ${status.label}`}
      style={({ hovered }) => [
        styles.tRow,
        { borderTopColor: colors.border },
        first && { borderTopWidth: 0 },
        hovered && onEdit && { backgroundColor: colors.surfaceMuted },
        onEdit && { cursor: 'pointer' },
      ]}
    >
      <View style={[styles.tCell, styles.cProduct]}>
        <View style={[styles.tIcon, { backgroundColor: colors.primarySoft }]}>
          <Icon name={meta.iconName || 'cube-outline'} size={16} color={colors.primary} />
        </View>
        <View style={styles.flex1}>
          <Text style={[styles.tName, { color: colors.text }]} numberOfLines={1}>
            {item.itemName}
          </Text>
          <Text style={[styles.tSub, { color: colors.textMuted }]} numberOfLines={1}>
            {item.unit}
          </Text>
        </View>
      </View>
      <Text style={[styles.tCell, styles.cCat, styles.tText, { color: colors.textSecondary }]} numberOfLines={1}>
        {meta.label}
      </Text>
      <Text style={[styles.tCell, styles.cPrice, styles.tNum, { color: colors.text }]}>{fmtFCFA(item.unitPrice)}</Text>
      <Text style={[styles.tCell, styles.cStock, styles.tNum, styles.tStock, { color: status.key === 'ok' ? colors.text : colors[status.variant] }]}>
        {stock}
      </Text>
      <View style={[styles.tCell, styles.cStatus]}>
        <Badge dot label={status.label} variant={status.variant} />
      </View>
      <View style={[styles.tCell, styles.cActions]}>
        {onQuickStock ? action('arrow-down-circle', `Entrée de stock : ${item.itemName}`, () => onQuickStock(item, 'entry')) : null}
        {onQuickStock ? action('arrow-up-circle', `Sortie de stock : ${item.itemName}`, () => onQuickStock(item, 'exit')) : null}
        {onEdit ? action('create', `Modifier ${item.itemName}`, () => onEdit(item)) : null}
        {onDelete ? action('trash-outline', `Retirer ${item.itemName}`, () => onDelete(item.itemID), true) : null}
      </View>
    </Pressable>
  );
}

/**
 * Écran Stock : tous les produits du dépôt, filtrables par catégorie, par état de stock et par nom.
 * Sur ordinateur, un tableau ; sur téléphone, des cartes.
 */
export function CategoryScreen({
  categoryStats,
  selectedCategory = 'all',
  onSelectCategory,
  items = [],
  loading,
  onAddProduct,
  onEditItem,
  onDeleteItem,
  onQuickStock,
  refreshing,
  onRefresh,
}) {
  const { colors } = useTheme();
  const { width } = useWindowDimensions();
  const asTable = width >= TABLE_MIN;
  const [query, setQuery] = useState('');
  const [statusFilter, setStatusFilter] = useState('all');

  const activeCat = categoryStats.find((c) => c.key === selectedCategory) || null;

  const inCategory = useMemo(
    () => (activeCat ? items.filter((it) => getCategoryMeta(it.categoryName).key === activeCat.key) : items),
    [items, activeCat]
  );
  const counts = useMemo(() => {
    const c = { low: 0, out: 0 };
    for (const it of inCategory) {
      const k = stockStatus(it).key;
      if (k === 'low') c.low += 1;
      if (k === 'out') c.out += 1;
    }
    return c;
  }, [inCategory]);

  const visible = useMemo(() => {
    const q = query.trim().toLowerCase();
    const rank = { out: 0, low: 1, ok: 2 };
    return inCategory
      .filter((it) => (statusFilter === 'all' ? true : stockStatus(it).key === statusFilter))
      .filter((it) => !q || `${it.itemName} ${it.unit} ${it.categoryName || ''}`.toLowerCase().includes(q))
      .sort(
        (a, b) =>
          rank[stockStatus(a).key] - rank[stockStatus(b).key] ||
          String(a.itemName).localeCompare(String(b.itemName), 'fr')
      );
  }, [inCategory, statusFilter, query]);

  const totals = useMemo(
    () => ({
      units: visible.reduce((s, it) => s + Number(it.currentStock || 0), 0),
      value: visible.reduce((s, it) => s + Number(it.currentStock || 0) * Number(it.unitPrice || 0), 0),
    }),
    [visible]
  );

  const header = (
    <View style={styles.header}>
      <View style={[styles.toolbar, !asTable && styles.toolbarStack]}>
        <Input
          containerStyle={styles.search}
          placeholder="Chercher un produit"
          leftIcon="search-outline"
          value={query}
          onChangeText={setQuery}
          returnKeyType="search"
          autoCorrect={false}
          accessibilityLabel="Chercher un produit"
        />
        {/* Sur ordinateur, « Nouveau produit » est déjà dans l'en-tête de page : ici seulement l'ajout dans la catégorie. */}
        {onAddProduct && (!asTable || activeCat) ? (
          <Button
            title={activeCat ? `Ajouter dans ${activeCat.label}` : 'Nouveau produit'}
            leftIcon={<Icon name="add" size={18} color={colors.onPrimary} />}
            onPress={() => onAddProduct(activeCat)}
            style={!asTable && styles.fullBtn}
          />
        ) : null}
      </View>

      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={styles.chipRow} accessibilityRole="tablist">
        <Chip label="Tous" count={items.length} active={!activeCat} onPress={() => onSelectCategory('all')} />
        {categoryStats.map((cat) => (
          <Chip
            key={cat.key}
            label={cat.label}
            count={cat.items.length}
            icon={cat.iconName}
            active={activeCat?.key === cat.key}
            onPress={() => onSelectCategory(cat.key)}
          />
        ))}
      </ScrollView>

      <View style={styles.subBar}>
        <View style={styles.statusRow}>
          <Chip label="Tout état" active={statusFilter === 'all'} onPress={() => setStatusFilter('all')} />
          <Chip
            label="Stock faible"
            count={counts.low}
            icon="warning-outline"
            tone="warning"
            active={statusFilter === 'low'}
            onPress={() => setStatusFilter('low')}
          />
          <Chip
            label="Rupture"
            count={counts.out}
            icon="alert-circle-outline"
            tone="danger"
            active={statusFilter === 'out'}
            onPress={() => setStatusFilter('out')}
          />
        </View>
        <Text style={[styles.totals, { color: colors.textMuted }]} accessibilityLiveRegion="polite">
          {visible.length} {visible.length > 1 ? 'produits' : 'produit'} · {totals.units} unités ·{' '}
          <Text style={[styles.totalsStrong, { color: colors.text }]}>{fmtFCFA(totals.value)}</Text>
        </Text>
      </View>

      {asTable && visible.length > 0 ? (
        <View style={[styles.tHead, { backgroundColor: colors.surfaceMuted, borderColor: colors.border }]}>
          {[
            ['Produit', styles.cProduct],
            ['Catégorie', styles.cCat],
            ['Prix', styles.cPrice, true],
            ['Stock', styles.cStock, true],
            ['État', styles.cStatus],
            ['', styles.cActions],
          ].map(([label, st, right]) => (
            <Text key={label || 'actions'} style={[styles.tCell, st, styles.tHeadText, right && styles.right, { color: colors.textMuted }]}>
              {label}
            </Text>
          ))}
        </View>
      ) : null}
    </View>
  );

  const empty = loading ? (
    <SkeletonList rows={5} />
  ) : items.length === 0 ? (
    <EmptyState
      icon="cube-outline"
      title="Aucun produit enregistré"
      description={onAddProduct ? 'Ajoutez votre premier produit pour suivre son stock.' : 'Aucun produit n’a encore été enregistré dans ce dépôt.'}
      actionLabel={onAddProduct ? 'Nouveau produit' : undefined}
      onAction={onAddProduct ? () => onAddProduct(null) : undefined}
    />
  ) : (
    <EmptyState
      icon="search-outline"
      title="Aucun produit ne correspond"
      description="Changez la recherche ou les filtres."
      actionLabel="Effacer les filtres"
      onAction={() => {
        setQuery('');
        setStatusFilter('all');
        onSelectCategory('all');
      }}
    />
  );

  return (
    <FlatList
      key={asTable ? 'table' : 'cards'}
      data={visible}
      keyExtractor={(item) => String(item.itemID)}
      renderItem={({ item, index }) =>
        asTable ? (
          <View
            style={[
              styles.tBodyCell,
              { backgroundColor: colors.surface, borderColor: colors.border },
              index === visible.length - 1 && styles.tLast,
            ]}
          >
            <TableRow item={item} first={index === 0} onEdit={onEditItem} onDelete={onDeleteItem} onQuickStock={onQuickStock} />
          </View>
        ) : (
          <ProductCard item={item} onEdit={onEditItem} onDelete={onDeleteItem} onQuickStock={onQuickStock} showCategory={!activeCat} />
        )
      }
      ListHeaderComponent={header}
      ListEmptyComponent={empty}
      refreshControl={
        onRefresh ? (
          <RefreshControl refreshing={Boolean(refreshing)} onRefresh={onRefresh} colors={[colors.primaryAction]} tintColor={colors.primary} />
        ) : undefined
      }
      ItemSeparatorComponent={asTable ? null : Separator}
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
  right: { textAlign: 'right' },
  listContent: { padding: spacing.lg, paddingBottom: spacing['3xl'] },
  header: { gap: spacing.md, marginBottom: spacing.md },
  toolbar: { flexDirection: 'row', alignItems: 'center', gap: spacing.md },
  toolbarStack: { flexDirection: 'column', alignItems: 'stretch', gap: spacing.sm },
  search: { flex: 1, marginBottom: 0 },
  fullBtn: { alignSelf: 'stretch' },
  chipRow: { gap: spacing.sm, paddingVertical: 2 },
  chip: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    minHeight: 36,
    paddingHorizontal: spacing.md,
    borderRadius: radius.full,
    borderWidth: 1,
  },
  chipText: { ...typography.caption, ...font('600') },
  chipCount: { ...typography.caption, ...typography.tabular },
  subBar: { flexDirection: 'row', flexWrap: 'wrap', alignItems: 'center', justifyContent: 'space-between', gap: spacing.sm },
  statusRow: { flexDirection: 'row', flexWrap: 'wrap', gap: spacing.sm },
  totals: { ...typography.caption, ...typography.tabular },
  totalsStrong: { ...font('700') },
  separator: { height: spacing.md },

  // Tableau (ordinateur)
  tHead: {
    flexDirection: 'row',
    alignItems: 'center',
    borderWidth: 1,
    borderTopLeftRadius: radius.lg,
    borderTopRightRadius: radius.lg,
    paddingHorizontal: spacing.lg,
    paddingVertical: spacing.sm,
    marginBottom: -spacing.md,
  },
  tHeadText: { ...typography.caption, ...font('600'), textTransform: 'uppercase', letterSpacing: 0.4, fontSize: 11 },
  tBodyCell: { borderLeftWidth: 1, borderRightWidth: 1 },
  tLast: { borderBottomWidth: 1, borderBottomLeftRadius: radius.lg, borderBottomRightRadius: radius.lg, overflow: 'hidden' },
  tRow: { flexDirection: 'row', alignItems: 'center', minHeight: 60, paddingHorizontal: spacing.lg, borderTopWidth: 1 },
  tCell: { paddingRight: spacing.md },
  cProduct: { flex: 3, flexDirection: 'row', alignItems: 'center', gap: spacing.md, minWidth: 0 },
  cCat: { flex: 1.6 },
  cPrice: { flex: 1.3 },
  cStock: { flex: 0.8 },
  cStatus: { flex: 1.3, alignItems: 'flex-start' },
  cActions: { flex: 1.8, flexDirection: 'row', justifyContent: 'flex-end', paddingRight: 0 },
  tIcon: { width: 32, height: 32, borderRadius: radius.md, alignItems: 'center', justifyContent: 'center' },
  tName: { ...typography.callout },
  tSub: { ...typography.caption },
  tText: { ...typography.bodySmall },
  tNum: { ...typography.callout, ...typography.tabular, textAlign: 'right' },
  tStock: { ...font('700') },
  tIconBtn: { width: 40, height: 40, borderRadius: radius.md, alignItems: 'center', justifyContent: 'center' },
});
