import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { Icon } from './Icon';
import { Button } from './Button';
import { useInstallPrompt } from '../utils/pwa';
import { font, radius, spacing, typography, useTheme } from '../theme';

/** Proposition d'installer l'app sur l'écran d'accueil (web uniquement ; rien si déjà installée). */
export function InstallAppCard({ compact = false, style }) {
  const { colors } = useTheme();
  const { can, ios, install } = useInstallPrompt();
  if (!can && !ios) return null;

  return (
    <View style={[styles.box, { backgroundColor: colors.primarySoft, borderColor: colors.border }, style]}>
      <View style={[styles.iconWrap, { backgroundColor: colors.surface }]}>
        <Icon name="download-outline" size={20} color={colors.primary} />
      </View>
      <View style={styles.text}>
        <Text style={[styles.title, { color: colors.text }]}>Installer l’application</Text>
        {ios ? (
          <Text style={[styles.desc, { color: colors.textSecondary }]}>
            Dans Safari, touchez le bouton Partager, puis « Sur l’écran d’accueil ».
          </Text>
        ) : !compact ? (
          <Text style={[styles.desc, { color: colors.textSecondary }]}>
            KECLA s’ouvrira en plein écran depuis l’écran d’accueil, comme une application.
          </Text>
        ) : null}
      </View>
      {can ? <Button title="Installer" size="sm" onPress={install} /> : null}
    </View>
  );
}

const styles = StyleSheet.create({
  box: { flexDirection: 'row', alignItems: 'center', gap: spacing.md, borderWidth: 1, borderRadius: radius.lg, padding: spacing.md },
  iconWrap: { width: 40, height: 40, borderRadius: radius.md, alignItems: 'center', justifyContent: 'center' },
  text: { flex: 1, minWidth: 0 },
  title: { ...typography.callout, ...font('600') },
  desc: { ...typography.caption, marginTop: 2 },
});
