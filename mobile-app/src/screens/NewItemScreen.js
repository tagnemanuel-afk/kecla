import React from 'react';
import { ScrollView, StyleSheet, Text, TouchableOpacity, View } from 'react-native';
import { CATEGORIES } from '../constants';
import { Badge, Button, Card, Input } from '../components';
import { colors, radius, spacing, typography } from '../theme';

/**
 * Guided 2-step new product registration screen.
 */
export function NewItemScreen({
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
  savingNew,
  onSave,
}) {
  return (
    <ScrollView
      contentContainerStyle={styles.scrollContent}
      keyboardShouldPersistTaps="handled"
      showsVerticalScrollIndicator={false}
    >
      {!newCat ? (
        <Card>
          <Text style={styles.sectionTitle}>
            Étape 1 : Sélectionnez le type de boisson
          </Text>
          <Text style={styles.hint}>
            Cliquez sur la catégorie correspondante. Le conditionnement (Casier, Pack, Carton...) sera sélectionné automatiquement.
          </Text>
          <View style={styles.catGrid}>
            {CATEGORIES.map((cat) => (
              <Card
                key={cat.key}
                onPress={() => selectNewCategory(cat)}
                style={styles.selectCatCard}
              >
                <Text style={styles.catIcon}>{cat.icon}</Text>
                <Text style={styles.catCardTitle}>{cat.label}</Text>
                <Text style={styles.catCardSub}>{cat.desc}</Text>
                <Badge
                  label={`Défaut : ${cat.defaultUnit}`}
                  variant="primary"
                  style={styles.defaultBadge}
                />
              </Card>
            ))}
          </View>
        </Card>
      ) : (
        <Card>
          <View style={styles.step2Header}>
            <Text style={[styles.sectionTitle, { marginBottom: 0, flex: 1 }]}>
              {newCat.icon} Enregistrer : {newCat.label}
            </Text>
            <Button
              title="← Changer catégorie"
              onPress={() => setNewCat(null)}
              variant="ghost"
              size="md"
              style={styles.changeCatBtn}
            />
          </View>

          <Text style={styles.label}>
            Conditionnement (cliquez pour choisir — pas besoin d'écrire)
          </Text>
          <View style={styles.unitGrid}>
            {newCat.units.map((u) => {
              const selected = newUnit === u;
              return (
                <TouchableOpacity
                  key={u}
                  onPress={() => setNewUnit(u)}
                  style={[styles.unitChip, selected && styles.unitChipActive]}
                >
                  <Text style={[styles.unitChipText, selected && styles.unitChipTextActive]}>
                    {selected ? '✓ ' : ''}
                    {u}
                  </Text>
                </TouchableOpacity>
              );
            })}
          </View>

          <Input
            label="Nom de la boisson"
            value={newName}
            onChangeText={setNewName}
            placeholder={
              newCat.key === 'Bières'
                ? 'Ex: Kadji Beer 65cl'
                : newCat.key === 'Jus & Sodas'
                ? 'Ex: Top Ananas 1L'
                : 'Ex: Nom du produit'
            }
          />

          <View style={styles.row}>
            <View style={styles.flex1}>
              <Input
                label="Prix unitaire (FCFA)"
                value={newPrice}
                onChangeText={setNewPrice}
                keyboardType="numeric"
                placeholder="7500"
              />
            </View>
            <View style={styles.flex1}>
              <Input
                label={`Quantité initiale (${newUnit})`}
                value={newStock}
                onChangeText={setNewStock}
                keyboardType="numeric"
                placeholder="20"
              />
            </View>
          </View>

          <Button
            title={`Enregistrer dans ${newCat.label}`}
            onPress={onSave}
            loading={savingNew}
            size="lg"
          />
        </Card>
      )}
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
    color: colors.text,
    marginBottom: spacing.sm,
  },
  hint: {
    ...typography.callout,
    fontWeight: '400',
    color: colors.textMuted,
    marginBottom: spacing.md,
  },
  catGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.md,
  },
  selectCatCard: {
    flex: 1,
    minWidth: 170,
    backgroundColor: colors.bg,
    borderWidth: 1.5,
  },
  catIcon: {
    fontSize: 30,
    marginBottom: spacing.xs,
  },
  catCardTitle: {
    ...typography.headline,
    color: colors.text,
  },
  catCardSub: {
    ...typography.caption,
    color: colors.textMuted,
    marginTop: 2,
  },
  defaultBadge: {
    marginTop: spacing.sm,
  },
  step2Header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    gap: spacing.sm,
    marginBottom: spacing.md,
  },
  changeCatBtn: {
    minHeight: 38,
    paddingHorizontal: spacing.md,
  },
  label: {
    ...typography.caption,
    fontWeight: '600',
    color: colors.text,
    marginBottom: spacing.xs,
  },
  unitGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.sm,
    marginBottom: spacing.md,
  },
  unitChip: {
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    borderRadius: radius.sm,
    borderWidth: 1.5,
    borderColor: colors.border,
    backgroundColor: colors.bg,
  },
  unitChipActive: {
    borderColor: colors.primary,
    backgroundColor: colors.primarySoft,
  },
  unitChipText: {
    ...typography.callout,
    color: colors.text,
  },
  unitChipTextActive: {
    color: colors.primary,
    fontWeight: '700',
  },
  row: {
    flexDirection: 'row',
    gap: spacing.md,
  },
  flex1: {
    flex: 1,
  },
});
