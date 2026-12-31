import React, { useState } from 'react';
import {
  Linking,
  Modal,
  Platform,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  View,
} from 'react-native';
import { Icon } from './Icon';
import { fmtFCFA, paymentLabel } from '../constants';
import { font, radius, spacing, typography, useTheme } from '../theme';
import {
  downloadAndShareInvoicePdf,
  printInvoicePdf,
} from '../utils/invoicePdf';
import { triggerNotification } from '../utils/feedback';
import { Badge } from './Badge';
import { Button } from './Button';

/** Numéro WhatsApp au format international (Cameroun par défaut : 237 + 9 chiffres). */
function whatsappNumber(phone) {
  const digits = String(phone || '').replace(/\D/g, '');
  if (digits.length === 9) return `237${digits}`;
  if (digits.startsWith('00')) return digits.slice(2);
  return digits.length >= 10 ? digits : '';
}

/** Texte de la facture envoyé par WhatsApp (lisible sans pièce jointe). */
function whatsappText(invoice, items, totalAmount, discount, payLabel) {
  const lines = [
    `Facture FAC-${invoice.salesOrderID}${invoice.locationName ? ` · ${invoice.locationName}` : ''}`,
    ...items.map((it) => {
      const qty = Number(it.quantity || 0);
      const total = Number(it.totalPrice ?? qty * Number(it.unitPrice || 0));
      return `${qty} x ${it.itemName} : ${fmtFCFA(total)}`;
    }),
    discount > 0 ? `Remise : ${fmtFCFA(discount)}` : null,
    `Total : ${fmtFCFA(totalAmount)}`,
    payLabel ? `Payée (${payLabel})` : 'Payée',
    'Merci pour votre confiance.',
  ];
  return lines.filter(Boolean).join('\n');
}

/**
 * Facture : affichée juste après une vente (« Vente enregistrée ») ou depuis l'historique.
 * Actions : imprimer, envoyer par WhatsApp, télécharger le PDF (téléphone), nouvelle vente.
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
  const payLabel = paymentLabel(invoice.paymentMethod);
  const statusText = payLabel ? `${statusLabel} · ${payLabel}` : statusLabel;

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

  const customerPhone = invoice.phone || invoice.customerPhone || '';
  const handleWhatsApp = () => {
    const num = whatsappNumber(customerPhone);
    const text = encodeURIComponent(whatsappText(invoice, items, totalAmount, discount, payLabel));
    Linking.openURL(`https://wa.me/${num}?text=${text}`).catch(() =>
      setPdfError('WhatsApp n’a pas pu être ouvert sur cet appareil.')
    );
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
            <View style={styles.flex1}>
              {invoice.justCreated ? (
                <View style={styles.doneRow}>
                  <Icon name="checkmark-circle" size={18} color={colors.success} />
                  <Text style={[styles.doneText, { color: colors.success }]}>Vente enregistrée</Text>
                </View>
              ) : null}
              <Text style={[styles.topTitle, { color: colors.text }]}>Facture FAC-{invoice.salesOrderID}</Text>
            </View>
            <Pressable
              onPress={onClose}
              accessibilityRole="button"
              accessibilityLabel="Fermer la facture"
              style={({ pressed }) => [
                styles.closeBtn,
                { backgroundColor: colors.surfaceMuted },
                pressed && { opacity: 0.7 },
              ]}
            >
              <Icon name="close" size={20} color={colors.textSecondary} />
            </Pressable>
          </View>

          <ScrollView
            showsVerticalScrollIndicator={false}
            contentContainerStyle={styles.scrollBody}
          >
            {/* Header */}
            <View style={[styles.invHeader, { borderBottomColor: colors.borderStrong }]}>
              <View style={styles.brandRow}>
                <View>
                  <Text style={[styles.companyName, { color: colors.text }]}>
                    {invoice.locationName || 'Dépôt de boissons'}
                  </Text>
                  {invoice.locationAddress ? (
                    <Text style={[styles.companySub, { color: colors.textSecondary }]}>{invoice.locationAddress}</Text>
                  ) : null}
                  {invoice.locationPhone ? (
                    <Text style={[styles.companySub, { color: colors.textSecondary }]}>Tél. {invoice.locationPhone}</Text>
                  ) : null}
                </View>
              </View>
              <View style={styles.metaRight}>
                <Text style={[styles.invNum, { color: colors.text }]}>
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
                  Client
                </Text>
                {invoice.customerName ? (
                  <Text style={[styles.custLine, { color: colors.text }]}>
                    {invoice.customerName}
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
              <View style={[styles.tableHead, { backgroundColor: colors.surfaceMuted }]}>
                <Text style={[styles.th, { flex: 2, color: colors.textSecondary }]}>Produit</Text>
                <Text style={[styles.th, { width: 42, textAlign: 'right', color: colors.textSecondary }]}>
                  Qté
                </Text>
                <Text style={[styles.th, { flex: 1, textAlign: 'right', color: colors.textSecondary }]}>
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
                        {it.unit || '-'} · {fmtFCFA(unitPrice)}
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
                <Badge label={statusText} variant="success" />
              </View>
              <View
                style={[styles.sumRow, styles.grandTotalRow, { borderTopColor: colors.borderStrong }]}
              >
                <Text style={[styles.grandLabel, { color: colors.text }]}>Total</Text>
                <Text style={[styles.grandVal, { color: colors.text }]}>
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
              Merci pour votre confiance.{invoice.locationName ? ` ${invoice.locationName}` : ''}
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
                title="Imprimer"
                onPress={handlePrint}
                loading={busy}
                variant="primary"
                size="md"
                leftIcon={<Icon name="print-outline" size={16} color={colors.onPrimary} />}
                style={styles.actionBtn}
              />
              <Button
                title={whatsappNumber(customerPhone) ? 'Envoyer par WhatsApp' : 'Partager sur WhatsApp'}
                onPress={handleWhatsApp}
                variant="secondary"
                size="md"
                leftIcon={<Icon name="chatbubble-outline" size={16} color={colors.primary} />}
                style={styles.actionBtn}
              />
              {Platform.OS !== 'web' && (
                <Button
                  title="Télécharger le PDF"
                  onPress={handleShare}
                  loading={busy}
                  variant="secondary"
                  size="md"
                  leftIcon={<Icon name="share-outline" size={16} color={colors.primary} />}
                  style={styles.actionBtn}
                />
              )}
            </View>
            {invoice.justCreated ? (
              <Button title="Nouvelle vente" onPress={onClose} variant="ghost" size="md" style={styles.newSale} />
            ) : null}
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
    ...font('700'),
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
    ...font('700'),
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
    ...font('600'),
    padding: spacing.sm,
    borderRadius: radius.sm,
  },
  flex1: { flex: 1, minWidth: 0 },
  doneRow: { flexDirection: 'row', alignItems: 'center', gap: 6, marginBottom: 2 },
  doneText: { ...typography.callout, ...font('600') },
  actionBtn: { flexGrow: 1, flexBasis: 180 },
  newSale: { marginTop: spacing.sm },
  actions: {
    flexDirection: 'row',
    gap: spacing.sm,
    flexWrap: 'wrap',
  },
});
