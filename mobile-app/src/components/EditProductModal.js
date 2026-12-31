import React, { useEffect, useState } from 'react';
import {
  KeyboardAvoidingView,
  Modal,
  Platform,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  View,
} from 'react-native';
import { Icon } from './Icon';
import { CATEGORIES, fmtFCFA, getCategoryMeta } from '../constants';
import { font, radius, spacing, typography, useTheme } from '../theme';
import { triggerSelection } from '../utils/feedback';
import { keepDigits, parseAmount } from '../utils/number';
import { Badge } from './Badge';
import { Button } from './Button';
import { Input } from './Input';
import { ChoiceChips } from './ChoiceChips';

const UNIT_OPTIONS = [
  'Casier 12',
  'Casier 24',
  'Pack 6',
  'Pack 12',
  'Carton 12',
  'Bouteille',
  'Canette',
  'Palette',
];

const ADJUSTMENT_REASONS = [
  'Approvisionnement / Achat',
  'Produits endommagés',
  'Perte',
  "Correction d'inventaire",
  'Autre',
];

/**
 * Fenêtre de modification d’un produit et de son stock.
 */
export function EditProductModal({
  visible,
  item,
  isDesktop,
  onClose,
  onSaveInfo,
  onAdjustStock,
  onTransfer,
  locations = [],
  defaultLocationID = null,
  lockSource = false,
}) {
  const { colors } = useTheme();
  const multi = locations.length > 1;

  // Section A: Product Info
  const [name, setName] = useState('');
  const [categoryName, setCategoryName] = useState(CATEGORIES[0].key);
  const [unit, setUnit] = useState('Casier 12');
  const [price, setPrice] = useState('');
  const [reorder, setReorder] = useState('5');
  const [infoError, setInfoError] = useState('');
  const [savingInfo, setSavingInfo] = useState(false);

  // Section B: Stock Management
  const [operationType, setOperationType] = useState('entry');
  const [qtyText, setQtyText] = useState('');
  const [reasonChoice, setReasonChoice] = useState('');
  const [customReason, setCustomReason] = useState('');
  const [stockError, setStockError] = useState('');
  const [confirmingStock, setConfirmingStock] = useState(false);
  const [savingStock, setSavingStock] = useState(false);
  const [stockLocID, setStockLocID] = useState(null);
  const [transferTo, setTransferTo] = useState(null);

  useEffect(() => {
    if (!item) return;
    setName(item.itemName || '');
    setCategoryName(getCategoryMeta(item.categoryName).key);
    setUnit(item.unit || 'Casier 12');
    setPrice(String(Math.round(Number(item.unitPrice || 0)) || ''));
    setReorder(String(item.reorderLevel ?? 5));
    setInfoError('');
    setOperationType('entry');
    setQtyText('');
    setReasonChoice('');
    setCustomReason('');
    setStockError('');
    setConfirmingStock(false);
    setSavingInfo(false);
    setSavingStock(false);
    const startLoc = defaultLocationID ?? locations[0]?.locationID ?? null;
    setStockLocID(startLoc);
    setTransferTo(locations.find((l) => l.locationID !== startLoc)?.locationID ?? null);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [item, visible]);

  const isTransfer = operationType === 'transfer';
  const locName = (id) => locations.find((l) => l.locationID === id)?.locationName || '';

  // Avec plusieurs dépôts, on travaille sur le stock du dépôt choisi.
  const currentStock = multi
    ? Number(item?.stockByLocation?.[stockLocID] || 0)
    : Number(item?.currentStock || 0);
  const parsedQty = parseAmount(qtyText);
  const isQtyValid =
    qtyText.trim().length > 0 && Number.isInteger(parsedQty) && parsedQty > 0;

  const expectedStock = isQtyValid
    ? operationType === 'entry'
      ? currentStock + parsedQty
      : currentStock - parsedQty
    : currentStock;

  const effectiveReason =
    reasonChoice === 'Autre' ? customReason.trim() : reasonChoice.trim();

  const handleSaveInfo = async () => {
    if (savingInfo) return;
    const priceValue = parseAmount(price);
    const reorderValue = reorder.trim() ? parseAmount(reorder) : 0;
    if (!name.trim()) {
      setInfoError('Le nom est requis.');
      return;
    }
    if (Number.isNaN(priceValue) || priceValue < 0) {
      setInfoError('Prix invalide.');
      return;
    }
    if (!Number.isInteger(reorderValue) || reorderValue < 0) {
      setInfoError("Seuil d'alerte invalide.");
      return;
    }
    setInfoError('');
    setSavingInfo(true);
    try {
      await onSaveInfo({
        itemID: item.itemID,
        itemName: name.trim(),
        categoryName,
        unit,
        unitPrice: priceValue,
        reorderLevel: reorderValue,
      });
    } finally {
      setSavingInfo(false);
    }
  };

  const validateStockForm = () => {
    setStockError('');
    if (!isQtyValid) {
      setStockError('Saisissez une quantité (nombre entier supérieur à 0).');
      return false;
    }
    if (operationType !== 'entry' && expectedStock < 0) {
      setStockError(`Stock insuffisant : il en reste ${currentStock}, vous en demandez ${parsedQty}.`);
      return false;
    }
    if (isTransfer) {
      if (!transferTo || transferTo === stockLocID) {
        setStockError("Choisissez le dépôt d'arrivée.");
        return false;
      }
      return true;
    }
    if (!effectiveReason) {
      setStockError("Choisissez ou saisissez le motif.");
      return false;
    }
    return true;
  };

  const handleRequestStockConfirm = () => {
    if (savingStock) return;
    if (!validateStockForm()) return;
    setConfirmingStock(true);
  };

  const handleConfirmStockSave = async () => {
    if (savingStock) return;
    if (!validateStockForm()) return;
    setSavingStock(true);
    try {
      if (isTransfer) {
        await onTransfer({
          itemID: item.itemID,
          fromLocationID: stockLocID,
          toLocationID: transferTo,
          quantity: parsedQty,
          reason: customReason.trim(),
        });
      } else {
        await onAdjustStock({
          itemID: item.itemID,
          operationType,
          quantity: parsedQty,
          reason: effectiveReason,
          locationID: multi ? stockLocID : undefined,
        });
      }
      setConfirmingStock(false);
    } finally {
      setSavingStock(false);
    }
  };

  return (
    <Modal
      visible={visible}
      transparent
      animationType={isDesktop ? 'fade' : 'slide'}
      onRequestClose={onClose}
    >
      <KeyboardAvoidingView
        style={[
          styles.overlay,
          { backgroundColor: colors.scrim },
          !isDesktop && styles.overlayMobile,
        ]}
        behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
      >
        <View
          style={[
            styles.card,
            { backgroundColor: colors.surface, borderColor: colors.borderStrong },
            !isDesktop && styles.sheetMobile,
          ]}
        >
          <View style={[styles.header, { borderBottomColor: colors.border }]}>
            <View style={{ flex: 1 }}>
              <Text style={[styles.title, { color: colors.text }]} numberOfLines={1}>
                {onSaveInfo ? 'Modifier le produit' : 'Stock du produit'}
              </Text>
              <Text style={[styles.subtitle, { color: colors.textMuted }]} numberOfLines={1}>
                {item?.itemName}
              </Text>
            </View>
            <Pressable
              onPress={onClose}
              accessibilityRole="button"
              accessibilityLabel="Fermer la fenêtre de modification"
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
            keyboardShouldPersistTaps="handled"
            contentContainerStyle={styles.scrollBody}
          >
            {onSaveInfo ? (
            <>
            <View
              style={[
                styles.sectionBox,
                { backgroundColor: colors.bg, borderColor: colors.borderStrong },
              ]}
            >
              <Text style={[styles.sectionHeader, { color: colors.primary }]}>
                Informations produit
              </Text>

              <Input label="Nom du produit" value={name} onChangeText={setName} />

              <Text style={[styles.label, { color: colors.text }]}>Catégorie</Text>
              <View style={styles.pillGrid}>
                {CATEGORIES.map((c) => {
                  const selected = categoryName === c.key;
                  return (
                    <Pressable
                      key={c.key}
                      onPress={() => {
                        triggerSelection();
                        setCategoryName(c.key);
                      }}
                      accessibilityRole="radio"
                      accessibilityState={{ selected }}
                      style={({ pressed }) => [
                        styles.chip,
                        {
                          borderColor: selected ? colors.primaryAction : colors.borderStrong,
                          backgroundColor: selected ? colors.primaryAction : colors.surface,
                        },
                        pressed && { opacity: 0.75 },
                      ]}
                    >
                      <Text
                        style={[
                          styles.chipText,
                          { color: selected ? colors.onPrimary : colors.text },
                        ]}
                      >
                        {c.label}
                      </Text>
                    </Pressable>
                  );
                })}
              </View>

              <Text style={[styles.label, { color: colors.text }]}>
                Format / Conditionnement
              </Text>
              <View style={styles.pillGrid}>
                {(categoryName === 'Bières'
                  ? ['Casier 12', ...(unit && unit !== 'Casier 12' ? [unit] : [])]
                  : UNIT_OPTIONS
                ).map((u) => {
                  const selected = unit === u;
                  return (
                    <Pressable
                      key={u}
                      onPress={() => {
                        triggerSelection();
                        setUnit(u);
                      }}
                      accessibilityRole="radio"
                      accessibilityState={{ selected }}
                      style={({ pressed }) => [
                        styles.chip,
                        {
                          borderColor: selected ? colors.primaryAction : colors.borderStrong,
                          backgroundColor: selected ? colors.primaryAction : colors.surface,
                        },
                        pressed && { opacity: 0.75 },
                      ]}
                    >
                      <Text
                        style={[
                          styles.chipText,
                          { color: selected ? colors.onPrimary : colors.text },
                        ]}
                      >
                        {u}
                      </Text>
                    </Pressable>
                  );
                })}
              </View>

              <Input
                label="Prix de vente (FCFA)"
                value={price}
                onChangeText={(v) => setPrice(keepDigits(v))}
                keyboardType="number-pad"
                helperText={
                  item?.catalogPrice == null
                    ? undefined
                    : Number(price) === Number(item.catalogPrice)
                      ? 'Prix du catalogue, fixé par le super admin.'
                      : `Prix propre à votre dépôt. Prix du catalogue : ${fmtFCFA(item.catalogPrice)}.`
                }
              />
              {item?.catalogPrice != null && Number(price) !== Number(item.catalogPrice) ? (
                <Pressable
                  onPress={() => setPrice(String(Math.round(Number(item.catalogPrice))))}
                  accessibilityRole="button"
                  style={({ pressed }) => [styles.catalogReset, pressed && { opacity: 0.6 }]}
                >
                  <Text style={[typography.callout, { color: colors.primary }]}>
                    Revenir au prix du catalogue
                  </Text>
                </Pressable>
              ) : null}

              <Input
                label="Seuil d'alerte stock"
                helperText="Signalé « stock faible » à ce niveau ou en dessous."
                value={reorder}
                onChangeText={(v) => setReorder(keepDigits(v))}
                keyboardType="number-pad"
              />

              {infoError ? (
                <Text style={[typography.caption, { color: colors.danger, marginBottom: spacing.sm }]}>{infoError}</Text>
              ) : null}

              <Button
                title="Enregistrer"
                onPress={handleSaveInfo}
                loading={savingInfo}
                variant="primary"
                size="md"
              />
            </View>
            </>
            ) : null}

            {/* ==================== SECTION B: STOCK MANAGEMENT ==================== */}
            <View
              style={[
                styles.sectionBox,
                { backgroundColor: colors.bg, borderColor: colors.borderStrong },
              ]}
            >
              <View style={styles.stockHeaderRow}>
                <Text style={[styles.sectionHeader, { color: colors.primary }]}>
                  Gestion du stock
                </Text>
                <Badge
                  label={`Stock actuel : ${currentStock} ${item?.unit || ''}`}
                  variant={currentStock <= Number(item?.reorderLevel || 0) ? 'danger' : 'success'}
                />
              </View>

              {multi && !lockSource ? (
                <ChoiceChips
                  label="Dépôt"
                  options={locations.map((l) => ({ key: l.locationID, label: `${l.locationName} (${Number(item?.stockByLocation?.[l.locationID] || 0)})` }))}
                  value={stockLocID}
                  onChange={(v) => {
                    setStockLocID(v);
                    if (transferTo === v) setTransferTo(locations.find((l) => l.locationID !== v)?.locationID ?? null);
                    setConfirmingStock(false);
                    setStockError('');
                  }}
                />
              ) : null}

              <Text style={[styles.label, { color: colors.text }]}>Type d'opération</Text>
              <View style={styles.opRow}>
                <Pressable
                  onPress={() => {
                    triggerSelection();
                    setOperationType('entry');
                    setConfirmingStock(false);
                    setStockError('');
                  }}
                  accessibilityRole="radio"
                  accessibilityState={{ selected: operationType === 'entry' }}
                  style={({ pressed }) => [
                    styles.opBtn,
                    {
                      borderColor: operationType === 'entry' ? colors.accent : colors.borderStrong,
                      backgroundColor: operationType === 'entry' ? colors.accent : colors.surface,
                    },
                    pressed && { opacity: 0.78 },
                  ]}
                >
                  <Icon
                    name="arrow-down-circle-outline"
                    size={18}
                    color={operationType === 'entry' ? colors.onPrimary : colors.accent}
                  />
                  <Text
                    style={[
                      styles.opBtnText,
                      { color: operationType === 'entry' ? colors.onPrimary : colors.text },
                    ]}
                  >
                    Entrée (+)
                  </Text>
                </Pressable>

                <Pressable
                  onPress={() => {
                    triggerSelection();
                    setOperationType('exit');
                    setConfirmingStock(false);
                    setStockError('');
                  }}
                  accessibilityRole="radio"
                  accessibilityState={{ selected: operationType === 'exit' }}
                  style={({ pressed }) => [
                    styles.opBtn,
                    {
                      borderColor: operationType === 'exit' ? colors.danger : colors.borderStrong,
                      backgroundColor: operationType === 'exit' ? colors.danger : colors.surface,
                    },
                    pressed && { opacity: 0.78 },
                  ]}
                >
                  <Icon
                    name="arrow-up-circle-outline"
                    size={18}
                    color={operationType === 'exit' ? colors.onPrimary : colors.danger}
                  />
                  <Text
                    style={[
                      styles.opBtnText,
                      { color: operationType === 'exit' ? colors.onPrimary : colors.text },
                    ]}
                  >
                    Sortie (-)
                  </Text>
                </Pressable>

                {multi && onTransfer ? (
                  <Pressable
                    onPress={() => {
                      triggerSelection();
                      setOperationType('transfer');
                      setConfirmingStock(false);
                      setStockError('');
                    }}
                    accessibilityRole="radio"
                    accessibilityState={{ selected: isTransfer }}
                    style={({ pressed }) => [
                      styles.opBtn,
                      {
                        borderColor: isTransfer ? colors.primaryAction : colors.borderStrong,
                        backgroundColor: isTransfer ? colors.primaryAction : colors.surface,
                      },
                      pressed && { opacity: 0.78 },
                    ]}
                  >
                    <Icon name="swap-horizontal-outline" size={18} color={isTransfer ? colors.onPrimary : colors.primary} />
                    <Text style={[styles.opBtnText, { color: isTransfer ? colors.onPrimary : colors.text }]}>Transfert</Text>
                  </Pressable>
                ) : null}
              </View>

              {isTransfer ? (
                <ChoiceChips
                  label="Vers le dépôt"
                  options={locations.filter((l) => l.locationID !== stockLocID).map((l) => ({ key: l.locationID, label: l.locationName }))}
                  value={transferTo}
                  onChange={(v) => {
                    setTransferTo(v);
                    setConfirmingStock(false);
                    setStockError('');
                  }}
                />
              ) : null}

              <Input
                label={
                  operationType === 'entry'
                    ? 'Quantité reçue'
                    : isTransfer
                    ? 'Quantité à transférer'
                    : 'Quantité retirée'
                }
                value={qtyText}
                onChangeText={(val) => {
                  setQtyText(keepDigits(val));
                  setConfirmingStock(false);
                  setStockError('');
                }}
                keyboardType="number-pad"
                placeholder="Ex : 20"
              />

              <View
                style={[
                  styles.previewBox,
                  {
                    backgroundColor: expectedStock < 0 ? colors.dangerSoft : colors.surface,
                    borderColor: expectedStock < 0 ? colors.danger : colors.borderStrong,
                  },
                ]}
              >
                <Text style={[styles.previewLabel, { color: colors.textSecondary }]}>
                  Stock résultant prévu :
                </Text>
                <Text
                  style={[
                    styles.previewValue,
                    {
                      color:
                        expectedStock < 0
                          ? colors.danger
                          : operationType === 'entry'
                          ? colors.accent
                          : colors.primary,
                    },
                  ]}
                >
                  {currentStock} → {expectedStock}
                </Text>
              </View>

              {isTransfer ? (
                <Input
                  label="Note (facultatif)"
                  value={customReason}
                  onChangeText={(val) => {
                    setCustomReason(val);
                    setConfirmingStock(false);
                  }}
                  placeholder="Ex : réassort du week-end"
                />
              ) : null}

              {!isTransfer ? (
              <Text style={[styles.label, { color: colors.text }]}>
                Motif de l'ajustement (obligatoire)
              </Text>
              ) : null}
              {!isTransfer ? (
              <View style={styles.pillGrid}>
                {ADJUSTMENT_REASONS.map((r) => {
                  const selected = reasonChoice === r;
                  return (
                    <Pressable
                      key={r}
                      onPress={() => {
                        triggerSelection();
                        setReasonChoice(r);
                        setConfirmingStock(false);
                        setStockError('');
                      }}
                      accessibilityRole="radio"
                      accessibilityState={{ selected }}
                      style={({ pressed }) => [
                        styles.chip,
                        {
                          borderColor: selected ? colors.primaryAction : colors.borderStrong,
                          backgroundColor: selected ? colors.primaryAction : colors.surface,
                        },
                        pressed && { opacity: 0.75 },
                      ]}
                    >
                      <Text
                        style={[
                          styles.chipText,
                          { color: selected ? colors.onPrimary : colors.text },
                        ]}
                      >
                        {r}
                      </Text>
                    </Pressable>
                  );
                })}
              </View>
              ) : null}

              {!isTransfer && reasonChoice === 'Autre' && (
                <Input
                  label="Préciser le motif"
                  value={customReason}
                  onChangeText={(val) => {
                    setCustomReason(val);
                    setConfirmingStock(false);
                    setStockError('');
                  }}
                  placeholder="Ex : Casse lors du déchargement"
                />
              )}

              {stockError ? (
                <Text
                  style={[
                    styles.errorText,
                    { color: colors.danger, backgroundColor: colors.dangerSoft },
                  ]}
                >
                  {stockError}
                </Text>
              ) : null}

              {confirmingStock ? (
                <View
                  style={[
                    styles.confirmBox,
                    { backgroundColor: colors.warningSoft, borderColor: colors.warning },
                  ]}
                >
                  <Text style={[styles.confirmTitle, { color: colors.text }]}>
                    {isTransfer
                      ? `Transférer ${parsedQty} ${parsedQty > 1 ? 'unités' : 'unité'} de ${locName(stockLocID)} vers ${locName(transferTo)} ?`
                      : `Confirmer ${operationType === 'entry' ? "l'entrée" : 'la sortie'} de ${parsedQty} ${parsedQty > 1 ? 'unités' : 'unité'} ?`}
                  </Text>
                  <Text style={[styles.confirmMeta, { color: colors.textSecondary }]}>
                    {isTransfer
                      ? `${locName(stockLocID)} : ${currentStock} → ${expectedStock}`
                      : `Stock : ${currentStock} → ${expectedStock} • Motif : ${effectiveReason}`}
                  </Text>
                  <View style={styles.confirmBtns}>
                    <Button
                      title="Annuler"
                      onPress={() => setConfirmingStock(false)}
                      variant="ghost"
                      size="md"
                      style={{ flex: 1 }}
                    />
                    <Button
                      title="Confirmer"
                      onPress={handleConfirmStockSave}
                      loading={savingStock}
                      variant={operationType === 'entry' ? 'accent' : isTransfer ? 'primary' : 'danger'}
                      size="md"
                      style={{ flex: 1 }}
                    />
                  </View>
                </View>
              ) : (
                <Button
                  title={
                    operationType === 'entry'
                      ? 'Confirmer l’entrée'
                      : isTransfer
                      ? 'Transférer'
                      : 'Confirmer la sortie'
                  }
                  onPress={handleRequestStockConfirm}
                  variant={operationType === 'entry' ? 'accent' : isTransfer ? 'primary' : 'danger'}
                  size="md"
                />
              )}
            </View>
          </ScrollView>
        </View>
      </KeyboardAvoidingView>
    </Modal>
  );
}

const styles = StyleSheet.create({
  catalogReset: { minHeight: 40, justifyContent: 'center', alignSelf: 'flex-start', marginTop: -6, marginBottom: 8 },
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
    maxWidth: 520,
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
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: spacing.sm,
    paddingBottom: spacing.sm,
    borderBottomWidth: 1,
  },
  title: {
    ...typography.title2,
  },
  subtitle: {
    ...typography.caption,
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
    gap: spacing.lg,
  },
  sectionBox: {
    borderWidth: 1,
    borderRadius: radius.md,
    padding: spacing.md,
    gap: spacing.sm,
  },
  sectionHeader: {
    ...typography.headline,
  },
  stockHeaderRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    flexWrap: 'wrap',
    gap: spacing.xs,
  },
  label: {
    ...typography.caption,
    ...font('600'),
  },
  pillGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.xs + 2,
    marginBottom: spacing.xs,
  },
  chip: {
    minHeight: 36,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.xs + 2,
    borderRadius: radius.sm,
    borderWidth: 1,
    justifyContent: 'center',
  },
  chipText: {
    ...typography.caption,
    ...font('600'),
  },
  opRow: {
    flexDirection: 'row',
    gap: spacing.sm,
  },
  opBtn: {
    flex: 1,
    minHeight: 44,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: spacing.xs,
    borderRadius: radius.md,
    borderWidth: 1.5,
    paddingHorizontal: spacing.sm,
  },
  opBtnText: {
    ...typography.caption,
    ...font('700'),
  },
  previewBox: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    borderWidth: 1,
    borderRadius: radius.sm,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
  },
  previewLabel: {
    ...typography.caption,
    ...font('600'),
  },
  previewValue: {
    ...typography.headline,
    ...typography.tabular,
  },
  errorText: {
    ...typography.caption,
    ...font('600'),
    padding: spacing.sm,
    borderRadius: radius.sm,
  },
  confirmBox: {
    borderWidth: 1,
    borderRadius: radius.md,
    padding: spacing.md,
    gap: spacing.sm,
  },
  confirmTitle: {
    ...typography.callout,
  },
  confirmMeta: {
    ...typography.caption,
  },
  confirmBtns: {
    flexDirection: 'row',
    gap: spacing.sm,
  },
});
