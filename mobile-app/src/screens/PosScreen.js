import React from 'react';
import { ScrollView, StyleSheet, Text, TouchableOpacity, View } from 'react-native';
import { fmtFCFA, getCategoryMeta } from '../constants';
import { Button, Card, Input } from '../components';
import { colors, radius, spacing, typography } from '../theme';

/**
 * Point-of-Sale & Invoice generation screen.
 */
export function PosScreen({
  clientName,
  setClientName,
  items,
  cart,
  cartTotal,
  lastInvoice,
  submittingInvoice = false,
  onAddToCart,
  onUpdateCartQty,
  onSubmitInvoice,
}) {
  return (
    <ScrollView
      contentContainerStyle={styles.root}
      keyboardShouldPersistTaps="handled"
      showsVerticalScrollIndicator={false}
    >
      <Card>
        <Text style={styles.sectionTitle}>Nouvelle Facture Client</Text>
        <Input
          label="Nom du Client"
          placeholder="Ex: Snack Jouvence, M. Kamga..."
          value={clientName}
          onChangeText={setClientName}
        />
        <Text style={styles.label}>Cliquez sur les boissons à ajouter :</Text>
        {items.length === 0 ? (
          <Text style={styles.mutedText}>Aucun produit enregistré pour le moment.</Text>
        ) : (
          <View style={styles.chipWrap}>
            {items.map((it) => (
              <TouchableOpacity
                key={it.itemID}
                onPress={() => onAddToCart(it)}
                style={styles.chipBtn}
              >
                <Text style={styles.chipTitle}>
                  {getCategoryMeta(it.categoryName).icon} {it.itemName}
                </Text>
                <Text style={styles.chipSub}>
                  {fmtFCFA(it.unitPrice)} • {it.unit}
                </Text>
              </TouchableOpacity>
            ))}
          </View>
        )}
      </Card>

      <Card>
        <Text style={styles.sectionTitle}>Panier ({cart.length})</Text>
        {cart.map((c) => (
          <View key={c.itemID} style={styles.cartRow}>
            <View style={styles.flex1}>
              <Text style={styles.cartItemName}>{c.itemName}</Text>
              <Text style={styles.cartItemMeta}>
                {fmtFCFA(c.unitPrice)} × {c.quantity}
              </Text>
            </View>
            <View style={styles.qtyControls}>
              <TouchableOpacity
                onPress={() => onUpdateCartQty(c.itemID, -1)}
                style={styles.qtyBtn}
              >
                <Text style={styles.qtyBtnText}>-</Text>
              </TouchableOpacity>
              <Text style={styles.qtyVal}>{c.quantity}</Text>
              <TouchableOpacity
                onPress={() => onUpdateCartQty(c.itemID, 1)}
                style={styles.qtyBtn}
              >
                <Text style={styles.qtyBtnText}>+</Text>
              </TouchableOpacity>
            </View>
          </View>
        ))}

        <View style={styles.totalRow}>
          <Text style={styles.totalLabel}>TOTAL :</Text>
          <Text style={styles.totalAmount}>{fmtFCFA(cartTotal)}</Text>
        </View>

        <Button
          title="Valider & Générer Facture"
          onPress={onSubmitInvoice}
          loading={submittingInvoice}
          size="lg"
          style={styles.submitBtn}
        />
      </Card>

      {lastInvoice && (
        <Card style={styles.invoiceCard}>
          <Text style={styles.invoiceBrand}>KECLASARL</Text>
          <Text style={styles.invoiceSub}>
            Dépôt de Boissons • Yaoundé, Jouvence
          </Text>
          <Text style={styles.invoiceId}>
            FACTURE #FAC-{lastInvoice.salesOrderID}
          </Text>
          <Text style={styles.invoiceClient}>Client : {lastInvoice.customerName}</Text>
          <Text style={styles.invoiceDate}>{lastInvoice.date}</Text>
          {lastInvoice.items.map((it) => (
            <View key={it.itemID} style={styles.rowBetween}>
              <Text style={styles.bodyText}>
                {it.itemName} (×{it.quantity})
              </Text>
              <Text style={styles.bodyText}>
                {fmtFCFA(it.quantity * it.unitPrice)}
              </Text>
            </View>
          ))}
          <View style={styles.invoiceTotalRow}>
            <Text style={styles.invoiceTotalLabel}>TOTAL PAYÉ :</Text>
            <Text style={styles.invoiceTotalVal}>
              {fmtFCFA(lastInvoice.totalAmount)}
            </Text>
          </View>
        </Card>
      )}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  root: {
    padding: spacing.lg,
    paddingBottom: spacing['3xl'],
    gap: spacing.md,
  },
  sectionTitle: {
    ...typography.headline,
    color: colors.text,
    marginBottom: spacing.md,
  },
  label: {
    ...typography.caption,
    fontWeight: '600',
    color: colors.text,
    marginBottom: spacing.xs,
  },
  mutedText: {
    ...typography.callout,
    fontWeight: '400',
    color: colors.textMuted,
  },
  chipWrap: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.sm,
  },
  chipBtn: {
    borderWidth: 1,
    borderColor: colors.border,
    borderRadius: radius.sm,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    backgroundColor: colors.bg,
  },
  chipTitle: {
    ...typography.caption,
    fontWeight: '700',
    color: colors.text,
  },
  chipSub: {
    ...typography.caption,
    color: colors.primary,
  },
  cartRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingVertical: spacing.sm,
    borderBottomWidth: 1,
    borderColor: colors.border,
  },
  flex1: {
    flex: 1,
  },
  cartItemName: {
    ...typography.body,
    fontWeight: '600',
    color: colors.text,
  },
  cartItemMeta: {
    ...typography.caption,
    color: colors.textMuted,
  },
  qtyControls: {
    flexDirection: 'row',
    gap: spacing.sm,
    alignItems: 'center',
  },
  qtyBtn: {
    borderWidth: 1,
    borderColor: colors.border,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.xs + 2,
    borderRadius: radius.sm,
  },
  qtyBtnText: {
    ...typography.callout,
    color: colors.text,
  },
  qtyVal: {
    ...typography.headline,
    color: colors.text,
  },
  totalRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginTop: spacing.md,
  },
  totalLabel: {
    ...typography.headline,
    color: colors.text,
  },
  totalAmount: {
    ...typography.title2,
    color: colors.primary,
  },
  submitBtn: {
    marginTop: spacing.md,
  },
  invoiceCard: {
    borderColor: colors.primary,
    borderWidth: 2,
  },
  invoiceBrand: {
    textAlign: 'center',
    ...typography.headline,
    color: colors.text,
  },
  invoiceSub: {
    textAlign: 'center',
    ...typography.caption,
    color: colors.textMuted,
  },
  invoiceId: {
    marginTop: spacing.sm,
    ...typography.body,
    fontWeight: '700',
    color: colors.text,
  },
  invoiceClient: {
    ...typography.body,
    color: colors.text,
  },
  invoiceDate: {
    ...typography.caption,
    color: colors.textMuted,
    marginBottom: spacing.sm,
  },
  rowBetween: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  bodyText: {
    ...typography.body,
    color: colors.text,
  },
  invoiceTotalRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginTop: spacing.sm,
    paddingTop: spacing.sm,
    borderTopWidth: 1,
    borderColor: colors.border,
  },
  invoiceTotalLabel: {
    ...typography.body,
    fontWeight: '700',
    color: colors.text,
  },
  invoiceTotalVal: {
    ...typography.body,
    fontWeight: '700',
    color: colors.primary,
  },
});
