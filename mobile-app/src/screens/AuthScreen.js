import React from 'react';
import {
  Image,
  KeyboardAvoidingView,
  Platform,
  ScrollView,
  StyleSheet,
  Text,
  TouchableOpacity,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { StatusBar } from 'expo-status-bar';
import { Button, Card, Input } from '../components';
import { colors, radius, spacing, typography } from '../theme';

/**
 * Authentication screen (login & register) with server URL configuration.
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
  serverUrl,
  setServerUrl,
  authLoading,
  authError,
  setAuthError,
  onSubmit,
}) {
  return (
    <SafeAreaView style={styles.safe}>
      <StatusBar style="dark" />
      <KeyboardAvoidingView
        style={styles.flex1}
        behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
      >
        <ScrollView
          contentContainerStyle={styles.container}
          keyboardShouldPersistTaps="handled"
        >
          <Card elevated style={styles.card}>
            <Image
              source={require('../../assets/logo.png')}
              style={styles.logoImage}
              resizeMode="contain"
              accessibilityLabel="Logo KeclaSARL"
            />
            <Text style={styles.title}>KeclaSARL</Text>
            <Text style={styles.subtitle}>Dépôt de Boissons • Yaoundé, Jouvence</Text>

            {authError ? <Text style={styles.errorBox}>⚠ {authError}</Text> : null}

            {authMode === 'register' && (
              <>
                <Input
                  label="Nom complet"
                  value={name}
                  onChangeText={setName}
                  placeholder="Ex: Jean Mbarga"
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
              placeholder="Ex: kecla_admin"
              autoCapitalize="none"
            />

            <Input
              label="Mot de passe"
              value={password}
              onChangeText={setPassword}
              placeholder="Min. 6 caractères"
              secureTextEntry
            />

            <Input
              label="Serveur API Node.js"
              value={serverUrl}
              onChangeText={setServerUrl}
              autoCapitalize="none"
            />

            <Button
              title={authMode === 'register' ? 'Créer mon compte' : 'Se connecter'}
              onPress={onSubmit}
              loading={authLoading}
              size="lg"
            />

            <TouchableOpacity
              onPress={() => {
                setAuthMode(authMode === 'login' ? 'register' : 'login');
                setAuthError('');
              }}
              style={styles.switchLink}
            >
              <Text style={styles.linkText}>
                {authMode === 'login'
                  ? 'Pas encore de compte ? Créer un compte'
                  : 'Déjà un compte ? Se connecter'}
              </Text>
            </TouchableOpacity>
          </Card>
        </ScrollView>
      </KeyboardAvoidingView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safe: {
    flex: 1,
    backgroundColor: colors.bg,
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
  logoImage: {
    width: 180,
    height: 110,
    alignSelf: 'center',
    marginBottom: spacing.sm,
  },
  title: {
    ...typography.display,
    textAlign: 'center',
    color: colors.text,
  },
  subtitle: {
    ...typography.callout,
    fontWeight: '400',
    color: colors.textMuted,
    textAlign: 'center',
    marginBottom: spacing.lg,
  },
  errorBox: {
    backgroundColor: colors.dangerSoft,
    color: colors.danger,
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
    color: colors.primary,
    ...typography.callout,
  },
});
