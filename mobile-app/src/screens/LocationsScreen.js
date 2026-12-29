import React, { useState } from 'react';
import { RefreshControl, ScrollView, StyleSheet, Text, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { apiRequest } from '../api';
import { Badge, Button, Card, Input } from '../components';
import { spacing, typography, useTheme } from '../theme';
import { confirmAction, showNotice } from '../utils/confirm';
import { triggerNotification } from '../utils/feedback';

const EMPTY = { locationName: '', address: '', phone: '' };

function LocationForm({ initial, submitLabel, onSubmit, onCancel }) {
  const { colors } = useTheme();
  const [form, setForm] = useState(initial);
  const [error, setError] = useState('');
  const [saving, setSaving] = useState(false);

  const set = (k) => (v) => {
    setForm((f) => ({ ...f, [k]: v }));
    setError('');
  };

  async function submit() {
    if (!form.locationName.trim()) {
      setError('Le nom du dépôt est obligatoire.');
      return;
    }
    setSaving(true);
    try {
      await onSubmit({
        locationName: form.locationName.trim(),
        address: form.address.trim(),
        phone: form.phone.trim(),
      });
    } catch (err) {
      setError(err.message);
    } finally {
      setSaving(false);
    }
  }

  return (
    <View>
      <Input label="Nom du dépôt" value={form.locationName} onChangeText={set('locationName')} placeholder="Ex : Dépôt Mvan" />
      <Input label="Adresse (facultatif)" value={form.address} onChangeText={set('address')} placeholder="Quartier, ville" />
      <Input
        label="Téléphone (facultatif)"
        value={form.phone}
        onChangeText={set('phone')}
        placeholder="Ex : 6 90 00 00 00"
        keyboardType="phone-pad"
      />
      {error ? <Text style={[styles.error, { color: colors.danger }]}>{error}</Text> : null}
      <View style={styles.actions}>
        <Button title="Annuler" variant="ghost" onPress={onCancel} style={styles.flex} />
        <Button title={submitLabel} onPress={submit} loading={saving} style={styles.flex} />
      </View>
    </View>
  );
}

/**
 * Dépôts : création, modification, fermeture / réouverture (gérant).
 */
export function LocationsScreen({ token, locations, onChanged }) {
  const { colors } = useTheme();
  const [creating, setCreating] = useState(false);
  const [editingId, setEditingId] = useState(null);
  const [busyId, setBusyId] = useState(null);
  const [refreshing, setRefreshing] = useState(false);

  async function create(data) {
    await apiRequest('/api/locations', { method: 'POST', token, body: data });
    triggerNotification('success');
    setCreating(false);
    await onChanged();
  }

  async function update(id, data) {
    await apiRequest(`/api/locations/${id}`, { method: 'PATCH', token, body: data });
    triggerNotification('success');
    setEditingId(null);
    await onChanged();
  }

  async function toggle(loc) {
    if (loc.isActive) {
      const ok = await confirmAction(
        'Fermer le dépôt',
        `${loc.locationName} n'apparaîtra plus à la caisse ni dans les choix de dépôt. Son historique est conservé.`,
        'Fermer'
      );
      if (!ok) return;
    }
    setBusyId(loc.locationID);
    try {
      await apiRequest(`/api/locations/${loc.locationID}`, { method: 'PATCH', token, body: { isActive: !loc.isActive } });
      triggerNotification('success');
      await onChanged();
    } catch (err) {
      triggerNotification('error');
      showNotice('Action impossible', err.message);
    } finally {
      setBusyId(null);
    }
  }

  return (
    <ScrollView
      contentContainerStyle={styles.content}
      keyboardShouldPersistTaps="handled"
      refreshControl={
        <RefreshControl
          refreshing={refreshing}
          onRefresh={async () => {
            setRefreshing(true);
            await onChanged();
            setRefreshing(false);
          }}
          colors={[colors.primaryAction]}
          tintColor={colors.primary}
        />
      }
    >
      <View style={styles.topRow}>
        <Text style={[styles.intro, { color: colors.textSecondary }]}>
          Chaque dépôt a son propre stock et ses ventes. Les produits et les prix sont communs.
        </Text>
        {!creating && (
          <Button
            title="Nouveau dépôt"
            onPress={() => setCreating(true)}
            leftIcon={<Ionicons name="add" size={18} color={colors.onPrimary} />}
          />
        )}
      </View>

      {creating && (
        <Card>
          <Text style={[styles.cardTitle, { color: colors.text }]}>Nouveau dépôt</Text>
          <LocationForm initial={EMPTY} submitLabel="Créer" onSubmit={create} onCancel={() => setCreating(false)} />
        </Card>
      )}

      {locations.map((loc) => (
        <Card key={loc.locationID} style={[styles.locCard, !loc.isActive && { opacity: 0.7 }]}>
          {editingId === loc.locationID ? (
            <LocationForm
              initial={{ locationName: loc.locationName, address: loc.address || '', phone: loc.phone || '' }}
              submitLabel="Enregistrer"
              onSubmit={(data) => update(loc.locationID, data)}
              onCancel={() => setEditingId(null)}
            />
          ) : (
            <>
              <View style={styles.locTop}>
                <View style={[styles.icon, { backgroundColor: colors.primarySoft }]}>
                  <Ionicons name="business-outline" size={20} color={colors.primary} />
                </View>
                <View style={styles.flex}>
                  <Text style={[styles.locName, { color: colors.text }]} numberOfLines={1}>
                    {loc.locationName}
                  </Text>
                  {loc.address ? (
                    <Text style={[styles.meta, { color: colors.textMuted }]} numberOfLines={1}>
                      {loc.address}
                      {loc.phone ? ` • ${loc.phone}` : ''}
                    </Text>
                  ) : loc.phone ? (
                    <Text style={[styles.meta, { color: colors.textMuted }]}>{loc.phone}</Text>
                  ) : null}
                </View>
                <Badge label={loc.isActive ? 'Ouvert' : 'Fermé'} variant={loc.isActive ? 'success' : 'neutral'} />
              </View>
              <View style={styles.stats}>
                <Text style={[styles.stat, { color: colors.textSecondary }]}>
                  <Text style={[styles.statNum, { color: colors.text }]}>{loc.totalUnits}</Text> unités en stock
                </Text>
                <Text style={[styles.stat, { color: colors.textSecondary }]}>
                  <Text style={[styles.statNum, { color: colors.text }]}>{loc.staffCount}</Text> {loc.staffCount > 1 ? 'caissiers' : 'caissier'}
                </Text>
              </View>
              <View style={styles.actions}>
                <Button
                  title="Modifier"
                  variant="secondary"
                  onPress={() => setEditingId(loc.locationID)}
                  leftIcon={<Ionicons name="create-outline" size={15} color={colors.primary} />}
                  style={styles.flex}
                />
                <Button
                  title={loc.isActive ? 'Fermer' : 'Rouvrir'}
                  variant={loc.isActive ? 'ghost' : 'accent'}
                  onPress={() => toggle(loc)}
                  loading={busyId === loc.locationID}
                  textStyle={loc.isActive ? { color: colors.danger } : undefined}
                  style={styles.flex}
                />
              </View>
            </>
          )}
        </Card>
      ))}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  content: {
    padding: spacing.lg,
    paddingBottom: spacing['3xl'],
    gap: spacing.md,
  },
  topRow: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: spacing.sm,
  },
  intro: {
    ...typography.body,
    flex: 1,
    minWidth: 200,
  },
  cardTitle: {
    ...typography.headline,
    marginBottom: spacing.md,
  },
  error: {
    ...typography.caption,
    marginBottom: spacing.sm,
  },
  actions: {
    flexDirection: 'row',
    gap: spacing.sm,
  },
  flex: { flex: 1, minWidth: 0 },
  locCard: {
    gap: spacing.md,
  },
  locTop: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.md,
  },
  icon: {
    width: 40,
    height: 40,
    borderRadius: 10,
    alignItems: 'center',
    justifyContent: 'center',
  },
  locName: {
    ...typography.headline,
  },
  meta: {
    ...typography.caption,
    marginTop: 2,
  },
  stats: {
    flexDirection: 'row',
    gap: spacing.lg,
  },
  stat: {
    ...typography.caption,
  },
  statNum: {
    ...typography.headline,
  },
});
