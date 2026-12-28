import React from 'react';
import { ActivityIndicator, FlatList, RefreshControl, StyleSheet, Text, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { fmtFCFA } from '../constants';
import { Badge, Button, Card, EmptyState, Input } from '../components';
import { spacing, typography, useTheme } from '../theme';

function OrderCard({ order: o, onOpenInvoice, loadingInvoiceId, showLocation }) {
  const { colors } = useTheme();
  const isCancelled = o.status === 'Cancelled' || o.status === 'Failed';
  const rawStatus = o.paymentStatus || o.status || 'Paid';
  const statusLabel = rawStatus === 'Paid' || rawStatus === 'Completed' ? 'Payée' : rawStatus;
  const discount = Number(o.discount || 0);

  return (
    <Card style={styles.card}>
      <View style={styles.rowBetween}>
        <Text style={[styles.title, { color: colors.text }]}>FAC-{o.salesOrderID}</Text>
        <Text style={[styles.amount, { color: colors.accent }]}>{fmtFCFA(o.totalAmount)}</Text>
      </View>
      <View style={styles.rowBetween}>
        <View style={styles.flex}>
          <Text style={[styles.meta, { color: colors.textSecondary }]} numberOfLines={1}>
            {o.customerName}
            {o.phone ? ` • ${o.phone}` : ''}
          </Text>
          <Text style={[styles.meta, { color: colors.textMuted }]}>
            {new Date(o.orderDate).toLocaleString('fr-FR', { dateStyle: 'short', timeStyle: 'short' })}
            {discount > 0 ? ` • remise ${fmtFCFA(discount)}` : ''}
          </Text>
          {showLocation && o.locationName ? (
            <Text style={[styles.meta, { color: colors.textMuted }]} numberOfLines={1}>
              {o.locationName}
            </Text>
          ) : null}
        </View>
        <Badge label={statusLabel} variant={isCancelled ? 'danger' : 'success'} />
      </View>
      {o.notes ? (
        <Text style={[styles.notes, { color: colors.textSecondary }]} numberOfLines={2}>
          « {o.notes} »
        </Text>
      ) : null}
      {!isCancelled && onOpenInvoice ? (
        <Button
          title="Voir la facture"
          onPress={() => onOpenInvoice(o.salesOrderID)}
          loading={loadingInvoiceId === o.salesOrderID}
          variant="secondary"
          leftIcon={<Ionicons name="document-text-outline" size={16} color={colors.primary} />}
          style={styles.invoiceBtn}
        />
      ) : null}
    </Card>
  );
}

/**
 * Historique des factures : recherche, actualisation et chargement progressif.
 */
export function HistoryScreen({
  orders,
  query,
  onChangeQuery,
  hasMore,
  loading,
  loadingMore,
  onRefresh,
  onLoadMore,
  onOpenInvoice,
  loadingInvoiceId,
  showLocation = false,
}) {
  const { colors } = useTheme();
  const searching = query.trim().length > 0;

  const header = (
    <Input
      containerStyle={styles.search}
      placeholder="Rechercher : client, téléphone ou n° (FAC-12)"
      value={query}
      onChangeText={onChangeQuery}
      autoCorrect={false}
      returnKeyType="search"
    />
  );

  return (
    <FlatList
      data={orders}
      keyExtractor={(item) => String(item.salesOrderID)}
      renderItem={({ item }) => (
        <OrderCard order={item} onOpenInvoice={onOpenInvoice} loadingInvoiceId={loadingInvoiceId} showLocation={showLocation} />
      )}
      ListHeaderComponent={header}
      ListEmptyComponent={
        loading ? (
          <ActivityIndicator size="large" color={colors.primary} style={styles.loader} />
        ) : searching ? (
          <EmptyState icon="search-outline" title="Aucun résultat" description={`Aucune facture pour « ${query.trim()} ».`} />
        ) : (
          <EmptyState icon="receipt-outline" title="Aucune facture" description="Les factures de la caisse apparaîtront ici." />
        )
      }
      ListFooterComponent={
        hasMore && orders.length > 0 ? (
          <Button
            title="Afficher plus"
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
  search: {
    marginBottom: spacing.md,
  },
  loader: {
    marginTop: spacing['2xl'],
  },
  card: {
    gap: spacing.xs + 2,
  },
  rowBetween: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    gap: spacing.sm,
  },
  flex: { flex: 1, minWidth: 0 },
  title: {
    ...typography.headline,
    ...typography.tabular,
  },
  amount: {
    ...typography.headline,
    ...typography.tabular,
  },
  meta: {
    ...typography.caption,
  },
  notes: {
    ...typography.caption,
    fontStyle: 'italic',
  },
  invoiceBtn: {
    marginTop: spacing.xs,
    minHeight: 40,
  },
  moreBtn: {
    marginTop: spacing.md,
  },
  separator: {
    height: spacing.md,
  },
});
