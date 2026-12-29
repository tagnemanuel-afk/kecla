import React, { useState } from 'react';
import {
  Image,
  Modal,
  Platform,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  View,
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { fmtFCFA } from '../constants';
import { radius, spacing, typography, useTheme } from '../theme';
import {
  downloadAndShareInvoicePdf,
  printInvoicePdf,
} from '../utils/invoicePdf';
import { triggerNotification } from '../utils/feedback';
import { Badge } from './Badge';
import { Button } from './Button';

/**
 * Aperçu de la facture (imprimer, télécharger, partager).
 */
export function InvoicePreviewModal({ visible, invoice, isDesktop, onClose }) {
  const { colors } = useTheme();
  const [busy, setBusy] = useState(false);
  const [pdfError, setPdfError] = useState('');

  if (!invoice) return null;

  const items = Array.isArray(invoice.items) ? invoice.items : [];
  const subtotal = Number(
    invoice.subtotal ??
      items.reduce(
        (s, it) =>
          s +
          Number(
            it.totalPrice ?? Number(it.quantity || 0) * Number(it.unitPrice || 0)
          ),
        0
      )
  );
  const discount = Number(invoice.discount || 0);
  const totalAmount = Number(
    invoice.totalAmount ?? Math.max(0, subtotal - discount)
  );
  const rawStatus = invoice.paymentStatus || invoice.status || 'Paid';
  const statusLabel =
    rawStatus === 'Paid' || rawStatus === 'Completed' ? 'Payée' : rawStatus;

  const dateStr = invoice.orderDate
    ? new Date(invoice.orderDate).toLocaleString('fr-FR')
    : invoice.date || new Date().toLocaleString('fr-FR');

  const handlePrint = async () => {
    if (busy) return;
    setPdfError('');
    setBusy(true);
    try {
      await printInvoicePdf(invoice);
      triggerNotification('success');
    } catch (err) {
      triggerNotification('error');
      setPdfError(err.message || "Impossible d'imprimer la facture.");
    } finally {
      setBusy(false);
    }
  };

  const handleShare = async () => {
    if (busy) return;
    setPdfError('');
    setBusy(true);
    try {
      await downloadAndShareInvoicePdf(invoice);
      triggerNotification('success');
    } catch (err) {
      triggerNotification('error');
      setPdfError(err.message || 'Le PDF n’a pas pu être créé.');
    } finally {
      setBusy(false);
    }
  };

  return (
    <Modal
      visible={visible}
      transparent
      animationType={isDesktop ? 'fade' : 'slide'}
      onRequestClose={onClose}
    >
      <View
        style={[
          styles.overlay,
          { backgroundColor: colors.scrim },
          !isDesktop && styles.overlayMobile,
        ]}
      >
        <View
          style={[
            styles.card,
            { backgroundColor: colors.surface, borderColor: colors.borderStrong },
            !isDesktop && styles.sheetMobile,
          ]}
        >
          <View style={[styles.topBar, { borderBottomColor: colors.border }]}>
            <Text style={[styles.topTitle, { color: colors.text }]}>
              Aperçu Facture #FAC-{invoice.salesOrderID}
            </Text>
            <Pressable
              onPress={onClose}
              accessibilityRole="button"
              accessibilityLabel="Fermer l'aperçu de facture"
              style={({ pressed }) => [
                styles.closeBtn,
                { backgroundColor: colors.surfaceMuted },
                pressed && { opacity: 0.7 },
              ]}
            >
              <Ionicons name="close" size={20} color={colors.textSecondary} />
            </Pressable>
          </View>

          <ScrollView
            showsVerticalScrollIndicator={false}
            contentContainerStyle={styles.scrollBody}
          >
            {/* Header */}
            <View style={[styles.invHeader, { borderBottomColor: colors.primary }]}>
              <View style={styles.brandRow}>
                <Image
                  source={require('../../assets/logo.png')}
                  style={styles.logo}
                  resizeMode="contain"
                />
                <View>
                  <Text style={[styles.companyName, { color: colors.primary }]}>
                    KECLA SARL
                  </Text>
                  <Text style={[styles.companySub, { color: colors.textSecondary }]}>
                    {invoice.locationName || 'Dépôt de boissons'}
                  </Text>
                  <Text style={[styles.companySub, { color: colors.textSecondary }]}>
                    {invoice.locationAddress || 'Jouvence, Yaoundé, Cameroun'}
                  </Text>
                  {invoice.locationPhone ? (
                    <Text style={[styles.companySub, { color: colors.textSecondary }]}>Tél. {invoice.locationPhone}</Text>
                  ) : null}
                </View>
              </View>
              <View style={styles.metaRight}>
                <Text style={[styles.invNum, { color: colors.primary }]}>
                  #FAC-{invoice.salesOrderID}
                </Text>
                <Text style={[styles.metaText, { color: colors.textMuted }]}>{dateStr}</Text>
              </View>
            </View>

            {/* Customer */}
            {(invoice.customerName || invoice.phone || invoice.address) && (
              <View
                style={[
                  styles.customerBox,
                  { backgroundColor: colors.bg, borderColor: colors.borderStrong },
                ]}
              >
                <Text style={[styles.sectionLabel, { color: colors.textMuted }]}>
                  Informations Client
                </Text>
                {invoice.customerName ? (
                  <Text style={[styles.custLine, { color: colors.text }]}>
                    Client : {invoice.customerName}
                  </Text>
                ) : null}
                {invoice.phone ? (
                  <Text style={[styles.custLine, { color: colors.text }]}>
                    Téléphone : {invoice.phone}
                  </Text>
                ) : null}
                {invoice.address ? (
                  <Text style={[styles.custLine, { color: colors.text }]}>
                    Adresse : {invoice.address}
                  </Text>
                ) : null}
              </View>
            )}

            {/* Products Table */}
            <View style={[styles.table, { borderColor: colors.borderStrong }]}>
              <View style={[styles.tableHead, { backgroundColor: colors.primaryAction }]}>
                <Text style={[styles.th, { flex: 2, color: colors.onPrimary }]}>Produit</Text>
                <Text style={[styles.th, { width: 42, textAlign: 'right', color: colors.onPrimary }]}>
                  Qté
                </Text>
                <Text style={[styles.th, { flex: 1, textAlign: 'right', color: colors.onPrimary }]}>
                  Total
                </Text>
              </View>
              {items.map((it, idx) => {
                const qty = Number(it.quantity || 0);
                const unitPrice = Number(it.unitPrice || 0);
                const lineTotal = Number(it.totalPrice ?? qty * unitPrice);
                return (
                  <View
                    key={`${it.itemID || idx}`}
                    style={[styles.tableRow, { borderTopColor: colors.border }]}
                  >
                    <View style={{ flex: 2 }}>
                      <Text style={[styles.tdName, { color: colors.text }]}>{it.itemName}</Text>
                      <Text style={[styles.tdMeta, { color: colors.textMuted }]}>
                        {it.unit || '-'} • {fmtFCFA(unitPrice)}
                      </Text>
                    </View>
                    <Text style={[styles.tdNum, { width: 42, color: colors.text }]}>{qty}</Text>
                    <Text style={[styles.tdTotal, { flex: 1, color: colors.text }]}>
                      {fmtFCFA(lineTotal)}
                    </Text>
                  </View>
                );
              })}
            </View>

            {/* Summary */}
            <View
              style={[
                styles.summaryBox,
                { backgroundColor: colors.bg, borderColor: colors.borderStrong },
              ]}
            >
              <View style={styles.sumRow}>
                <Text style={[styles.sumLabel, { color: colors.textSecondary }]}>Sous-total</Text>
                <Text style={[styles.sumVal, { color: colors.text }]}>{fmtFCFA(subtotal)}</Text>
              </View>
              {discount > 0 && (
                <View style={styles.sumRow}>
                  <Text style={[styles.sumLabel, { color: colors.textSecondary }]}>Remise</Text>
                  <Text style={[styles.sumVal, { color: colors.text }]}>
                    - {fmtFCFA(discount)}
                  </Text>
                </View>
              )}
              <View style={styles.sumRow}>
                <Text style={[styles.sumLabel, { color: colors.textSecondary }]}>
                  Statut paiement
                </Text>
                <Badge label={statusLabel} variant="success" />
              </View>
              <View
                style={[styles.sumRow, styles.grandTotalRow, { borderTopColor: colors.primary }]}
              >
                <Text style={[styles.grandLabel, { color: colors.text }]}>Total</Text>
                <Text style={[styles.grandVal, { color: colors.accent }]}>
                  {fmtFCFA(totalAmount)}
                </Text>
              </View>
            </View>

            {invoice.notes ? (
              <View style={[styles.notesBox, { borderColor: colors.borderStrong }]}>
                <Text style={[styles.notesLabel, { color: colors.textMuted }]}>Notes</Text>
                <Text style={[styles.notesText, { color: colors.text }]}>{invoice.notes}</Text>
              </View>
            ) : null}

            <Text style={[styles.footerText, { color: colors.textMuted }]}>
              Merci pour votre confiance ! • KECLA SARL — Jouvence, Yaoundé
            </Text>

            {pdfError ? (
              <Text
                style={[
                  styles.errorBox,
                  { color: colors.danger, backgroundColor: colors.dangerSoft },
                ]}
              >
                {pdfError}
              </Text>
            ) : null}

            <View style={styles.actions}>
              <Button
                title={Platform.OS === 'web' ? 'Imprimer' : 'Imprimer'}
                onPress={handlePrint}
                loading={busy}
                variant="primary"
                size="md"
                leftIcon={<Ionicons name="print-outline" size={16} color={colors.onPrimary} />}
                style={{ flex: 1 }}
              />
              {Platform.OS !== 'web' && (
                <Button
                  title="Télécharger le PDF"
                  onPress={handleShare}
                  loading={busy}
                  variant="accent"
                  size="md"
                  leftIcon={<Ionicons name="share-outline" size={16} color={colors.onPrimary} />}
                  style={{ flex: 1 }}
                />
              )}
            </View>
          </ScrollView>
        </View>
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  notesBox: {
    borderWidth: 1,
    borderStyle: 'dashed',
    borderRadius: 6,
    padding: 10,
    marginTop: 12,
  },
  notesLabel: {
    fontSize: 11,
    fontWeight: '700',
    letterSpacing: 0.6,
    marginBottom: 4,
  },
  notesText: {
    fontSize: 13,
    lineHeight: 18,
  },
  overlay: {
    flex: 1,
    justifyContent: 'center',
    padding: spacing.lg,
  },
  overlayMobile: {
    justifyContent: 'flex-end',
    padding: 0,
  },
  card: {
    borderWidth: 1,
    borderRadius: radius.lg,
    padding: spacing.lg,
    maxWidth: 560,
    maxHeight: '90%',
    width: '100%',
    alignSelf: 'center',
  },
  sheetMobile: {
    maxWidth: '100%',
    borderBottomLeftRadius: 0,
    borderBottomRightRadius: 0,
    borderTopLeftRadius: radius.xl,
    borderTopRightRadius: radius.xl,
  },
  topBar: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingBottom: spacing.sm,
    borderBottomWidth: 1,
  },
  topTitle: {
    ...typography.title2,
    ...typography.tabular,
  },
  closeBtn: {
    width: 36,
    height: 36,
    borderRadius: radius.full,
    alignItems: 'center',
    justifyContent: 'center',
  },
  scrollBody: {
    paddingTop: spacing.md,
    paddingBottom: spacing.xl,
    gap: spacing.md,
  },
  invHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'flex-start',
    flexWrap: 'wrap',
    gap: spacing.sm,
    borderBottomWidth: 2,
    paddingBottom: spacing.md,
  },
  brandRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
  },
  logo: {
    width: 64,
    height: 44,
  },
  companyName: {
    ...typography.title2,
  },
  companySub: {
    ...typography.caption,
  },
  metaRight: {
    alignItems: 'flex-end',
  },
  invNum: {
    ...typography.headline,
    ...typography.tabular,
  },
  metaText: {
    ...typography.caption,
  },
  customerBox: {
    borderWidth: 1,
    borderRadius: radius.md,
    padding: spacing.md,
    gap: 2,
  },
  sectionLabel: {
    ...typography.overline,
    marginBottom: 4,
  },
  custLine: {
    ...typography.body,
  },
  table: {
    borderWidth: 1,
    borderRadius: radius.md,
    overflow: 'hidden',
  },
  tableHead: {
    flexDirection: 'row',
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
  },
  th: {
    ...typography.overline,
  },
  tableRow: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    borderTopWidth: 1,
  },
  tdName: {
    ...typography.callout,
  },
  tdMeta: {
    ...typography.caption,
  },
  tdNum: {
    ...typography.callout,
    ...typography.tabular,
    textAlign: 'right',
  },
  tdTotal: {
    ...typography.callout,
    ...typography.tabular,
    fontWeight: '700',
    textAlign: 'right',
  },
  summaryBox: {
    borderWidth: 1,
    borderRadius: radius.md,
    padding: spacing.md,
    gap: spacing.xs + 2,
  },
  sumRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  sumLabel: {
    ...typography.callout,
  },
  sumVal: {
    ...typography.callout,
    ...typography.tabular,
  },
  grandTotalRow: {
    borderTopWidth: 2,
    paddingTop: spacing.sm,
    marginTop: spacing.xs,
  },
  grandLabel: {
    ...typography.headline,
  },
  grandVal: {
    ...typography.title1,
    ...typography.tabular,
  },
  footerText: {
    ...typography.caption,
    textAlign: 'center',
  },
  errorBox: {
    ...typography.caption,
    fontWeight: '600',
    padding: spacing.sm,
    borderRadius: radius.sm,
  },
  actions: {
    flexDirection: 'row',
    gap: spacing.sm,
    flexWrap: 'wrap',
  },
});
