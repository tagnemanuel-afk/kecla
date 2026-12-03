import React from 'react';
import { FlatList, StyleSheet, Text, View } from 'react-native';
import { fmtFCFA } from '../constants';
import { Card, EmptyState } from '../components';
import { colors, spacing, typography } from '../theme';

/**
 * Sales invoice history screen using FlatList.
 */
export function HistoryScreen({ orders }) {
  return (
    <FlatList
      data={orders}
      keyExtractor={(item) => String(item.salesOrderID)}
      renderItem={({ item: o }) => (
        <Card style={styles.card}>
          <View style={styles.rowBetween}>
            <Text style={styles.title}>Facture #FAC-{o.salesOrderID}</Text>
            <Text style={styles.amount}>{fmtFCFA(o.totalAmount)}</Text>
          </View>
          <Text style={styles.meta}>Client : {o.customerName}</Text>
          <Text style={styles.meta}>
            {new Date(o.orderDate).toLocaleString('fr-FR')}
          </Text>
        </Card>
      )}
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
    gap: spacing.xs,
  },
  rowBetween: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  title: {
    ...typography.headline,
    color: colors.text,
  },
  amount: {
    ...typography.headline,
    color: colors.primary,
  },
  meta: {
    ...typography.caption,
    color: colors.textMuted,
  },
  separator: {
    height: spacing.md,
  },
});
