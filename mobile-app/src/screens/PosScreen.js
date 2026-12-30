import React, { useMemo, useState } from 'react';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { fmtFCFA, getCategoryMeta } from '../constants';
import { Button, Card, ChoiceChips, Input } from '../components';
import { radius, spacing, typography, useTheme } from '../theme';
import { triggerSelection } from '../utils/feedback';
import { keepDigits, parseAmount } from '../utils/number';

/**
 * Caisse : panier et facture.
 */
export function PosScreen({
  clientName,
  setClientName,
  clientPhone = '',
  setClientPhone,
  discount = '',
  setDiscount,
  notes = '',
  setNotes,
  items,
  cart,
  cartTotal,
  lastInvoice,
  submittingInvoice = false,
  saleLocations = [],
  saleLocationID = null,
  onChangeSaleLocation,
  onAddToCart,
  onUpdateCartQty,
  onSubmitInvoice,
  onOpenInvoice,
}) {
  const { colors } = useTheme();
  const [posSearch, setPosSearch] = useState('');

  const filteredPosItems = useMemo(() => {
    const q = posSearch.trim().toLowerCase();
    if (!q) return items;
    return items.filter((it) =>
      `${it.itemName} ${it.unit || ''} ${it.categoryName || ''}`
        .toLowerCase()
        .includes(q)
    );
  }, [items, posSearch]);

  const discountValue = discount.trim() ? parseAmount(discount) : 0;
  const discountInvalid = Number.isNaN(discountValue) || discountValue > cartTotal;
  const totalToPay = Math.max(0, cartTotal - (Number.isNaN(discountValue) ? 0 : discountValue));

  return (
    <ScrollView
      contentContainerStyle={styles.root}
      keyboardShouldPersistTaps="handled"
      showsVerticalScrollIndicator={false}
    >
      <Card>
        <Text style={[styles.sectionTitle, { color: colors.text }]}>Nouvelle vente</Text>
        {saleLocations.length > 1 && onChangeSaleLocation ? (
          <ChoiceChips
            label="Vendre depuis le dépôt"
            options={saleLocations.map((l) => ({ key: l.locationID, label: l.locationName }))}
            value={saleLocationID}
            onChange={onChangeSaleLocation}
          />
        ) : null}
        <Input
          label="Client"
          placeholder="Nom du client ou du snack"
          value={clientName}
          onChangeText={setClientName}
        />
        {setClientPhone ? (
          <Input
            label="Téléphone (facultatif)"
            placeholder="Ex : 6 90 00 00 00"
            value={clientPhone}
            onChangeText={setClientPhone}
            keyboardType="phone-pad"
          />
        ) : null}
        <Input
          label="Ajouter des boissons"
          placeholder="Chercher une boisson"
          value={posSearch}
          onChangeText={setPosSearch}
        />
        {filteredPosItems.length === 0 ? (
          <Text style={[styles.mutedText, { color: colors.textMuted }]}>
            {items.length === 0
              ? 'Aucun produit pour le moment.'
              : 'Aucune boisson ne correspond.'}
          </Text>
        ) : (
          <View style={styles.chipWrap}>
            {filteredPosItems.map((it) => {
              const meta = getCategoryMeta(it.categoryName);
              const outOfStock = Number(it.currentStock || 0) <= 0;
              return (
                <Pressable
                  key={it.itemID}
                  disabled={outOfStock}
                  accessibilityState={{ disabled: outOfStock }}
                  onPress={() => {
                    triggerSelection();
                    onAddToCart(it);
                  }}
                  accessibilityRole="button"
                  accessibilityLabel={`Ajouter ${it.itemName} ${it.unit} au panier`}
                  style={({ pressed }) => [
                    styles.chipBtn,
                    {
                      borderColor: colors.border,
                      backgroundColor: colors.surfaceMuted,
                    },
                    pressed && { opacity: 0.75 },
                    outOfStock && { opacity: 0.45 },
                  ]}
                >
                  <View style={styles.chipTitleRow}>
                    <Ionicons name={meta.iconName || 'cube-outline'} size={14} color={colors.primary} />
                    <Text style={[styles.chipTitle, { color: colors.text }]}>{it.itemName}</Text>
                  </View>
                  <Text style={[styles.chipSub, { color: outOfStock ? colors.danger : colors.textMuted }]}>
                    {fmtFCFA(it.unitPrice)} • {it.unit} • {outOfStock ? 'Rupture' : `${it.currentStock} en stock`}
                  </Text>
                </Pressable>
              );
            })}
          </View>
        )}
      </Card>

      <Card>
        <Text style={[styles.sectionTitle, { color: colors.text }]}>
          Panier ({cart.length})
        </Text>
        {cart.map((c) => (
          <View key={c.itemID} style={[styles.cartRow, { borderColor: colors.border }]}>
            <View style={styles.flex1}>
              <Text style={[styles.cartItemName, { color: colors.text }]}>{c.itemName}</Text>
              <Text style={[styles.cartItemMeta, { color: colors.textMuted }]}>
                {fmtFCFA(c.unitPrice)} × {c.quantity}
              </Text>
            </View>
            <View style={styles.qtyControls}>
              <Pressable
                onPress={() => {
                  triggerSelection();
                  onUpdateCartQty(c.itemID, -1);
                }}
                accessibilityRole="button"
                accessibilityLabel={`Diminuer la quantité de ${c.itemName}`}
                style={({ pressed }) => [
                  styles.qtyBtn,
                  { borderColor: colors.borderStrong, backgroundColor: colors.bg },
                  pressed && { opacity: 0.7 },
                ]}
              >
                <Ionicons name="remove" size={18} color={colors.text} />
              </Pressable>
              <Text style={[styles.qtyVal, { color: colors.text }]}>{c.quantity}</Text>
              <Pressable
                onPress={() => {
                  triggerSelection();
                  onUpdateCartQty(c.itemID, 1);
                }}
                accessibilityRole="button"
                accessibilityLabel={`Augmenter la quantité de ${c.itemName}`}
                style={({ pressed }) => [
                  styles.qtyBtn,
                  { borderColor: colors.borderStrong, backgroundColor: colors.bg },
                  pressed && { opacity: 0.7 },
                ]}
              >
                <Ionicons name="add" size={18} color={colors.text} />
              </Pressable>
            </View>
          </View>
        ))}

        {setDiscount ? (
          <Input
            label="Remise en FCFA (facultatif)"
            placeholder="0"
            value={discount}
            onChangeText={(v) => setDiscount(keepDigits(v))}
            keyboardType="number-pad"
            error={
              discountInvalid && discount.trim()
                ? Number.isNaN(discountValue)
                  ? 'Montant invalide.'
                  : 'La remise ne peut pas dépasser le sous-total.'
                : undefined
            }
            containerStyle={styles.extraField}
          />
        ) : null}
        {setNotes ? (
          <Input
            label="Note sur la facture (facultatif)"
            placeholder="Ex : livraison demain, 2 casiers consignés"
            value={notes}
            onChangeText={setNotes}
            multiline
            maxLength={500}
            inputStyle={styles.notesInput}
          />
        ) : null}

        {discountValue > 0 && !discountInvalid ? (
          <>
            <View style={styles.subRow}>
              <Text style={[styles.subLabel, { color: colors.textSecondary }]}>Sous-total</Text>
              <Text style={[styles.subLabel, { color: colors.textSecondary }]}>{fmtFCFA(cartTotal)}</Text>
            </View>
            <View style={styles.subRow}>
              <Text style={[styles.subLabel, { color: colors.danger }]}>Remise</Text>
              <Text style={[styles.subLabel, { color: colors.danger }]}>- {fmtFCFA(discountValue)}</Text>
            </View>
          </>
        ) : null}
        <View style={styles.totalRow}>
          <Text style={[styles.totalLabel, { color: colors.text }]}>Total à payer</Text>
          <Text style={[styles.totalAmount, { color: colors.accent }]}>
            {fmtFCFA(totalToPay)}
          </Text>
        </View>

        <Button
          title="Encaisser"
          onPress={onSubmitInvoice}
          disabled={discountInvalid && Boolean(discount.trim())}
          loading={submittingInvoice}
          variant="accent"
          size="lg"
          style={styles.submitBtn}
        />
      </Card>

      {lastInvoice && (
        <Card style={[styles.invoiceCard, { borderColor: colors.primary }]}>
          <Text style={[styles.invoiceBrand, { color: colors.text }]}>
            {lastInvoice.locationName || 'Dépôt de boissons'}
          </Text>
          {lastInvoice.locationAddress ? (
            <Text style={[styles.invoiceSub, { color: colors.textMuted }]}>{lastInvoice.locationAddress}</Text>
          ) : null}
          <Text style={[styles.invoiceId, { color: colors.text }]}>
            FACTURE #FAC-{lastInvoice.salesOrderID}
          </Text>
          <Text style={[styles.invoiceClient, { color: colors.text }]}>
            Client : {lastInvoice.customerName}
          </Text>
          <Text style={[styles.invoiceDate, { color: colors.textMuted }]}>
            {lastInvoice.orderDate
              ? new Date(lastInvoice.orderDate).toLocaleString('fr-FR')
              : lastInvoice.date}
          </Text>
          {lastInvoice.items.map((it) => (
            <View key={it.itemID} style={styles.rowBetween}>
              <Text style={[styles.bodyText, { color: colors.text }]}>
                {it.itemName} (×{it.quantity})
              </Text>
              <Text style={[styles.bodyText, { color: colors.text }]}>
                {fmtFCFA(it.quantity * it.unitPrice)}
              </Text>
            </View>
          ))}
          {Number(lastInvoice.discount || 0) > 0 ? (
            <View style={styles.rowBetween}>
              <Text style={[styles.bodyText, { color: colors.danger }]}>Remise</Text>
              <Text style={[styles.bodyText, { color: colors.danger }]}>- {fmtFCFA(lastInvoice.discount)}</Text>
            </View>
          ) : null}
          {lastInvoice.notes ? (
            <Text style={[styles.invoiceDate, { color: colors.textSecondary, marginTop: spacing.xs }]}>
              Notes : {lastInvoice.notes}
            </Text>
          ) : null}
          <View style={[styles.invoiceTotalRow, { borderColor: colors.border }]}>
            <Text style={[styles.invoiceTotalLabel, { color: colors.text }]}>Total payé</Text>
            <Text style={[styles.invoiceTotalVal, { color: colors.accent }]}>
              {fmtFCFA(lastInvoice.totalAmount)}
            </Text>
          </View>
          {onOpenInvoice ? (
            <Button
              title="Voir la facture"
              onPress={() => onOpenInvoice(lastInvoice)}
              variant="primary"
              size="md"
              leftIcon={<Ionicons name="document-text-outline" size={16} color={colors.onPrimary} />}
              style={{ marginTop: spacing.md }}
            />
          ) : null}
        </Card>
      )}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  extraField: {
    marginTop: spacing.md,
  },
  notesInput: {
    minHeight: 64,
    textAlignVertical: 'top',
  },
  subRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    marginBottom: spacing.xs,
  },
  subLabel: {
    ...typography.body,
    ...typography.tabular,
  },
  root: {
    padding: spacing.lg,
    paddingBottom: spacing['3xl'],
    gap: spacing.md,
  },
  sectionTitle: {
    ...typography.headline,
    marginBottom: spacing.md,
  },
  mutedText: {
    ...typography.callout,
    fontWeight: '400',
  },
  chipWrap: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.sm,
  },
  chipBtn: {
    minHeight: 52,
    justifyContent: 'center',
    borderWidth: 1,
    borderRadius: radius.lg,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
  },
  chipTitleRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.xs,
  },
  chipTitle: {
    ...typography.callout,
  },
  chipSub: {
    ...typography.caption,
  },
  cartRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingVertical: spacing.sm,
    borderBottomWidth: 1,
  },
  flex1: {
    flex: 1,
  },
  cartItemName: {
    ...typography.body,
    fontWeight: '600',
  },
  cartItemMeta: {
    ...typography.caption,
  },
  qtyControls: {
    flexDirection: 'row',
    gap: spacing.sm,
    alignItems: 'center',
  },
  qtyBtn: {
    width: 40,
    height: 40,
    borderWidth: 1,
    borderRadius: radius.sm,
    alignItems: 'center',
    justifyContent: 'center',
  },
  qtyVal: {
    ...typography.headline,
    ...typography.tabular,
    minWidth: 24,
    textAlign: 'center',
  },
  totalRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginTop: spacing.md,
  },
  totalLabel: {
    ...typography.headline,
  },
  totalAmount: {
    ...typography.heroTotal,
  },
  submitBtn: {
    marginTop: spacing.md,
  },
  invoiceCard: {
    borderWidth: 2,
  },
  invoiceBrand: {
    textAlign: 'center',
    ...typography.headline,
  },
  invoiceSub: {
    textAlign: 'center',
    ...typography.caption,
  },
  invoiceId: {
    marginTop: spacing.sm,
    ...typography.body,
    fontWeight: '700',
  },
  invoiceClient: {
    ...typography.body,
  },
  invoiceDate: {
    ...typography.caption,
    marginBottom: spacing.sm,
  },
  rowBetween: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  bodyText: {
    ...typography.body,
  },
  invoiceTotalRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginTop: spacing.sm,
    paddingTop: spacing.sm,
    borderTopWidth: 1,
  },
  invoiceTotalLabel: {
    ...typography.body,
    fontWeight: '700',
  },
  invoiceTotalVal: {
    ...typography.body,
    fontWeight: '700',
    ...typography.tabular,
  },
});
