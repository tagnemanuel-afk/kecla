import React, { useMemo, useState } from 'react';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { fmtFCFA, getCategoryMeta } from '../constants';
import { Button, Card, Input } from '../components';
import { radius, spacing, typography, useTheme } from '../theme';
import { triggerSelection } from '../utils/feedback';

/**
 * Theme-aware Point-of-Sale & Invoice generation screen.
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

  return (
    <ScrollView
      contentContainerStyle={styles.root}
      keyboardShouldPersistTaps="handled"
      showsVerticalScrollIndicator={false}
    >
      <Card>
        <Text style={[styles.sectionTitle, { color: colors.text }]}>Nouvelle Facture Client</Text>
        <Input
          label="Nom du Client"
          placeholder="Ex: Snack Jouvence, M. Kamga..."
          value={clientName}
          onChangeText={setClientName}
        />
        <Input
          label="Sélection rapide (rechercher ou cliquer)"
          placeholder="Filtrer par marque, format (33cl, 65cl, Casier...)"
          value={posSearch}
          onChangeText={setPosSearch}
        />
        {filteredPosItems.length === 0 ? (
          <Text style={[styles.mutedText, { color: colors.textMuted }]}>
            {items.length === 0
              ? 'Aucun produit enregistré pour le moment.'
              : 'Aucun produit ne correspond à votre filtre.'}
          </Text>
        ) : (
          <View style={styles.chipWrap}>
            {filteredPosItems.map((it) => {
              const meta = getCategoryMeta(it.categoryName);
              return (
                <Pressable
                  key={it.itemID}
                  onPress={() => {
                    triggerSelection();
                    onAddToCart(it);
                  }}
                  accessibilityRole="button"
                  accessibilityLabel={`Ajouter ${it.itemName} ${it.unit} au panier`}
                  style={({ pressed }) => [
                    styles.chipBtn,
                    {
                      borderColor: colors.borderStrong,
                      backgroundColor: colors.bg,
                    },
                    pressed && { opacity: 0.75 },
                  ]}
                >
                  <View style={styles.chipTitleRow}>
                    <Ionicons name={meta.iconName || 'cube-outline'} size={14} color={colors.primary} />
                    <Text style={[styles.chipTitle, { color: colors.text }]}>{it.itemName}</Text>
                  </View>
                  <Text style={[styles.chipSub, { color: colors.primary }]}>
                    {fmtFCFA(it.unitPrice)} • {it.unit} • Stock: {it.currentStock}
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

        <View style={styles.totalRow}>
          <Text style={[styles.totalLabel, { color: colors.text }]}>TOTAL :</Text>
          <Text style={[styles.totalAmount, { color: colors.accent }]}>
            {fmtFCFA(cartTotal)}
          </Text>
        </View>

        <Button
          title="Valider & Générer Facture"
          onPress={onSubmitInvoice}
          loading={submittingInvoice}
          variant="accent"
          size="lg"
          style={styles.submitBtn}
        />
      </Card>

      {lastInvoice && (
        <Card style={[styles.invoiceCard, { borderColor: colors.primary }]}>
          <Text style={[styles.invoiceBrand, { color: colors.text }]}>KECLASARL</Text>
          <Text style={[styles.invoiceSub, { color: colors.textMuted }]}>
            Dépôt de Boissons • Yaoundé, Jouvence
          </Text>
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
          <View style={[styles.invoiceTotalRow, { borderColor: colors.border }]}>
            <Text style={[styles.invoiceTotalLabel, { color: colors.text }]}>TOTAL PAYÉ :</Text>
            <Text style={[styles.invoiceTotalVal, { color: colors.accent }]}>
              {fmtFCFA(lastInvoice.totalAmount)}
            </Text>
          </View>
          {onOpenInvoice ? (
            <Button
              title="Aperçu / PDF / Imprimer"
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
    minHeight: 48,
    justifyContent: 'center',
    borderWidth: 1,
    borderRadius: radius.md,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
  },
  chipTitleRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.xs,
  },
  chipTitle: {
    ...typography.caption,
    fontWeight: '700',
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
