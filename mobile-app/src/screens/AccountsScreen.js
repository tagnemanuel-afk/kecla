import React, { useCallback, useEffect, useState } from 'react';
import { ActivityIndicator, RefreshControl, ScrollView, StyleSheet, Text, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { apiRequest } from '../api';
import { Badge, Button, Card, EmptyState, Input } from '../components';
import { spacing, typography, useTheme } from '../theme';
import { confirmAction, showNotice } from '../utils/confirm';
import { triggerNotification } from '../utils/feedback';

const EMPTY_FORM = { name: '', email: '', userID: '', password: '' };

function formatDate(value) {
  if (!value) return 'jamais';
  const d = new Date(value);
  return Number.isNaN(d.getTime()) ? '—' : d.toLocaleString('fr-FR', { dateStyle: 'short', timeStyle: 'short' });
}

/**
 * Gestion des comptes (administrateurs) : liste, création, activation / désactivation,
 * réinitialisation du mot de passe.
 */
export function AccountsScreen({ token, currentUser }) {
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
    };
    if (!payload.name || !payload.email || !payload.userID) {
      setFormError('Nom, email et identifiant sont requis.');
      return;
    }
    if (payload.password.length < 8) {
      setFormError('Le mot de passe doit contenir au moins 8 caractères.');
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
          Les comptes donnent accès au stock, à la caisse et aux factures.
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
              <Badge label={u.isActive ? 'Actif' : 'Désactivé'} variant={u.isActive ? 'success' : 'neutral'} />
            </View>

            {resetting ? (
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
    gap: spacing.sm,
  },
});
