import React, { useEffect, useState } from 'react';
import { KeyboardAvoidingView, Modal, Platform, Pressable, StyleSheet, Text, View } from 'react-native';
import { Icon } from './Icon';
import { Button } from './Button';
import { Input } from './Input';
import { parseAmount } from '../utils/number';
import { font, radius, shadows, spacing, typography, useTheme } from '../theme';

const REASONS = {
  entry: ['Livraison fournisseur', "Correction d'inventaire", 'Retour client'],
  exit: ['Produits endommagés', 'Perte', "Correction d'inventaire"],
};

/**
 * Entrée ou sortie de stock rapide, sans ouvrir toute la fiche produit.
 * Le serveur revalide la quantité, le motif et les droits (administrateur ou magasinier).
 */
export function QuickStockModal({ visible, item, initialOperation = 'entry', onClose, onSubmit }) {
  const { colors } = useTheme();
  const [operation, setOperation] = useState(initialOperation);
  const [qtyText, setQtyText] = useState('');
  const [reason, setReason] = useState('');
  const [error, setError] = useState('');
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    if (!visible) return;
    setOperation(initialOperation);
    setQtyText('');
    setReason(REASONS[initialOperation][0]);
    setError('');
    setSaving(false);
  }, [visible, initialOperation, item]);

  if (!item) return null;

  const stock = Number(item.currentStock || 0);
  const qty = parseAmount(qtyText);
  const qtyValid = qtyText.trim() !== '' && Number.isInteger(qty) && qty > 0;
  const after = qtyValid ? (operation === 'entry' ? stock + qty : stock - qty) : stock;
  const tooMuch = operation === 'exit' && qtyValid && after < 0;

  function switchTo(op) {
    setOperation(op);
    setReason(REASONS[op][0]);
    setError('');
  }

  function step(delta) {
    const next = Math.max(1, (qtyValid ? qty : 0) + delta);
    setQtyText(String(next));
    setError('');
  }

  async function submit() {
    if (!qtyValid) return setError('Indiquez une quantité entière supérieure à 0.');
    if (tooMuch) return setError(`Il n’y a que ${stock} en stock.`);
    if (!reason.trim()) return setError('Choisissez un motif.');
    setSaving(true);
    try {
      await onSubmit({ itemID: item.itemID, operationType: operation, quantity: qty, reason: reason.trim() });
    } finally {
      setSaving(false);
    }
  }

  const isEntry = operation === 'entry';

  return (
    <Modal visible={visible} transparent animationType="fade" onRequestClose={onClose}>
      <KeyboardAvoidingView behavior={Platform.OS === 'ios' ? 'padding' : undefined} style={styles.flex}>
        <Pressable style={[styles.backdrop, { backgroundColor: colors.scrim }]} onPress={onClose} accessibilityLabel="Fermer" />
        <View style={styles.center} pointerEvents="box-none">
          <View
            style={[styles.sheet, shadows.lg, { backgroundColor: colors.surface, borderColor: colors.border }]}
            accessibilityViewIsModal
          >
            <View style={styles.head}>
              <View style={styles.flex1}>
                <Text style={[styles.title, { color: colors.text }]} numberOfLines={1}>
                  {item.itemName}
                </Text>
                <Text style={[styles.sub, { color: colors.textMuted }]}>
                  {item.unit} · stock actuel {stock}
                </Text>
              </View>
              <Pressable
                onPress={onClose}
                accessibilityRole="button"
                accessibilityLabel="Fermer"
                style={({ pressed }) => [styles.close, { backgroundColor: pressed ? colors.surfaceMuted : 'transparent' }]}
              >
                <Icon name="close" size={20} color={colors.textSecondary} />
              </Pressable>
            </View>

            <View style={[styles.segment, { backgroundColor: colors.surfaceMuted }]} accessibilityRole="tablist">
              {[
                ['entry', 'Entrée', 'arrow-down-circle'],
                ['exit', 'Sortie', 'arrow-up-circle'],
              ].map(([key, label, icon]) => {
                const active = operation === key;
                return (
                  <Pressable
                    key={key}
                    onPress={() => switchTo(key)}
                    accessibilityRole="tab"
                    accessibilityState={{ selected: active }}
                    style={[styles.segBtn, active && [styles.segActive, shadows.sm, { backgroundColor: colors.surface }]]}
                  >
                    <Icon name={icon} size={15} color={active ? colors.text : colors.textMuted} />
                    <Text style={[styles.segText, { color: active ? colors.text : colors.textMuted }, active && font('600')]}>
                      {label}
                    </Text>
                  </Pressable>
                );
              })}
            </View>

            <Text style={[styles.label, { color: colors.textSecondary }]}>Quantité</Text>
            <View style={styles.qtyRow}>
              <Pressable
                onPress={() => step(-1)}
                accessibilityRole="button"
                accessibilityLabel="Diminuer"
                style={({ pressed }) => [styles.stepBtn, { borderColor: colors.borderStrong }, pressed && { backgroundColor: colors.surfaceMuted }]}
              >
                <Icon name="remove" size={20} color={colors.text} />
              </Pressable>
              <Input
                containerStyle={styles.qtyInput}
                inputStyle={styles.qtyText}
                value={qtyText}
                onChangeText={(t) => {
                  setQtyText(t.replace(/[^0-9]/g, ''));
                  setError('');
                }}
                keyboardType="number-pad"
                placeholder="0"
                autoFocus={Platform.OS === 'web'}
                onSubmitEditing={submit}
                accessibilityLabel="Quantité"
              />
              <Pressable
                onPress={() => step(1)}
                accessibilityRole="button"
                accessibilityLabel="Augmenter"
                style={({ pressed }) => [styles.stepBtn, { borderColor: colors.borderStrong }, pressed && { backgroundColor: colors.surfaceMuted }]}
              >
                <Icon name="add" size={20} color={colors.text} />
              </Pressable>
            </View>

            <Text style={[styles.label, { color: colors.textSecondary }]}>Motif</Text>
            <View style={styles.chips}>
              {REASONS[operation].map((r) => {
                const active = reason === r;
                return (
                  <Pressable
                    key={r}
                    onPress={() => setReason(r)}
                    accessibilityRole="radio"
                    accessibilityState={{ checked: active }}
                    style={[
                      styles.chip,
                      {
                        borderColor: active ? colors.primary : colors.borderStrong,
                        backgroundColor: active ? colors.primarySoft : colors.surface,
                      },
                    ]}
                  >
                    <Text style={[styles.chipText, { color: active ? colors.primary : colors.textSecondary }]}>{r}</Text>
                  </Pressable>
                );
              })}
            </View>

            <View style={[styles.preview, { backgroundColor: colors.surfaceMuted }]}>
              <Text style={[styles.previewLabel, { color: colors.textSecondary }]}>Stock après l’opération</Text>
              <Text style={[styles.previewValue, { color: tooMuch ? colors.danger : colors.text }]}>
                {stock} → {after}
              </Text>
            </View>

            {error ? (
              <Text style={[styles.error, { color: colors.danger }]} accessibilityLiveRegion="assertive">
                {error}
              </Text>
            ) : null}

            <Button
              title={isEntry ? `Ajouter ${qtyValid ? qty : ''} au stock` : `Retirer ${qtyValid ? qty : ''} du stock`}
              onPress={submit}
              loading={saving}
              disabled={!qtyValid || tooMuch}
              variant={isEntry ? 'primary' : 'danger'}
              size="lg"
            />
          </View>
        </View>
      </KeyboardAvoidingView>
    </Modal>
  );
}

const styles = StyleSheet.create({
  flex: { flex: 1 },
  flex1: { flex: 1, minWidth: 0 },
  backdrop: { ...StyleSheet.absoluteFillObject },
  center: { flex: 1, alignItems: 'center', justifyContent: 'center', padding: spacing.lg },
  sheet: { width: '100%', maxWidth: 420, borderRadius: radius.xl, borderWidth: 1, padding: spacing.xl },
  head: { flexDirection: 'row', alignItems: 'flex-start', gap: spacing.sm, marginBottom: spacing.lg },
  title: { ...typography.title2 },
  sub: { ...typography.caption, marginTop: 2 },
  close: { width: 44, height: 44, borderRadius: radius.md, alignItems: 'center', justifyContent: 'center', marginTop: -10, marginRight: -10 },
  segment: { flexDirection: 'row', borderRadius: radius.md, padding: 4, marginBottom: spacing.lg },
  segBtn: { flex: 1, minHeight: 40, flexDirection: 'row', gap: 6, alignItems: 'center', justifyContent: 'center', borderRadius: radius.sm },
  segActive: {},
  segText: { ...typography.callout },
  label: { ...typography.caption, ...font('600'), marginBottom: spacing.xs },
  qtyRow: { flexDirection: 'row', alignItems: 'center', gap: spacing.sm, marginBottom: spacing.lg },
  stepBtn: { width: 48, height: 48, borderRadius: radius.md, borderWidth: 1, alignItems: 'center', justifyContent: 'center' },
  qtyInput: { flex: 1, marginBottom: 0 },
  qtyText: { textAlign: 'center', fontSize: 20, ...font('700') },
  chips: { flexDirection: 'row', flexWrap: 'wrap', gap: spacing.sm, marginBottom: spacing.lg },
  chip: { minHeight: 36, justifyContent: 'center', paddingHorizontal: spacing.md, borderRadius: radius.full, borderWidth: 1 },
  chipText: { ...typography.caption, ...font('600') },
  preview: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', borderRadius: radius.md, padding: spacing.md, marginBottom: spacing.md },
  previewLabel: { ...typography.bodySmall },
  previewValue: { ...typography.headline, ...typography.tabular },
  error: { ...typography.bodySmall, marginBottom: spacing.sm },
});
