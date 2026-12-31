import React from 'react';
import {
  Image,
  KeyboardAvoidingView,
  Platform,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  View,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { StatusBar } from 'expo-status-bar';
import { Button, Card, InstallAppCard, Input, ThemeSelector } from '../components';
import { CAN_EDIT_SERVER_URL } from '../api';
import { font, radius, spacing, typography, useTheme } from '../theme';

/**
 * Écran de connexion / création du premier compte.
 */
export function AuthScreen({
  authMode,
  setAuthMode,
  name,
  setName,
  email,
  setEmail,
  userID,
  setUserID,
  password,
  setPassword,
  setupCode,
  setSetupCode,
  serverUrl,
  setServerUrl,
  authLoading,
  authError,
  setAuthError,
  onSubmit,
}) {
  const { colors, isDark } = useTheme();

  return (
    <SafeAreaView style={[styles.safe, { backgroundColor: colors.bg }]}>
      <StatusBar style={isDark ? 'light' : 'dark'} />
      <KeyboardAvoidingView
        style={styles.flex1}
        behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
      >
        <ScrollView
          contentContainerStyle={styles.container}
          keyboardShouldPersistTaps="handled"
        >
          <Card elevated style={styles.card}>
            <View style={styles.logoWrap}>
              <Image
                source={require('../../assets/logo.png')}
                style={styles.logoImage}
                resizeMode="contain"
                accessibilityLabel="Logo KECLA SARL"
              />
            </View>
            <Text style={[styles.title, { color: colors.text }]}>KECLA SARL</Text>
            <Text style={[styles.subtitle, { color: colors.textMuted }]}>
              Gestion de stock et caisse pour dépôts de boissons
            </Text>

            {authError ? (
              <Text
                style={[
                  styles.errorBox,
                  { color: colors.danger, backgroundColor: colors.dangerSoft },
                ]}
              >
                {authError}
              </Text>
            ) : null}

            {authMode === 'register' && (
              <>
                <Input
                  label="Nom complet"
                  value={name}
                  onChangeText={setName}
                  placeholder="Ex : Jean Mbarga"
                />
                <Input
                  label="Email"
                  value={email}
                  onChangeText={setEmail}
                  placeholder="contact@keclasarl.cm"
                  keyboardType="email-address"
                  autoCapitalize="none"
                />
              </>
            )}

            <Input
              label="Identifiant"
              value={userID}
              onChangeText={setUserID}
              placeholder="Ex : kecla_admin"
              autoCapitalize="none"
            />

            <Input
              label="Mot de passe"
              value={password}
              onChangeText={setPassword}
              placeholder={authMode === 'register' ? 'Min. 8 caractères' : 'Votre mot de passe'}
              secureTextEntry
            />

            {authMode === 'register' && (
              <Input
                label="Code d’installation"
                value={setupCode}
                onChangeText={setSetupCode}
                placeholder="Code défini sur le serveur"
                autoCapitalize="none"
                secureTextEntry
              />
            )}

            {CAN_EDIT_SERVER_URL && (
              <Input
                label="Adresse du serveur (test)"
                value={serverUrl}
                onChangeText={setServerUrl}
                autoCapitalize="none"
              />
            )}

            <Button
              title={authMode === 'register' ? 'Créer mon compte' : 'Se connecter'}
              onPress={onSubmit}
              loading={authLoading}
              size="lg"
            />

            <Pressable
              onPress={() => {
                setAuthMode(authMode === 'login' ? 'register' : 'login');
                setAuthError('');
              }}
              accessibilityRole="button"
              style={({ pressed }) => [styles.switchLink, pressed && { opacity: 0.7 }]}
            >
              <Text style={[styles.linkText, { color: colors.primary }]}>
                {authMode === 'login'
                  ? 'Première installation ? Créer le compte super admin'
                  : 'Déjà un compte ? Se connecter'}
              </Text>
            </Pressable>

            <View style={styles.themeWrap}>
              <ThemeSelector />
            </View>
          </Card>
          <InstallAppCard compact style={{ width: '100%', maxWidth: 440, alignSelf: 'center', marginTop: 16 }} />
        </ScrollView>
      </KeyboardAvoidingView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safe: {
    flex: 1,
  },
  flex1: {
    flex: 1,
  },
  container: {
    flexGrow: 1,
    justifyContent: 'center',
    padding: spacing.xl,
  },
  card: {
    borderRadius: radius.xl,
    padding: spacing['2xl'],
    maxWidth: 440,
    width: '100%',
    alignSelf: 'center',
  },
  logoWrap: {
    backgroundColor: '#FFFFFF',
    borderRadius: radius.md,
    padding: spacing.xs,
    alignSelf: 'center',
    marginBottom: spacing.sm,
  },
  logoImage: {
    width: 170,
    height: 100,
  },
  title: {
    ...typography.display,
    textAlign: 'center',
  },
  subtitle: {
    ...typography.callout,
    ...font('400'),
    textAlign: 'center',
    marginBottom: spacing.lg,
  },
  errorBox: {
    padding: spacing.md,
    borderRadius: radius.sm,
    marginBottom: spacing.md,
    ...typography.callout,
  },
  switchLink: {
    marginTop: spacing.lg,
  },
  linkText: {
    textAlign: 'center',
    ...typography.callout,
  },
  themeWrap: {
    marginTop: spacing.lg,
  },
});
