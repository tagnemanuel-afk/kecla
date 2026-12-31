import React, { useState } from 'react';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { Icon } from '../components/Icon';
import { CATEGORIES } from '../constants';
import { catalogueForCategory } from '../data/drinkCatalogue';
import { Button, Card, CataloguePicker, ChoiceChips, Input } from '../components';
import { font, radius, spacing, typography, useTheme } from '../theme';
import { triggerSelection } from '../utils/feedback';
import { keepDigits, parseAmount } from '../utils/number';

/**
 * Ajout d’un nouveau produit.
 */
export function NewItemScreen({
  items = [],
  newCat,
  setNewCat,
  selectNewCategory,
  newUnit,
  setNewUnit,
  newName,
  setNewName,
  newPrice,
  setNewPrice,
  newStock,
  setNewStock,
  newReorder = '5',
  setNewReorder,
  locations = [],
  newLocationID = null,
  setNewLocationID,
  savingNew,
  onSave,
  catalogPrices = {},
  setNewCatalogKey,
}) {
  const { colors } = useTheme();
  const [entryMode, setEntryMode] = useState('catalogue');
  const [isProvisionalPrice, setIsProvisionalPrice] = useState(false);

  const hasCatalogue = Boolean(newCat) && catalogueForCategory(newCat.key).length > 0;
  const showCatalogue = hasCatalogue && entryMode === 'catalogue';

  const adjustQty = (delta) => {
    triggerSelection();
    const current = parseAmount(newStock);
    const next = Math.max(0, (Number.isNaN(current) ? 0 : current) + delta);
    setNewStock(String(next));
  };

  if (!newCat) {
    return (
      <ScrollView
        contentContainerStyle={styles.scrollContent}
        keyboardShouldPersistTaps="handled"
        showsVerticalScrollIndicator={false}
      >
        <Card>
          <Text style={[styles.sectionTitle, { color: colors.text }]}>
            Quel type de boisson ?
          </Text>
          <Text style={[styles.hint, { color: colors.textMuted }]}>
            Choisissez dans le catalogue (SABC, UCB…) ou saisissez une boisson à la main si elle n’y est pas.
          </Text>
          <View style={styles.catGrid}>
            {CATEGORIES.map((cat) => (
              <Card
                key={cat.key}
                onPress={() => {
                  setEntryMode(catalogueForCategory(cat.key).length > 0 ? 'catalogue' : 'manual');
                  setIsProvisionalPrice(false);
                  selectNewCategory(cat);
                }}
                style={[styles.selectCatCard, { backgroundColor: colors.bg }]}
              >
                <View style={[styles.catIconWrap, { backgroundColor: colors.surfaceMuted }]}>
                  <Icon name={cat.iconName || 'cube-outline'} size={20} color={colors.textSecondary} />
                </View>
                <View style={styles.catText}>
                  <Text style={[styles.catCardTitle, { color: colors.text }]} numberOfLines={1}>
                    {cat.label}
                  </Text>
                  <Text style={[styles.catCardSub, { color: colors.textMuted }]} numberOfLines={1}>
                    {cat.defaultUnit}
                  </Text>
                </View>
                <Icon name="chevron-forward" size={16} color={colors.textMuted} />
              </Card>
            ))}
          </View>
        </Card>
      </ScrollView>
    );
  }

  return (
    <ScrollView
      contentContainerStyle={styles.scrollContent}
      keyboardShouldPersistTaps="handled"
      showsVerticalScrollIndicator={false}
    >
      <Card>
        <View style={styles.step2Header}>
          <View style={styles.step2TitleRow}>
            <Icon name={newCat.iconName || 'cube-outline'} size={20} color={colors.primary} />
            <Text style={[styles.sectionTitle, { marginBottom: 0, flex: 1, color: colors.text }]}>
              Enregistrer : {newCat.label}
            </Text>
          </View>
          <Button
            title="Changer"
            onPress={() => setNewCat(null)}
            variant="ghost"
            size="md"
            style={styles.changeCatBtn}
          />
        </View>

        {hasCatalogue && (
          <View style={styles.modeSwitchRow}>
            <Pressable
              onPress={() => {
                triggerSelection();
                setEntryMode('catalogue');
              }}
              accessibilityRole="tab"
              accessibilityState={{ selected: entryMode === 'catalogue' }}
              style={({ pressed }) => [
                styles.modeBtn,
                {
                  borderColor: entryMode === 'catalogue' ? colors.primaryAction : colors.borderStrong,
                  backgroundColor: entryMode === 'catalogue' ? colors.primaryAction : colors.surfaceMuted,
                },
                pressed && { opacity: 0.78 },
              ]}
            >
              <Text
                style={[
                  styles.modeBtnText,
                  { color: entryMode === 'catalogue' ? colors.onPrimary : colors.textSecondary },
                  entryMode === 'catalogue' && { ...font('700') },
                ]}
              >
                Catalogue
              </Text>
            </Pressable>

            <Pressable
              onPress={() => {
                triggerSelection();
                (setNewCatalogKey?.(null), setEntryMode('manual'));
                setIsProvisionalPrice(false);
              }}
              accessibilityRole="tab"
              accessibilityState={{ selected: entryMode === 'manual' }}
              style={({ pressed }) => [
                styles.modeBtn,
                {
                  borderColor: entryMode === 'manual' ? colors.primaryAction : colors.borderStrong,
                  backgroundColor: entryMode === 'manual' ? colors.primaryAction : colors.surfaceMuted,
                },
                pressed && { opacity: 0.78 },
              ]}
            >
              <Text
                style={[
                  styles.modeBtnText,
                  { color: entryMode === 'manual' ? colors.onPrimary : colors.textSecondary },
                  entryMode === 'manual' && { ...font('700') },
                ]}
              >
                Saisie manuelle
              </Text>
            </Pressable>
          </View>
        )}

        {showCatalogue ? (
          <CataloguePicker
            key={newCat.key}
            category={newCat.key}
            existingItems={items}
            catalogPrices={catalogPrices}
            onSelect={({ itemName, unit, provisionalPrice, catalogKey, officialPrice }) => {
              setNewName(itemName);
              setNewUnit(unit);
              setNewPrice(provisionalPrice);
              setNewCatalogKey?.(catalogKey, provisionalPrice);
              setIsProvisionalPrice(officialPrice ? 'official' : 'provisional');
            }}
          />
        ) : (
          <>
            <Text style={[styles.label, { color: colors.text }]}>
              Conditionnement (cliquez pour choisir)
            </Text>
            <View style={styles.unitGrid}>
              {newCat.units.map((u) => {
                const selected = newUnit === u;
                return (
                  <Pressable
                    key={u}
                    onPress={() => {
                      triggerSelection();
                      setNewUnit(u);
                    }}
                    accessibilityRole="radio"
                    accessibilityState={{ selected }}
                    style={({ pressed }) => [
                      styles.unitChip,
                      {
                        borderColor: selected ? colors.primary : colors.borderStrong,
                        backgroundColor: selected ? colors.primarySoft : colors.bg,
                      },
                      pressed && { opacity: 0.75 },
                    ]}
                  >
                    {selected ? (
                      <Icon name="checkmark-circle" size={16} color={colors.primary} />
                    ) : null}
                    <Text
                      style={[
                        styles.unitChipText,
                        { color: selected ? colors.primary : colors.text },
                        selected && { ...font('700') },
                      ]}
                    >
                      {u}
                    </Text>
                  </Pressable>
                );
              })}
            </View>

            <Input
              label="Nom de la boisson"
              value={newName}
              onChangeText={setNewName}
              placeholder={
                newCat.key === 'Bières'
                  ? 'Ex : Autre marque 65cl'
                  : newCat.key === 'Jus & Sodas'
                  ? 'Ex : Top Ananas 1L'
                  : 'Ex : Nom du produit'
              }
            />
          </>
        )}

        {locations.length > 1 && setNewLocationID ? (
          <ChoiceChips
            label="Dépôt du stock de départ"
            options={locations.map((l) => ({ key: l.locationID, label: l.locationName }))}
            value={newLocationID}
            onChange={setNewLocationID}
          />
        ) : null}

        <View style={styles.row}>
          <View style={styles.flex1}>
            <Input
              label="Prix de vente (FCFA)"
              helperText={
                isProvisionalPrice === 'official'
                  ? 'Prix du catalogue. Vous pouvez le changer pour votre dépôt.'
                  : isProvisionalPrice
                    ? 'Prix indicatif, à vérifier.'
                    : undefined
              }
              value={newPrice}
              onChangeText={(val) => {
                setNewPrice(keepDigits(val));
                setIsProvisionalPrice(false);
              }}
              keyboardType="number-pad"
              placeholder="800"
            />
          </View>

          <View style={styles.flex1}>
            <Text style={[styles.label, { color: colors.text }]}>
              Quantité initiale ({newUnit})
            </Text>
            <View style={styles.qtyStepper}>
              <Pressable
                onPress={() => adjustQty(-1)}
                accessibilityRole="button"
                accessibilityLabel="Diminuer la quantité initiale"
                style={({ pressed }) => [
                  styles.stepBtn,
                  { borderColor: colors.borderStrong, backgroundColor: colors.surfaceMuted },
                  pressed && { opacity: 0.7 },
                ]}
              >
                <Icon name="remove" size={18} color={colors.text} />
              </Pressable>
              <Input
                containerStyle={styles.qtyInputWrap}
                inputStyle={styles.qtyInput}
                value={newStock}
                onChangeText={(v) => setNewStock(keepDigits(v))}
                keyboardType="number-pad"
                placeholder="0"
              />
              <Pressable
                onPress={() => adjustQty(1)}
                accessibilityRole="button"
                accessibilityLabel="Augmenter la quantité initiale"
                style={({ pressed }) => [
                  styles.stepBtn,
                  { borderColor: colors.borderStrong, backgroundColor: colors.surfaceMuted },
                  pressed && { opacity: 0.7 },
                ]}
              >
                <Icon name="add" size={18} color={colors.text} />
              </Pressable>
            </View>
          </View>
        </View>

        {setNewReorder ? (
          <Input
            label="Seuil d'alerte stock"
            helperText="Le produit est signalé « stock faible » à ce niveau ou en dessous."
            value={newReorder}
            onChangeText={(v) => setNewReorder(keepDigits(v))}
            keyboardType="number-pad"
            placeholder="5"
          />
        ) : null}

        <Button
          title={`Enregistrer dans ${newCat.label}`}
          onPress={onSave}
          loading={savingNew}
          variant="accent"
          size="lg"
        />
      </Card>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  scrollContent: {
    padding: spacing.lg,
    paddingBottom: spacing['3xl'],
  },
  sectionTitle: {
    ...typography.headline,
    marginBottom: spacing.sm,
  },
  hint: {
    ...typography.callout,
    ...font('400'),
    marginBottom: spacing.md,
  },
  catGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.sm,
  },
  selectCatCard: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
    flexGrow: 1,
    flexBasis: '45%',
    minWidth: 150,
    padding: spacing.sm + 2,
  },
  catIconWrap: {
    width: 36,
    height: 36,
    borderRadius: radius.md,
    alignItems: 'center',
    justifyContent: 'center',
  },
  catText: {
    flex: 1,
    minWidth: 0,
  },
  catCardTitle: {
    ...typography.callout,
  },
  catCardSub: {
    ...typography.caption,
    marginTop: 2,
  },
  step2Header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    gap: spacing.sm,
    marginBottom: spacing.md,
  },
  step2TitleRow: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
  },
  changeCatBtn: {
    minHeight: 38,
    paddingHorizontal: spacing.md,
  },
  modeSwitchRow: {
    flexDirection: 'row',
    gap: spacing.sm,
    marginBottom: spacing.md,
  },
  modeBtn: {
    flex: 1,
    minHeight: 40,
    borderRadius: radius.md,
    borderWidth: 1,
    alignItems: 'center',
    justifyContent: 'center',
    paddingHorizontal: spacing.sm,
  },
  modeBtnText: {
    ...typography.caption,
    ...font('600'),
  },
  label: {
    ...typography.caption,
    ...font('600'),
    marginBottom: spacing.xs,
  },
  unitGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.sm,
    marginBottom: spacing.md,
  },
  unitChip: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.xs,
    minHeight: 40,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    borderRadius: radius.sm,
    borderWidth: 1.5,
  },
  unitChipText: {
    ...typography.callout,
  },
  row: {
    flexDirection: 'row',
    gap: spacing.md,
    alignItems: 'flex-start',
  },
  flex1: {
    flex: 1,
  },
  qtyStepper: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.xs,
  },
  stepBtn: {
    width: 44,
    height: 44,
    borderRadius: radius.md,
    borderWidth: 1,
    alignItems: 'center',
    justifyContent: 'center',
  },
  qtyInputWrap: {
    flex: 1,
    marginBottom: 0,
  },
  qtyInput: {
    textAlign: 'center',
    ...typography.tabular,
    ...font('700'),
  },
});
