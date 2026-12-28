import React, { useState } from 'react';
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
import { Ionicons } from '@expo/vector-icons';
import { apiRequest } from '../api';
import { CATEGORIES } from '../constants';
import { radius, spacing, typography, useTheme } from '../theme';
import { exportAndShareExcel } from '../utils/excelExport';
import { triggerNotification, triggerSelection } from '../utils/feedback';
import { Button } from './Button';
import { Input } from './Input';

const EXPORT_TYPES = [
  { key: 'all', label: 'Tout (5 feuilles)' },
  { key: 'catalogue', label: 'Catalogue produits' },
  { key: 'inventory', label: 'Inventaire actuel' },
  { key: 'movements', label: 'Mouvements de stock' },
  { key: 'sales', label: 'Ventes' },
  { key: 'summary', label: 'Résumé des recettes' },
];

// Date locale au format AAAA-MM-JJ (pas toISOString, qui passe en UTC).
function ymd(d) {
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${d.getFullYear()}-${m}-${day}`;
}

function datePreset(key) {
  const today = new Date();
  if (key === 'today') return [ymd(today), ymd(today)];
  if (key === '7d') {
    const start = new Date(today);
    start.setDate(start.getDate() - 6);
    return [ymd(start), ymd(today)];
  }
  if (key === 'month') return [ymd(new Date(today.getFullYear(), today.getMonth(), 1)), ymd(today)];
  if (key === 'lastMonth') {
    return [
      ymd(new Date(today.getFullYear(), today.getMonth() - 1, 1)),
      ymd(new Date(today.getFullYear(), today.getMonth(), 0)),
    ];
  }
  return ['', ''];
}

const DATE_PRESETS = [
  { key: 'today', label: "Aujourd'hui" },
  { key: '7d', label: '7 jours' },
  { key: 'month', label: 'Ce mois' },
  { key: 'lastMonth', label: 'Mois dernier' },
  { key: 'all', label: 'Toutes les dates' },
];

/**
 * Fenêtre d’export Excel.
 */
export function ExportModal({ visible, token, items = [], isDesktop, onClose, locationID = null, locationName = '' }) {
  const { colors } = useTheme();
  const [exportType, setExportType] = useState('all');
  const [scope, setScope] = useState('all');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [selectedCat, setSelectedCat] = useState('');
  const [selectedItemID, setSelectedItemID] = useState('');
  const [exporting, setExporting] = useState(false);
  const [error, setError] = useState('');
  const [successMsg, setSuccessMsg] = useState('');

  const handleExport = async () => {
    if (exporting) return;
    setError('');
    setSuccessMsg('');

    const dateRegex = /^\d{4}-\d{2}-\d{2}$/;
    if (scope === 'filtered') {
      if (startDate.trim() && !dateRegex.test(startDate.trim())) {
        setError('Date de début invalide (format attendu : AAAA-MM-JJ).');
        return;
      }
      if (endDate.trim() && !dateRegex.test(endDate.trim())) {
        setError('Date de fin invalide (format attendu : AAAA-MM-JJ).');
        return;
      }
      if (startDate.trim() && endDate.trim() && startDate.trim() > endDate.trim()) {
        setError('La date de début doit être antérieure à la date de fin.');
        return;
      }
    }

    setExporting(true);
    try {
      const params = new URLSearchParams();
      let filterSummary = 'Toutes les données';
      // Le dépôt affiché à l'écran s'applique aussi à l'export.
      if (locationID) params.append('locationID', String(locationID));

      if (scope === 'filtered') {
        const parts = [];
        if (startDate.trim()) {
          params.append('startDate', startDate.trim());
          parts.push(`Du ${startDate.trim()}`);
        }
        if (endDate.trim()) {
          params.append('endDate', endDate.trim());
          parts.push(`Au ${endDate.trim()}`);
        }
        if (selectedCat) {
          params.append('categoryName', selectedCat);
          parts.push(`Catégorie: ${selectedCat}`);
        }
        if (selectedItemID) {
          params.append('itemID', String(selectedItemID));
          const found = items.find((i) => String(i.itemID) === String(selectedItemID));
          if (found) parts.push(`Produit: ${found.itemName}`);
        }
        if (parts.length > 0) filterSummary = parts.join(' | ');
      }
      if (locationID && locationName) {
        filterSummary = filterSummary === 'Toutes les données' ? locationName : `${locationName} | ${filterSummary}`;
      }

      const qs = params.toString();
      const data = await apiRequest(`/api/exports/data${qs ? `?${qs}` : ''}`, { token });
      const res = await exportAndShareExcel(data, exportType, filterSummary);
      triggerNotification('success');
      setSuccessMsg(`Fichier généré : ${res.filename}`);
    } catch (err) {
      triggerNotification('error');
      setError(err.message || "Erreur lors de l'export Excel.");
    } finally {
      setExporting(false);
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
              <Text style={[styles.title, { color: colors.text }]}>
                Exporter en Excel (.xlsx)
              </Text>
              <Text style={[styles.subtitle, { color: colors.textMuted }]}>
                Données réelles de la base KECLA SARL
              </Text>
            </View>
            <Pressable
              onPress={onClose}
              accessibilityRole="button"
              accessibilityLabel="Fermer la fenêtre d'export"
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
            keyboardShouldPersistTaps="handled"
            contentContainerStyle={styles.body}
          >
            <Text style={[styles.label, { color: colors.text }]}>Que voulez-vous exporter ?</Text>
            <View style={styles.pillGrid}>
              {EXPORT_TYPES.map((t) => {
                const selected = exportType === t.key;
                return (
                  <Pressable
                    key={t.key}
                    onPress={() => {
                      triggerSelection();
                      setExportType(t.key);
                      setSuccessMsg('');
                    }}
                    accessibilityRole="radio"
                    accessibilityState={{ selected }}
                    style={({ pressed }) => [
                      styles.chip,
                      {
                        borderColor: selected ? colors.primaryAction : colors.borderStrong,
                        backgroundColor: selected ? colors.primaryAction : colors.surfaceMuted,
                      },
                      pressed && { opacity: 0.78 },
                    ]}
                  >
                    <Text
                      style={[
                        styles.chipText,
                        { color: selected ? colors.onPrimary : colors.text },
                      ]}
                    >
                      {t.label}
                    </Text>
                  </Pressable>
                );
              })}
            </View>

            <Text style={[styles.label, { color: colors.text }]}>Données</Text>
            <View style={styles.scopeRow}>
              <Pressable
                onPress={() => {
                  triggerSelection();
                  setScope('all');
                }}
                accessibilityRole="radio"
                accessibilityState={{ selected: scope === 'all' }}
                style={({ pressed }) => [
                  styles.scopeBtn,
                  {
                    borderColor: scope === 'all' ? colors.primaryAction : colors.borderStrong,
                    backgroundColor: scope === 'all' ? colors.primaryAction : colors.surfaceMuted,
                  },
                  pressed && { opacity: 0.78 },
                ]}
              >
                <Text
                  style={[
                    styles.scopeText,
                    { color: scope === 'all' ? colors.onPrimary : colors.text },
                    scope === 'all' && { fontWeight: '700' },
                  ]}
                >
                  Toutes les données
                </Text>
              </Pressable>

              <Pressable
                onPress={() => {
                  triggerSelection();
                  setScope('filtered');
                }}
                accessibilityRole="radio"
                accessibilityState={{ selected: scope === 'filtered' }}
                style={({ pressed }) => [
                  styles.scopeBtn,
                  {
                    borderColor: scope === 'filtered' ? colors.primaryAction : colors.borderStrong,
                    backgroundColor: scope === 'filtered' ? colors.primaryAction : colors.surfaceMuted,
                  },
                  pressed && { opacity: 0.78 },
                ]}
              >
                <Text
                  style={[
                    styles.scopeText,
                    { color: scope === 'filtered' ? colors.onPrimary : colors.text },
                    scope === 'filtered' && { fontWeight: '700' },
                  ]}
                >
                  Données filtrées
                </Text>
              </Pressable>
            </View>

            {scope === 'filtered' && (
              <View
                style={[
                  styles.filterBox,
                  { backgroundColor: colors.bg, borderColor: colors.borderStrong },
                ]}
              >
                <Text style={[styles.label, { color: colors.text }]}>Période</Text>
                <View style={[styles.pillGrid, { marginBottom: spacing.md }]}>
                  {DATE_PRESETS.map((p) => {
                    const [ps, pe] = datePreset(p.key);
                    const active = startDate.trim() === ps && endDate.trim() === pe;
                    return (
                      <Pressable
                        key={p.key}
                        onPress={() => {
                          setStartDate(ps);
                          setEndDate(pe);
                        }}
                        accessibilityRole="button"
                        accessibilityState={{ selected: active }}
                        style={[
                          styles.chip,
                          {
                            borderColor: active ? colors.primaryAction : colors.borderStrong,
                            backgroundColor: active ? colors.primaryAction : colors.surfaceMuted,
                          },
                        ]}
                      >
                        <Text
                          style={[
                            styles.chipText,
                            { color: active ? colors.onPrimary : colors.text },
                            active && { fontWeight: '700' },
                          ]}
                        >
                          {p.label}
                        </Text>
                      </Pressable>
                    );
                  })}
                </View>
                <View style={styles.dateRow}>
                  <View style={{ flex: 1 }}>
                    <Input
                      label="Date début (AAAA-MM-JJ)"
                      value={startDate}
                      onChangeText={setStartDate}
                      placeholder="2026-01-01"
                    />
                  </View>
                  <View style={{ flex: 1 }}>
                    <Input
                      label="Date fin (AAAA-MM-JJ)"
                      value={endDate}
                      onChangeText={setEndDate}
                      placeholder="2026-12-31"
                    />
                  </View>
                </View>

                <Text style={[styles.label, { color: colors.text }]}>
                  Filtrer par catégorie (optionnel)
                </Text>
                <View style={styles.pillGrid}>
                  <Pressable
                    onPress={() => setSelectedCat('')}
                    style={[
                      styles.chip,
                      {
                        borderColor: !selectedCat ? colors.primaryAction : colors.borderStrong,
                        backgroundColor: !selectedCat ? colors.primaryAction : colors.surfaceMuted,
                      },
                    ]}
                  >
                    <Text
                      style={[
                        styles.chipText,
                        { color: !selectedCat ? colors.onPrimary : colors.text },
                      ]}
                    >
                      Toutes
                    </Text>
                  </Pressable>
                  {CATEGORIES.map((c) => {
                    const active = selectedCat === c.key;
                    return (
                      <Pressable
                        key={c.key}
                        onPress={() => setSelectedCat(c.key)}
                        style={[
                          styles.chip,
                          {
                            borderColor: active ? colors.primaryAction : colors.borderStrong,
                            backgroundColor: active ? colors.primaryAction : colors.surfaceMuted,
                          },
                        ]}
                      >
                        <Text
                          style={[
                            styles.chipText,
                            { color: active ? colors.onPrimary : colors.text },
                          ]}
                        >
                          {c.label}
                        </Text>
                      </Pressable>
                    );
                  })}
                </View>

                {items.length > 0 && (
                  <>
                    <Text style={[styles.label, { color: colors.text }]}>
                      Filtrer par produit (optionnel)
                    </Text>
                    <View style={styles.pillGrid}>
                      <Pressable
                        onPress={() => setSelectedItemID('')}
                        style={[
                          styles.chip,
                          {
                            borderColor: !selectedItemID ? colors.primaryAction : colors.borderStrong,
                            backgroundColor: !selectedItemID ? colors.primaryAction : colors.surfaceMuted,
                          },
                        ]}
                      >
                        <Text
                          style={[
                            styles.chipText,
                            { color: !selectedItemID ? colors.onPrimary : colors.text },
                          ]}
                        >
                          Tous
                        </Text>
                      </Pressable>
                      {items.slice(0, 12).map((it) => {
                        const active = String(selectedItemID) === String(it.itemID);
                        return (
                          <Pressable
                            key={it.itemID}
                            onPress={() => setSelectedItemID(String(it.itemID))}
                            style={[
                              styles.chip,
                              {
                                borderColor: active ? colors.primaryAction : colors.borderStrong,
                                backgroundColor: active ? colors.primaryAction : colors.surfaceMuted,
                              },
                            ]}
                          >
                            <Text
                              style={[
                                styles.chipText,
                                { color: active ? colors.onPrimary : colors.text },
                              ]}
                            >
                              {it.itemName}
                            </Text>
                          </Pressable>
                        );
                      })}
                    </View>
                  </>
                )}
              </View>
            )}

            {error ? (
              <Text
                style={[
                  styles.statusBox,
                  { color: colors.danger, backgroundColor: colors.dangerSoft },
                ]}
              >
                {error}
              </Text>
            ) : null}
            {successMsg ? (
              <Text
                style={[
                  styles.statusBox,
                  { color: colors.success, backgroundColor: colors.successSoft },
                ]}
              >
                {successMsg}
              </Text>
            ) : null}

            <Button
              title={exporting ? 'Préparation…' : 'Télécharger le fichier Excel'}
              onPress={handleExport}
              loading={exporting}
              variant="accent"
              size="lg"
              leftIcon={
                <Ionicons
                  name="download-outline"
                  size={18}
                  color={colors.bg === '#0B1220' ? '#0B1220' : colors.onPrimary}
                />
              }
            />
          </ScrollView>
        </View>
      </KeyboardAvoidingView>
    </Modal>
  );
}

const styles = StyleSheet.create({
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
  body: {
    paddingTop: spacing.md,
    paddingBottom: spacing.xl,
    gap: spacing.md,
  },
  label: {
    ...typography.caption,
    fontWeight: '700',
  },
  pillGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.xs + 2,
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
    fontWeight: '600',
  },
  scopeRow: {
    flexDirection: 'row',
    gap: spacing.sm,
  },
  scopeBtn: {
    flex: 1,
    minHeight: 42,
    borderRadius: radius.md,
    borderWidth: 1,
    alignItems: 'center',
    justifyContent: 'center',
  },
  scopeText: {
    ...typography.caption,
    fontWeight: '600',
  },
  filterBox: {
    borderWidth: 1,
    borderRadius: radius.md,
    padding: spacing.md,
    gap: spacing.sm,
  },
  dateRow: {
    flexDirection: 'row',
    gap: spacing.sm,
  },
  statusBox: {
    ...typography.caption,
    fontWeight: '600',
    padding: spacing.sm,
    borderRadius: radius.sm,
  },
});
