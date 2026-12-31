import React, { useMemo } from 'react';
import {
  ActivityIndicator,
  Platform,
  Pressable,
  RefreshControl,
  SectionList,
  StyleSheet,
  Text,
  View,
} from 'react-native';
import { Icon } from '../components/Icon';
import { fmtFCFA, paymentLabel } from '../constants';
import { Badge, Button, EmptyState, Input, SkeletonList } from '../components';
import { font, radius, spacing, typography, useTheme } from '../theme';

const PERIODS = [
  { key: 'all', label: 'Tout' },
  { key: 'today', label: "Aujourd'hui" },
  { key: '7d', label: '7 jours' },
  { key: '30d', label: '30 jours' },
];

const dayKey = (d) => `${d.getFullYear()}-${d.getMonth()}-${d.getDate()}`;

/** « Aujourd'hui », « Hier », sinon « mardi 29 décembre ». */
function dayLabel(date) {
  const today = new Date();
  const yesterday = new Date(today.getTime() - 86400000);
  if (dayKey(date) === dayKey(today)) return "Aujourd'hui";
  if (dayKey(date) === dayKey(yesterday)) return 'Hier';
  const label = date.toLocaleDateString('fr-FR', {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
    ...(date.getFullYear() !== today.getFullYear() ? { year: 'numeric' } : null),
  });
  return label.charAt(0).toUpperCase() + label.slice(1);
}

/** Une facture : toute la ligne ouvre la facture (un seul bouton, rien d'imbriqué). */
function OrderRow({ order: o, onOpenInvoice, loading, first }) {
  const { colors } = useTheme();
  const cancelled = o.status === 'Cancelled' || o.status === 'Failed';
  const time = new Date(o.orderDate).toLocaleTimeString('fr-FR', { hour: '2-digit', minute: '2-digit' });
  const pay = paymentLabel(o.paymentMethod) || 'Espèces';
  const discount = Number(o.discount || 0);
  const canOpen = !cancelled && Boolean(onOpenInvoice);

  return (
    <Pressable
      onPress={canOpen ? () => onOpenInvoice(o.salesOrderID) : undefined}
      disabled={!canOpen || loading}
      accessibilityRole={canOpen ? 'button' : undefined}
      accessibilityLabel={`Facture FAC-${o.salesOrderID}, ${o.customerName}, ${fmtFCFA(o.totalAmount)}, ${time}, ${pay}${cancelled ? ', annulée' : ''}`}
      accessibilityHint={canOpen ? 'Ouvre la facture' : undefined}
      style={({ pressed, hovered }) => [
        styles.row,
        { borderTopColor: colors.border },
        first && styles.rowFirst,
        (hovered || pressed) && canOpen && { backgroundColor: colors.surfaceMuted },
        Platform.OS === 'web' && canOpen && { cursor: 'pointer' },
      ]}
    >
      <View style={styles.rowMain}>
        <Text style={[styles.client, { color: colors.text }]} numberOfLines={1}>
          {o.customerName}
        </Text>
        <Text style={[styles.sub, { color: colors.textMuted }]} numberOfLines={1}>
          FAC-{o.salesOrderID} · {time} · {pay}
          {o.phone ? ` · ${o.phone}` : ''}
        </Text>
        {o.notes ? (
          <Text style={[styles.note, { color: colors.textSecondary }]} numberOfLines={1}>
            Note : {o.notes}
          </Text>
        ) : null}
      </View>
      <View style={styles.rowEnd}>
        <Text
          style={[styles.amount, { color: cancelled ? colors.textMuted : colors.text }, cancelled && styles.struck]}
          numberOfLines={1}
        >
          {fmtFCFA(o.totalAmount)}
        </Text>
        {cancelled ? (
          <Badge label="Annulée" variant="danger" />
        ) : discount > 0 ? (
          <Text style={[styles.sub, { color: colors.textMuted }]}>Remise {fmtFCFA(discount)}</Text>
        ) : null}
      </View>
      {loading ? (
        <ActivityIndicator size="small" color={colors.primary} />
      ) : canOpen ? (
        <Icon name="chevron-forward" size={16} color={colors.textMuted} />
      ) : null}
    </Pressable>
  );
}

/**
 * Historique des factures du dépôt, regroupées par jour.
 * Recherche (client, téléphone, n°), période et total de la période calculé par le serveur.
 */
export function HistoryScreen({
  orders,
  query,
  onChangeQuery,
  period = 'all',
  onChangePeriod,
  summary,
  hasMore,
  loading,
  loadingMore,
  onRefresh,
  onLoadMore,
  onOpenInvoice,
  loadingInvoiceId,
}) {
  const { colors } = useTheme();
  const searching = query.trim().length > 0;
  const firstLoad = loading && orders.length === 0;

  const sections = useMemo(() => {
    const groups = [];
    const byKey = new Map();
    for (const o of orders) {
      const d = new Date(o.orderDate);
      const k = dayKey(d);
      let g = byKey.get(k);
      if (!g) {
        g = { key: k, title: dayLabel(d), total: 0, data: [] };
        byKey.set(k, g);
        groups.push(g);
      }
      g.data.push(o);
      if (o.status !== 'Cancelled' && o.status !== 'Failed') g.total += Number(o.totalAmount || 0);
    }
    // Le dernier jour chargé peut être incomplet tant qu'il reste des pages : pas de total trompeur.
    if (hasMore && groups.length) groups[groups.length - 1].partial = true;
    return groups;
  }, [orders, hasMore]);

  const header = (
    <View style={styles.header}>
      <Input
        placeholder="Client, téléphone ou n° de facture"
        value={query}
        onChangeText={onChangeQuery}
        leftIcon="search-outline"
        autoCorrect={false}
        returnKeyType="search"
        accessibilityLabel="Rechercher une facture"
        containerStyle={styles.search}
      />
      {onChangePeriod ? (
        <View
          style={[styles.segment, { backgroundColor: colors.surfaceMuted, borderColor: colors.border }]}
          accessibilityRole="tablist"
        >
          {PERIODS.map((p) => {
            const active = period === p.key;
            return (
              <Pressable
                key={p.key}
                onPress={() => onChangePeriod(p.key)}
                accessibilityRole="tab"
                accessibilityState={{ selected: active }}
                style={({ pressed }) => [
                  styles.segmentItem,
                  active && [styles.segmentActive, { backgroundColor: colors.surface, borderColor: colors.border }],
                  pressed && { opacity: 0.8 },
                  Platform.OS === 'web' && { cursor: 'pointer' },
                ]}
              >
                <Text
                  style={[styles.segmentText, { color: active ? colors.text : colors.textSecondary }, active && font('600')]}
                  numberOfLines={1}
                >
                  {p.label}
                </Text>
              </Pressable>
            );
          })}
        </View>
      ) : null}
      {summary && orders.length > 0 ? (
        <Text style={[styles.summary, { color: colors.textSecondary }]}>
          {summary.count} {summary.count > 1 ? 'factures' : 'facture'} ·{' '}
          <Text style={[styles.summaryTotal, { color: colors.text }]}>{fmtFCFA(summary.total)}</Text>
        </Text>
      ) : null}
    </View>
  );

  const periodLabel = PERIODS.find((p) => p.key === period)?.label;

  return (
    <SectionList
      sections={sections}
      keyExtractor={(item) => String(item.salesOrderID)}
      renderSectionHeader={({ section }) => (
        <View style={[styles.dayHeader, { backgroundColor: colors.bg }]} accessibilityRole="header">
          <Text style={[styles.dayTitle, { color: colors.text }]}>{section.title}</Text>
          <Text style={[styles.dayMeta, { color: colors.textMuted }]}>
            {section.data.length} {section.data.length > 1 ? 'factures' : 'facture'}
            {section.partial ? '' : ` · ${fmtFCFA(section.total)}`}
          </Text>
        </View>
      )}
      renderItem={({ item, index, section }) => (
        <View
          style={[
            styles.group,
            { backgroundColor: colors.surface, borderColor: colors.border },
            index === 0 && styles.groupTop,
            index === section.data.length - 1 && styles.groupBottom,
          ]}
        >
          <OrderRow
            order={item}
            first={index === 0}
            onOpenInvoice={onOpenInvoice}
            loading={loadingInvoiceId === item.salesOrderID}
          />
        </View>
      )}
      ListHeaderComponent={header}
      ListEmptyComponent={
        firstLoad ? (
          <SkeletonList rows={5} />
        ) : searching ? (
          <EmptyState icon="search-outline" title="Aucun résultat" description={`Aucune facture pour « ${query.trim()} ».`} />
        ) : period !== 'all' ? (
          <EmptyState
            icon="receipt-outline"
            title="Aucune facture"
            description={`Aucune vente sur la période « ${periodLabel} ».`}
            actionLabel="Voir toutes les factures"
            onAction={() => onChangePeriod?.('all')}
          />
        ) : (
          <EmptyState icon="receipt-outline" title="Aucune facture" description="Les ventes validées à la caisse apparaîtront ici." />
        )
      }
      ListFooterComponent={
        hasMore && orders.length > 0 ? (
          <Button
            title="Afficher les factures plus anciennes"
            variant="ghost"
            onPress={onLoadMore}
            loading={loadingMore}
            style={styles.moreBtn}
          />
        ) : null
      }
      refreshControl={
        <RefreshControl
          refreshing={loading && orders.length > 0}
          onRefresh={onRefresh}
          colors={[colors.primaryAction]}
          tintColor={colors.primary}
        />
      }
      stickySectionHeadersEnabled={false}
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
    width: '100%',
    maxWidth: 880,
    alignSelf: 'center',
  },
  header: { marginBottom: spacing.xs },
  search: { marginBottom: spacing.sm },
  segment: { flexDirection: 'row', borderWidth: 1, borderRadius: radius.md, padding: 3 },
  segmentItem: {
    flex: 1,
    minHeight: 40,
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: radius.sm,
    borderWidth: 1,
    borderColor: 'transparent',
    paddingHorizontal: spacing.xs,
  },
  segmentActive: {},
  segmentText: { ...typography.caption, fontSize: 13 },
  summary: { ...typography.bodySmall, marginTop: spacing.md },
  summaryTotal: { ...font('700'), ...typography.tabular },

  dayHeader: {
    flexDirection: 'row',
    alignItems: 'baseline',
    justifyContent: 'space-between',
    gap: spacing.sm,
    paddingTop: spacing.lg,
    paddingBottom: spacing.sm,
  },
  dayTitle: { ...typography.callout, ...font('600') },
  dayMeta: { ...typography.caption, ...typography.tabular },

  group: { borderLeftWidth: 1, borderRightWidth: 1, overflow: 'hidden' },
  groupTop: { borderTopWidth: 1, borderTopLeftRadius: radius.lg, borderTopRightRadius: radius.lg },
  groupBottom: { borderBottomWidth: 1, borderBottomLeftRadius: radius.lg, borderBottomRightRadius: radius.lg },

  row: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.md,
    minHeight: 64,
    paddingVertical: spacing.md,
    paddingHorizontal: spacing.md,
    borderTopWidth: 1,
  },
  rowFirst: { borderTopWidth: 0 },
  rowMain: { flex: 1, minWidth: 0, gap: 2 },
  rowEnd: { alignItems: 'flex-end', gap: 2, flexShrink: 0 },
  client: { ...typography.callout, ...font('600') },
  sub: { ...typography.caption, ...typography.tabular },
  note: { ...typography.caption },
  amount: { ...typography.callout, ...font('700'), ...typography.tabular },
  struck: { textDecorationLine: 'line-through' },
  moreBtn: { marginTop: spacing.lg },
});
