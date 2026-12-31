import React from 'react';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { Icon } from '../components/Icon';
import { Card, InstallAppCard, ThemeSelector } from '../components';
import { radius, spacing, typography, useTheme } from '../theme';

function SettingsRow({ icon, label, hint, onPress, danger }) {
  const { colors } = useTheme();
  const tint = danger ? colors.danger : colors.primary;
  return (
    <Pressable
      onPress={onPress}
      accessibilityRole="button"
      android_ripple={{ color: colors.ripple }}
      style={({ pressed }) => [styles.row, { borderColor: colors.border }, pressed && { opacity: 0.7 }]}
    >
      <View style={[styles.rowIcon, { backgroundColor: danger ? colors.dangerSoft : colors.primarySoft }]}>
        <Icon name={icon} size={18} color={tint} />
      </View>
      <View style={styles.rowText}>
        <Text style={[styles.rowLabel, { color: danger ? colors.danger : colors.text }]}>{label}</Text>
        {hint ? <Text style={[styles.rowHint, { color: colors.textMuted }]}>{hint}</Text> : null}
      </View>
      {!danger && <Icon name="chevron-forward" size={18} color={colors.textMuted} />}
    </Pressable>
  );
}

/**
 * Réglages : profil, thème, export Excel, gestion des comptes, déconnexion.
 */
export function SettingsScreen({ user, onExport, onOpenAccounts, onOpenLocations, onLogout }) {
  const { colors } = useTheme();
  const isSuper = user?.role === 'SUPER_ADMIN';
  const isAdmin = isSuper || user?.role === 'ADMIN';
  const roleName =
    { SUPER_ADMIN: 'Super admin', ADMIN: 'Administrateur', MAGASINIER: 'Magasinier' }[user?.role] || 'Caissier';

  return (
    <ScrollView contentContainerStyle={styles.content}>
      <Card style={styles.profile}>
        <View style={[styles.avatar, { backgroundColor: colors.primaryAction }]}>
          <Text style={[styles.avatarText, { color: colors.onPrimary }]}>
            {(user?.name || '?').trim().charAt(0).toUpperCase()}
          </Text>
        </View>
        <View style={styles.rowText}>
          <Text style={[styles.profileName, { color: colors.text }]} numberOfLines={1}>
            {user?.name}
          </Text>
          <Text style={[styles.rowHint, { color: colors.textMuted }]} numberOfLines={1}>
            {roleName}
            {!isSuper && user?.locationName ? ` • ${user.locationName}` : ''} • {user?.userID}
          </Text>
        </View>
      </Card>

      <Text style={[styles.section, { color: colors.textMuted }]}>Apparence</Text>
      <Card>
        <ThemeSelector />
      </Card>
      <InstallAppCard style={{ marginTop: 12 }} />

      {isAdmin ? (
        <>
          <Text style={[styles.section, { color: colors.textMuted }]}>Gestion</Text>
          <Card padded={false} style={styles.group}>
            <SettingsRow
              icon="business-outline"
              label={isSuper ? 'Dépôts' : 'Mon dépôt'}
              hint={isSuper ? 'Tous les dépôts, suspendre ou réactiver' : 'Nom, adresse et téléphone du dépôt'}
              onPress={onOpenLocations}
            />
            <SettingsRow
              icon="people-outline"
              label={isSuper ? 'Administrateurs' : 'Comptes du dépôt'}
              hint={
                isSuper
                  ? 'Donner un accès, suspendre, changer un mot de passe'
                  : 'Caissiers, magasiniers, administrateurs'
              }
              onPress={onOpenAccounts}
            />
            {!isSuper ? (
              <SettingsRow
                icon="download-outline"
                label="Exporter vers Excel"
                hint="Stock, ventes et mouvements (.xlsx)"
                onPress={onExport}
              />
            ) : null}
          </Card>
        </>
      ) : null}

      <Card padded={false} style={styles.group}>
        <SettingsRow icon="log-out-outline" label="Déconnexion" onPress={onLogout} danger />
      </Card>

      <Text style={[styles.footer, { color: colors.textMuted }]}>KECLA • gestion de stock et caisse</Text>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  content: {
    padding: spacing.lg,
    paddingBottom: spacing['3xl'],
    gap: spacing.sm,
  },
  profile: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.md,
  },
  avatar: {
    width: 44,
    height: 44,
    borderRadius: 22,
    alignItems: 'center',
    justifyContent: 'center',
  },
  avatarText: {
    ...typography.title1,
  },
  profileName: {
    ...typography.title2,
  },
  section: {
    ...typography.overline,
    marginTop: spacing.md,
    marginLeft: spacing.xs,
  },
  group: {
    overflow: 'hidden',
  },
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.md,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.md,
    minHeight: 56,
    borderBottomWidth: StyleSheet.hairlineWidth,
  },
  rowIcon: {
    width: 34,
    height: 34,
    borderRadius: radius.md,
    alignItems: 'center',
    justifyContent: 'center',
  },
  rowText: {
    flex: 1,
    minWidth: 0,
  },
  rowLabel: {
    ...typography.headline,
  },
  rowHint: {
    ...typography.caption,
    marginTop: 2,
  },
  footer: {
    ...typography.caption,
    textAlign: 'center',
    marginTop: spacing.lg,
  },
});
