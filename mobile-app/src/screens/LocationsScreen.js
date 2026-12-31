import React, { useState } from 'react';
import { RefreshControl, ScrollView, StyleSheet, Text, View } from 'react-native';
import { Icon } from '../components/Icon';
import { apiRequest } from '../api';
import { Badge, Button, Card, Input } from '../components';
import { spacing, typography, useTheme } from '../theme';
import { confirmAction, showNotice } from '../utils/confirm';
import { triggerNotification } from '../utils/feedback';

function formatDate(value) {
  if (!value) return 'Date inconnue';
  const d = new Date(value);
  return Number.isNaN(d.getTime()) ? 'Date inconnue' : d.toLocaleDateString('fr-FR');
}

export const EMPTY_LOCATION = { locationName: '', address: '', phone: '' };

export function LocationForm({ initial, submitLabel, onSubmit, onCancel }) {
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
      <Input label="Nom du dépôt" value={form.locationName} onChangeText={set('locationName')} placeholder="Ex : Dépôt Chez Maman" />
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
        {onCancel ? <Button title="Annuler" variant="ghost" onPress={onCancel} style={styles.flex} /> : null}
        <Button title={submitLabel} onPress={submit} loading={saving} style={styles.flex} />
      </View>
    </View>
  );
}

/**
 * Dépôts.
 *  - Super admin : la liste de tous les dépôts (sans leur stock ni leurs ventes), avec suspension / réactivation.
 *  - Administrateur : son dépôt, dont il peut changer le nom, l'adresse et le téléphone.
 */
export function LocationsScreen({ token, locations, onChanged, isSuper }) {
  const { colors } = useTheme();
  const [editingId, setEditingId] = useState(null);
  const [busyId, setBusyId] = useState(null);
  const [refreshing, setRefreshing] = useState(false);

  async function update(id, data) {
    await apiRequest(`/api/locations/${id}`, { method: 'PATCH', token, body: data });
    triggerNotification('success');
    setEditingId(null);
    await onChanged();
  }

  async function toggle(loc) {
    if (loc.isActive) {
      const ok = await confirmAction(
        'Suspendre le dépôt',
        `Personne de ${loc.locationName} ne pourra plus se connecter tant que le dépôt est suspendu. Ses données sont conservées.`,
        'Suspendre'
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
      <Text style={[styles.intro, { color: colors.textSecondary }]}>
        {isSuper
          ? `${locations.length} ${locations.length > 1 ? 'dépôts utilisent' : 'dépôt utilise'} l’application. Chacun ne voit que ses propres produits, son stock et ses ventes.`
          : 'Les informations de votre dépôt apparaissent sur vos factures.'}
      </Text>

      {isSuper && locations.length === 0 ? (
        <Card>
          <Text style={[styles.meta, { color: colors.textSecondary }]}>
            Aucun dépôt pour l’instant. Créez un compte administrateur dans « Comptes » : il créera son dépôt à sa première connexion.
          </Text>
        </Card>
      ) : null}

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
                <View style={[styles.icon, { backgroundColor: colors.surfaceMuted }]}>
                  <Icon name="business-outline" size={20} color={colors.textSecondary} />
                </View>
                <View style={styles.flex}>
                  <Text style={[styles.locName, { color: colors.text }]} numberOfLines={1}>
                    {loc.locationName}
                  </Text>
                  {loc.address || loc.phone ? (
                    <Text style={[styles.meta, { color: colors.textMuted }]} numberOfLines={2}>
                      {[loc.address, loc.phone].filter(Boolean).join(' • ')}
                    </Text>
                  ) : null}
                </View>
                <Badge label={loc.isActive ? 'Actif' : 'Suspendu'} variant={loc.isActive ? 'success' : 'danger'} />
              </View>
              {isSuper ? (
                <View style={styles.details}>
                  <Text style={[styles.meta, { color: colors.textSecondary }]}>
                    Administrateur : {loc.admins?.length ? loc.admins.map((a) => a.name).join(', ') : 'aucun'}
                  </Text>
                  <Text style={[styles.meta, { color: colors.textSecondary }]}>
                    {loc.staffCount} {loc.staffCount > 1 ? 'comptes actifs' : 'compte actif'} • créé le {formatDate(loc.createdDate)}
                  </Text>
                </View>
              ) : (
                <View style={styles.stats}>
                  <Text style={[styles.stat, { color: colors.textSecondary }]}>
                    <Text style={[styles.statNum, { color: colors.text }]}>{loc.totalUnits}</Text> unités en stock
                  </Text>
                  <Text style={[styles.stat, { color: colors.textSecondary }]}>
                    <Text style={[styles.statNum, { color: colors.text }]}>{loc.staffCount}</Text>{' '}
                    {loc.staffCount > 1 ? 'personnes' : 'personne'}
                  </Text>
                </View>
              )}
              <View style={styles.actions}>
                {isSuper ? (
                  <Button
                    title={loc.isActive ? 'Suspendre' : 'Réactiver'}
                    variant={loc.isActive ? 'ghost' : 'accent'}
                    onPress={() => toggle(loc)}
                    loading={busyId === loc.locationID}
                    textStyle={loc.isActive ? { color: colors.danger } : undefined}
                    style={styles.flex}
                  />
                ) : (
                  <Button
                    title="Modifier"
                    variant="secondary"
                    onPress={() => setEditingId(loc.locationID)}
                    leftIcon={<Icon name="create-outline" size={15} color={colors.primary} />}
                    style={styles.flex}
                  />
                )}
              </View>
            </>
          )}
        </Card>
      ))}
    </ScrollView>
  );
}

/** Première connexion d'un administrateur : il crée son dépôt. */
export function CreateDepotScreen({ token, user, onCreated, onLogout }) {
  const { colors } = useTheme();
  async function create(data) {
    await apiRequest('/api/locations', { method: 'POST', token, body: data });
    triggerNotification('success');
    await onCreated();
  }
  return (
    <ScrollView contentContainerStyle={[styles.content, styles.createWrap]} keyboardShouldPersistTaps="handled">
      <Text style={[styles.createTitle, { color: colors.text }]}>Bienvenue {user?.name || ''}</Text>
      <Text style={[styles.intro, { color: colors.textSecondary }]}>
        Créez votre dépôt pour commencer. Vous serez seul à le voir, avec les caissiers et magasiniers que vous ajouterez.
      </Text>
      <Card>
        <LocationForm initial={EMPTY_LOCATION} submitLabel="Créer mon dépôt" onSubmit={create} />
      </Card>
      <Button title="Déconnexion" variant="ghost" onPress={onLogout} />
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
  details: {
    gap: 2,
  },
  createWrap: {
    maxWidth: 520,
    width: '100%',
    alignSelf: 'center',
    paddingTop: spacing['2xl'],
  },
  createTitle: {
    ...typography.display,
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
