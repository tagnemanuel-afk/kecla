import React from 'react';
import { FlatList, StyleSheet, Text, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { fmtFCFA } from '../constants';
import { Badge, Button, Card, EmptyState } from '../components';
import { spacing, typography, useTheme } from '../theme';

/**
 * Theme-aware sales invoice history screen using FlatList with PDF invoice retrieval.
 */
export function HistoryScreen({ orders, onOpenInvoice, loadingInvoiceId }) {
  const { colors } = useTheme();

  return (
    <FlatList
      data={orders}
      keyExtractor={(item) => String(item.salesOrderID)}
      renderItem={({ item: o }) => {
        const isCancelled =
          o.status === 'Cancelled' || o.status === 'Failed';
        const rawStatus = o.paymentStatus || o.status || 'Paid';
        const statusLabel =
          rawStatus === 'Paid' || rawStatus === 'Completed' ? 'Payée' : rawStatus;

        return (
          <Card style={styles.card}>
            <View style={styles.rowBetween}>
              <Text style={[styles.title, { color: colors.text }]}>
                Facture #FAC-{o.salesOrderID}
              </Text>
              <Text style={[styles.amount, { color: colors.accent }]}>
                {fmtFCFA(o.totalAmount)}
              </Text>
            </View>
            <View style={styles.rowBetween}>
              <View style={{ flex: 1 }}>
                <Text style={[styles.meta, { color: colors.textMuted }]}>
                  Client : {o.customerName}
                </Text>
                <Text style={[styles.meta, { color: colors.textMuted }]}>
                  {new Date(o.orderDate).toLocaleString('fr-FR')}
                </Text>
              </View>
              <Badge
                label={statusLabel}
                variant={isCancelled ? 'danger' : 'success'}
              />
            </View>
            {!isCancelled && onOpenInvoice ? (
              <Button
                title="Facture / PDF"
                onPress={() => onOpenInvoice(o.salesOrderID)}
                loading={loadingInvoiceId === o.salesOrderID}
                variant="secondary"
                size="md"
                leftIcon={
                  <Ionicons
                    name="document-text-outline"
                    size={16}
                    color={colors.primary}
                  />
                }
                style={styles.invoiceBtn}
              />
            ) : null}
          </Card>
        );
      }}
      ListEmptyComponent={
        <EmptyState
          icon="receipt-outline"
          title="Aucune facture"
          description="Aucune facture enregistrée."
        />
      }
      ItemSeparatorComponent={() => <View style={styles.separator} />}
      contentContainerStyle={styles.listContent}
      showsVerticalScrollIndicator={false}
    />
  );
}

const styles = StyleSheet.create({
  listContent: {
    padding: spacing.lg,
    paddingBottom: spacing['3xl'],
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
  invoiceBtn: {
    marginTop: spacing.xs,
    minHeight: 40,
  },
  separator: {
    height: spacing.md,
  },
});
