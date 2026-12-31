import React, { useMemo, useState } from 'react';
import { FlatList, Platform, Pressable, StyleSheet, Text, View } from 'react-native';
import { apiRequest } from '../api';
import { Button, EmptyState, Input } from '../components';
import { CATEGORIES, fmtFCFA } from '../constants';
import { catalogueEntries } from '../data/drinkCatalogue';
import { font, radius, spacing, typography, useTheme } from '../theme';
import { triggerNotification } from '../utils/feedback';
import { keepDigits } from '../utils/number';

const ENTRIES = catalogueEntries();

/**
 * Super admin : prix par défaut de chaque article du catalogue, pour tous les dépôts.
 * Un dépôt qui n'a pas choisi son propre prix suit automatiquement ce prix.
 */
export function CataloguePricesScreen({ token, prices = {}, onSaved }) {
  const { colors } = useTheme();
  const categories = useMemo(
    () => CATEGORIES.filter((c) => ENTRIES.some((e) => e.category === c.key)),
    []
  );
  const [category, setCategory] = useState(categories[0]?.key || 'Bières');
  const [search, setSearch] = useState('');
  const [draft, setDraft] = useState({}); // { key: '9000' } : prix modifiés, pas encore enregistrés
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState(null); // { tone: 'success' | 'danger', text }

  const rows = useMemo(() => {
    const q = search.trim().toLowerCase();
    return ENTRIES.filter(
      (e) => e.category === category && (!q || `${e.itemName} ${e.brand} ${e.unit}`.toLowerCase().includes(q))
    );
  }, [category, search]);

  const changed = Object.entries(draft).filter(([key, v]) => v !== '' && Number(v) !== Number(prices[key]));
  const invalid = Object.values(draft).some((v) => v !== '' && !(Number(v) > 0));
  const missing = rows.filter((e) => prices[e.key] == null).length;

  const save = async () => {
    if (!changed.length || invalid || saving) return;
    setSaving(true);
    setMessage(null);
    try {
      const body = { prices: changed.map(([key, v]) => ({ key, price: Number(v) })) };
      const res = await apiRequest('/api/catalogue/prices', { method: 'PUT', token, body });
      const next = { ...prices };
      for (const p of body.prices) next[p.key] = p.price;
      onSaved?.(next);
      setDraft({});
      triggerNotification('success');
      setMessage({
        tone: 'success',
        text:
          `${res.saved} prix enregistré${res.saved > 1 ? 's' : ''}. ` +
          (res.updatedItems
            ? `${res.updatedItems} produit${res.updatedItems > 1 ? 's' : ''} des dépôts mis à jour.`
            : 'Aucun produit des dépôts à mettre à jour.'),
      });
    } catch (err) {
      triggerNotification('error');
      setMessage({ tone: 'danger', text: err.message || 'Les prix n’ont pas pu être enregistrés.' });
    } finally {
      setSaving(false);
    }
  };

  const header = (
    <View style={styles.header}>
      <Text style={[styles.intro, { color: colors.textSecondary }]}>
        Ces prix s’appliquent à tous les dépôts. Un dépôt peut choisir son propre prix ; il garde alors le
        sien quand vous changez celui-ci.
      </Text>
      <View style={styles.chips} accessibilityRole="tablist">
        {categories.map((c) => {
          const active = c.key === category;
          return (
            <Pressable
              key={c.key}
              onPress={() => setCategory(c.key)}
              accessibilityRole="tab"
              accessibilityState={{ selected: active }}
              style={({ pressed }) => [
                styles.chip,
                {
                  backgroundColor: active ? colors.text : colors.surface,
                  borderColor: active ? colors.text : colors.border,
                },
                pressed && { opacity: 0.8 },
                Platform.OS === 'web' && { cursor: 'pointer' },
              ]}
            >
              <Text style={[styles.chipText, { color: active ? colors.bg : colors.textSecondary }]}>{c.label}</Text>
            </Pressable>
          );
        })}
      </View>
      <Input
        placeholder="Chercher une boisson"
        value={search}
        onChangeText={setSearch}
        leftIcon="search-outline"
        accessibilityLabel="Chercher une boisson du catalogue"
        containerStyle={styles.search}
      />
      {missing > 0 ? (
        <Text style={[styles.missing, { color: colors.warningText || colors.textSecondary }]}>
          {missing} {missing > 1 ? 'articles n’ont' : 'article n’a'} pas encore de prix fixé : le prix affiché en gris
          est indicatif.
        </Text>
      ) : null}
    </View>
  );

  return (
    <View style={styles.flex1}>
      <FlatList
        data={rows}
        keyExtractor={(e) => e.key}
        ListHeaderComponent={header}
        ListEmptyComponent={<EmptyState icon="search-outline" title="Aucun article" description="Aucune boisson ne correspond." />}
        renderItem={({ item: e, index }) => {
          const saved = prices[e.key];
          const value = draft[e.key] ?? (saved != null ? String(Math.round(saved)) : '');
          const dirty = draft[e.key] != null && draft[e.key] !== '' && Number(draft[e.key]) !== Number(saved);
          return (
            <View
              style={[
                styles.row,
                { backgroundColor: colors.surface, borderColor: colors.border },
                index === 0 && styles.rowTop,
                index === rows.length - 1 && styles.rowBottom,
                index > 0 && { borderTopWidth: 0 },
              ]}
            >
              <View style={styles.rowInfo}>
                <Text style={[styles.name, { color: colors.text }]} numberOfLines={1}>
                  {e.itemName}
                </Text>
                <Text style={[styles.unit, { color: colors.textMuted }]} numberOfLines={1}>
                  {e.unit}
                  {dirty ? ' · modifié' : saved == null ? ' · pas encore fixé' : ''}
                </Text>
              </View>
              <Input
                value={value}
                onChangeText={(v) => setDraft((d) => ({ ...d, [e.key]: keepDigits(v) }))}
                placeholder={e.provisionalPrice ? String(e.provisionalPrice) : 'Prix'}
                keyboardType="number-pad"
                accessibilityLabel={`Prix de ${e.itemName}, ${e.unit}, en FCFA`}
                containerStyle={styles.priceField}
                inputStyle={styles.priceInput}
              />
            </View>
          );
        }}
        contentContainerStyle={styles.list}
        keyboardShouldPersistTaps="handled"
      />
      <View style={[styles.footer, { backgroundColor: colors.surface, borderTopColor: colors.border }]}>
        <View style={styles.footerInner}>
        {message ? (
          <Text
            style={[styles.message, { color: message.tone === 'success' ? colors.success : colors.danger }]}
            accessibilityLiveRegion="polite"
          >
            {message.text}
          </Text>
        ) : invalid ? (
          <Text style={[styles.message, { color: colors.danger }]}>Chaque prix doit être supérieur à 0.</Text>
        ) : null}
        <Button
          title={
            changed.length
              ? `Enregistrer ${changed.length} prix`
              : 'Aucun prix modifié'
          }
          onPress={save}
          loading={saving}
          disabled={!changed.length || invalid}
          size="lg"
        />
        {changed.length ? (
          <Text style={[styles.hint, { color: colors.textMuted }]}>
            Exemple : {changed[0] && ENTRIES.find((x) => x.key === changed[0][0])?.itemName} passera à{' '}
            {fmtFCFA(Number(changed[0][1]))} dans les dépôts qui suivent le catalogue.
          </Text>
        ) : null}
        </View>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  flex1: { flex: 1 },
  list: { padding: spacing.lg, paddingBottom: spacing['3xl'], width: '100%', maxWidth: 760, alignSelf: 'center' },
  header: { marginBottom: spacing.md },
  intro: { ...typography.bodySmall, marginBottom: spacing.md },
  chips: { flexDirection: 'row', flexWrap: 'wrap', gap: spacing.sm, marginBottom: spacing.md },
  chip: { minHeight: 40, paddingHorizontal: 14, borderRadius: radius.full, borderWidth: 1, justifyContent: 'center' },
  chipText: { ...typography.caption, ...font('600'), fontSize: 13 },
  search: { marginBottom: spacing.sm },
  missing: { ...typography.caption },
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.md,
    paddingLeft: spacing.md,
    paddingRight: spacing.sm,
    paddingVertical: spacing.sm,
    borderWidth: 1,
  },
  rowTop: { borderTopLeftRadius: radius.lg, borderTopRightRadius: radius.lg },
  rowBottom: { borderBottomLeftRadius: radius.lg, borderBottomRightRadius: radius.lg },
  rowInfo: { flex: 1, minWidth: 0 },
  name: { ...typography.callout, ...font('600') },
  unit: { ...typography.caption },
  priceField: { width: 128, marginBottom: 0 },
  priceInput: { textAlign: 'right', ...typography.tabular },
  footer: { borderTopWidth: 1, padding: spacing.md },
  footerInner: { width: '100%', maxWidth: 728, alignSelf: 'center', gap: spacing.sm },
  message: { ...typography.callout },
  hint: { ...typography.caption },
});
