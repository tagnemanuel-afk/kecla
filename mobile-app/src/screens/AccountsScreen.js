import React, { useCallback, useEffect, useState } from 'react';
import { ActivityIndicator, RefreshControl, ScrollView, StyleSheet, Text, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { apiRequest } from '../api';
import { Badge, Button, Card, ChoiceChips, EmptyState, Input } from '../components';
import { spacing, typography, useTheme } from '../theme';
import { confirmAction, showNotice } from '../utils/confirm';
import { triggerNotification } from '../utils/feedback';

const EMPTY_FORM = { name: '', email: '', userID: '', password: '', role: 'CAISSIER', locationID: null };
const ROLE_OPTIONS = [
  { key: 'CAISSIER', label: 'Caissier' },
  { key: 'ADMIN', label: 'Chef de dépôt' },
  { key: 'SUPER_ADMIN', label: 'Super admin' },
];
const ROLE_HINTS = {
  CAISSIER: 'Vend et consulte le stock de son dépôt. Ne modifie ni les prix ni le stock.',
  ADMIN: 'Gère son dépôt : caissiers, entrées et sorties de stock, transferts, export. Ne change pas les prix.',
  SUPER_ADMIN: 'Accès à tout : tous les dépôts, produits, prix, chefs de dépôt.',
};
const roleLabel = (role) => ROLE_OPTIONS.find((r) => r.key === role)?.label || 'Caissier';
const needsLocation = (role) => role !== 'SUPER_ADMIN';

function formatDate(value) {
  if (!value) return 'jamais';
  const d = new Date(value);
  return Number.isNaN(d.getTime()) ? '—' : d.toLocaleString('fr-FR', { dateStyle: 'short', timeStyle: 'short' });
}

/**
 * Gestion des comptes (administrateurs) : liste, création, activation / désactivation,
 * réinitialisation du mot de passe.
 */
export function AccountsScreen({ token, currentUser, locations = [] }) {
  // Le super admin choisit rôle et dépôt ; un chef de dépôt ne crée que des caissiers chez lui.
  const isSuper = currentUser?.role === 'SUPER_ADMIN';
  const openLocations = locations.filter((l) => l.isActive);
  const locationOptions = openLocations.map((l) => ({ key: l.locationID, label: l.locationName }));
  const defaultLocation = openLocations[0]?.locationID ?? null;
  const { colors } = useTheme();
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [error, setError] = useState('');

  const [showForm, setShowForm] = useState(false);
  const [form, setForm] = useState(EMPTY_FORM);
  const [formError, setFormError] = useState('');
  const [creating, setCreating] = useState(false);

  const [busyId, setBusyId] = useState(null);
  const [resetId, setResetId] = useState(null);
  const [resetPassword, setResetPassword] = useState('');
  const [roleEditId, setRoleEditId] = useState(null);
  const [roleDraft, setRoleDraft] = useState({ role: 'CAISSIER', locationID: null });

  const load = useCallback(async () => {
    setError('');
    try {
      const data = await apiRequest('/api/users', { token });
      setUsers(Array.isArray(data.users) ? data.users : []);
    } catch (err) {
      if (err.status !== 401) setError(err.message);
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, [token]);

  useEffect(() => {
    load();
  }, [load]);

  function updateForm(key, value) {
    setForm((f) => ({ ...f, [key]: value }));
    setFormError('');
  }

  async function createUser() {
    const payload = {
      name: form.name.trim(),
      email: form.email.trim(),
      userID: form.userID.trim(),
      password: form.password,
      role: isSuper ? form.role : 'CAISSIER',
      locationID: !isSuper ? undefined : needsLocation(form.role) ? form.locationID ?? defaultLocation : undefined,
    };
    if (!payload.name || !payload.email || !payload.userID) {
      setFormError('Nom, email et identifiant sont requis.');
      return;
    }
    if (payload.password.length < 8) {
      setFormError('Le mot de passe doit contenir au moins 8 caractères.');
      return;
    }
    if (isSuper && needsLocation(payload.role) && !payload.locationID) {
      setFormError('Choisissez le dépôt de ce compte.');
      return;
    }
    setCreating(true);
    try {
      await apiRequest('/api/auth/register', { method: 'POST', token, body: payload });
      triggerNotification('success');
      setForm(EMPTY_FORM);
      setShowForm(false);
      showNotice('Compte créé', `${payload.name} peut maintenant se connecter avec l'identifiant « ${payload.userID} ».`);
      load();
    } catch (err) {
      triggerNotification('error');
      setFormError(err.message);
    } finally {
      setCreating(false);
    }
  }

  async function toggleActive(u) {
    const next = !u.isActive;
    if (!next) {
      const ok = await confirmAction(
        'Désactiver le compte',
        `${u.name} ne pourra plus se connecter, et sa session en cours sera coupée.`,
        'Désactiver'
      );
      if (!ok) return;
    }
    setBusyId(u.adminID);
    try {
      const data = await apiRequest(`/api/users/${u.adminID}`, { method: 'PATCH', token, body: { isActive: next } });
      setUsers((list) => list.map((x) => (x.adminID === u.adminID ? data.user : x)));
      triggerNotification('success');
    } catch (err) {
      triggerNotification('error');
      showNotice('Erreur', err.message);
    } finally {
      setBusyId(null);
    }
  }

  async function saveRole(u) {
    const body = { role: roleDraft.role };
    if (needsLocation(roleDraft.role)) body.locationID = roleDraft.locationID ?? defaultLocation;
    setBusyId(u.adminID);
    try {
      const data = await apiRequest(`/api/users/${u.adminID}`, { method: 'PATCH', token, body });
      setUsers((list) => list.map((x) => (x.adminID === u.adminID ? data.user : x)));
      triggerNotification('success');
      setRoleEditId(null);
    } catch (err) {
      triggerNotification('error');
      showNotice('Erreur', err.message);
    } finally {
      setBusyId(null);
    }
  }

  async function saveResetPassword(u) {
    if (resetPassword.length < 8) {
      showNotice('Mot de passe trop court', 'Au moins 8 caractères.');
      return;
    }
    setBusyId(u.adminID);
    try {
      await apiRequest(`/api/users/${u.adminID}`, { method: 'PATCH', token, body: { password: resetPassword } });
      triggerNotification('success');
      showNotice('Mot de passe modifié', `Communiquez le nouveau mot de passe à ${u.name}.`);
      setResetId(null);
      setResetPassword('');
    } catch (err) {
      triggerNotification('error');
      showNotice('Erreur', err.message);
    } finally {
      setBusyId(null);
    }
  }

  if (loading) {
    return (
      <View style={styles.center}>
        <ActivityIndicator size="large" color={colors.primary} />
      </View>
    );
  }

  return (
    <ScrollView
      contentContainerStyle={styles.content}
      keyboardShouldPersistTaps="handled"
      refreshControl={
        <RefreshControl
          refreshing={refreshing}
          onRefresh={() => {
            setRefreshing(true);
            load();
          }}
          colors={[colors.primaryAction]}
          tintColor={colors.primary}
        />
      }
    >
      <View style={styles.topRow}>
        <Text style={[styles.intro, { color: colors.textSecondary }]}>
          Créez un compte pour chaque personne. Un caissier ne voit que son dépôt.
        </Text>
        {!showForm && (
          <Button
            title="Nouveau compte"
            onPress={() => setShowForm(true)}
            leftIcon={<Ionicons name="person-add-outline" size={16} color={colors.onPrimary} />}
          />
        )}
      </View>

      {showForm && (
        <Card style={styles.formCard}>
          <Text style={[styles.cardTitle, { color: colors.text }]}>Créer un compte</Text>
          <Input label="Nom complet" value={form.name} onChangeText={(v) => updateForm('name', v)} placeholder="Ex : Paul Mbarga" />
          <Input
            label="Email"
            value={form.email}
            onChangeText={(v) => updateForm('email', v)}
            placeholder="paul@exemple.cm"
            keyboardType="email-address"
            autoCapitalize="none"
          />
          <Input
            label="Identifiant de connexion"
            value={form.userID}
            onChangeText={(v) => updateForm('userID', v)}
            placeholder="Ex : paul"
            autoCapitalize="none"
            autoCorrect={false}
          />
          <Input
            label="Mot de passe provisoire"
            value={form.password}
            onChangeText={(v) => updateForm('password', v)}
            placeholder="Min. 8 caractères"
            secureTextEntry
            autoCapitalize="none"
          />
          {isSuper ? (
            <>
              <ChoiceChips label="Rôle" options={ROLE_OPTIONS} value={form.role} onChange={(v) => updateForm('role', v)} />
              <Text style={[styles.hint, { color: colors.textMuted }]}>{ROLE_HINTS[form.role]}</Text>
            </>
          ) : (
            <Text style={[styles.hint, { color: colors.textMuted }]}>
              Le compte sera un caissier de {currentUser?.locationName || 'votre dépôt'}.
            </Text>
          )}
          {isSuper && needsLocation(form.role) && locationOptions.length > 0 ? (
            <ChoiceChips
              label="Dépôt"
              options={locationOptions}
              value={form.locationID ?? defaultLocation}
              onChange={(v) => updateForm('locationID', v)}
            />
          ) : null}
          {formError ? <Text style={[styles.error, { color: colors.danger }]}>{formError}</Text> : null}
          <View style={styles.formActions}>
            <Button
              title="Annuler"
              variant="ghost"
              onPress={() => {
                setShowForm(false);
                setForm(EMPTY_FORM);
                setFormError('');
              }}
              style={styles.flex}
            />
            <Button title="Créer le compte" onPress={createUser} loading={creating} style={styles.flex} />
          </View>
        </Card>
      )}

      {error ? (
        <EmptyState icon="alert-circle-outline" title="Chargement impossible" description={error} actionLabel="Réessayer" onAction={load} />
      ) : null}

      {users.map((u) => {
        const isMe = Number(u.adminID) === Number(currentUser?.adminID);
        const resetting = resetId === u.adminID;
        return (
          <Card key={u.adminID} style={[styles.userCard, !u.isActive && { opacity: 0.7 }]}>
            <View style={styles.userTop}>
              <View style={[styles.avatar, { backgroundColor: colors.primarySoft }]}>
                <Ionicons name="person-outline" size={18} color={colors.primary} />
              </View>
              <View style={styles.userInfo}>
                <Text style={[styles.userName, { color: colors.text }]} numberOfLines={1}>
                  {u.name}
                  {isMe ? ' (vous)' : ''}
                </Text>
                <Text style={[styles.meta, { color: colors.textMuted }]} numberOfLines={1}>
                  {u.userID} • {u.email}
                </Text>
                <Text style={[styles.meta, { color: colors.textMuted }]}>Dernière connexion : {formatDate(u.lastLogin)}</Text>
              </View>
              <View style={styles.badges}>
                <Badge label={roleLabel(u.role)} variant={u.role === 'CAISSIER' ? 'neutral' : 'primary'} />
                {!u.isActive ? <Badge label="Désactivé" variant="danger" /> : null}
              </View>
            </View>
            {needsLocation(u.role) && u.locationName ? (
              <View style={styles.locRow}>
                <Ionicons name="business-outline" size={14} color={colors.textMuted} />
                <Text style={[styles.meta, { color: colors.textSecondary }]}>{u.locationName}</Text>
              </View>
            ) : null}

            {roleEditId === u.adminID ? (
              <View>
                <ChoiceChips
                  label="Rôle"
                  options={ROLE_OPTIONS}
                  value={roleDraft.role}
                  onChange={(v) => setRoleDraft((d) => ({ ...d, role: v }))}
                />
                {needsLocation(roleDraft.role) && locationOptions.length > 0 ? (
                  <ChoiceChips
                    label="Dépôt"
                    options={locationOptions}
                    value={roleDraft.locationID ?? defaultLocation}
                    onChange={(v) => setRoleDraft((d) => ({ ...d, locationID: v }))}
                  />
                ) : null}
                <View style={styles.formActions}>
                  <Button title="Annuler" variant="ghost" onPress={() => setRoleEditId(null)} style={styles.flex} />
                  <Button title="Enregistrer" onPress={() => saveRole(u)} loading={busyId === u.adminID} style={styles.flex} />
                </View>
              </View>
            ) : resetting ? (
              <View>
                <Input
                  label="Nouveau mot de passe"
                  value={resetPassword}
                  onChangeText={setResetPassword}
                  placeholder="Min. 8 caractères"
                  secureTextEntry
                  autoCapitalize="none"
                  autoFocus
                />
                <View style={styles.formActions}>
                  <Button
                    title="Annuler"
                    variant="ghost"
                    onPress={() => {
                      setResetId(null);
                      setResetPassword('');
                    }}
                    style={styles.flex}
                  />
                  <Button
                    title="Enregistrer"
                    onPress={() => saveResetPassword(u)}
                    loading={busyId === u.adminID}
                    style={styles.flex}
                  />
                </View>
              </View>
            ) : (
              <View style={styles.userActions}>
                {!isMe && isSuper && (
                  <Button
                    title="Rôle"
                    variant="secondary"
                    onPress={() => {
                      setRoleEditId(u.adminID);
                      setRoleDraft({ role: u.role, locationID: u.locationID ?? defaultLocation });
                    }}
                    leftIcon={<Ionicons name="shield-outline" size={15} color={colors.primary} />}
                    style={styles.flex}
                  />
                )}
                <Button
                  title="Mot de passe"
                  variant="secondary"
                  onPress={() => {
                    setResetId(u.adminID);
                    setResetPassword('');
                  }}
                  leftIcon={<Ionicons name="key-outline" size={15} color={colors.primary} />}
                  style={styles.flex}
                />
                {!isMe && (
                  <Button
                    title={u.isActive ? 'Désactiver' : 'Réactiver'}
                    variant={u.isActive ? 'ghost' : 'accent'}
                    onPress={() => toggleActive(u)}
                    loading={busyId === u.adminID}
                    style={styles.flex}
                    textStyle={u.isActive ? { color: colors.danger } : undefined}
                  />
                )}
              </View>
            )}
          </Card>
        );
      })}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  center: { flex: 1, alignItems: 'center', justifyContent: 'center' },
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
  formCard: {
    gap: spacing.xs,
  },
  cardTitle: {
    ...typography.headline,
    marginBottom: spacing.sm,
  },
  error: {
    ...typography.caption,
    marginBottom: spacing.sm,
  },
  formActions: {
    flexDirection: 'row',
    gap: spacing.sm,
  },
  flex: { flex: 1 },
  userCard: {
    gap: spacing.md,
  },
  userTop: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.md,
  },
  avatar: {
    width: 38,
    height: 38,
    borderRadius: 19,
    alignItems: 'center',
    justifyContent: 'center',
  },
  userInfo: {
    flex: 1,
    minWidth: 0,
  },
  userName: {
    ...typography.headline,
  },
  meta: {
    ...typography.caption,
  },
  userActions: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.sm,
  },
  badges: {
    alignItems: 'flex-end',
    gap: spacing.xs,
  },
  locRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.xs,
  },
  hint: {
    ...typography.caption,
    marginTop: -spacing.xs,
    marginBottom: spacing.md,
  },
});
