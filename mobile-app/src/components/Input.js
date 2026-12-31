import React, { useState } from 'react';
import { Platform, Pressable, StyleSheet, Text, TextInput, View } from 'react-native';
import { font, radius, spacing, typography, useTheme } from '../theme';
import { Icon } from './Icon';

/**
 * Champ de saisie avec libellé, aide et message d’erreur.
 * Un champ mot de passe (secureTextEntry) reçoit un bouton pour afficher / masquer.
 * `leftIcon` : nom d'icône affichée à gauche (ex. « search-outline »).
 */
export function Input({
  label,
  error,
  helperText,
  containerStyle,
  inputStyle,
  onFocus,
  onBlur,
  secureTextEntry,
  leftIcon,
  ...props
}) {
  const { colors } = useTheme();
  const [focused, setFocused] = useState(false);
  const [revealed, setRevealed] = useState(false);
  const isPassword = !!secureTextEntry;

  return (
    <View style={[styles.container, containerStyle]}>
      {label ? <Text style={[styles.label, { color: colors.textSecondary }]}>{label}</Text> : null}
      <View
        style={[
          styles.field,
          props.multiline && { alignItems: 'stretch' },
          { backgroundColor: colors.surface, borderColor: colors.borderStrong },
          focused && { borderColor: colors.focus, ...ring(colors.focus) },
          error && { borderColor: colors.danger, ...(focused ? ring(colors.danger) : null) },
        ]}
      >
        {leftIcon ? <Icon name={leftIcon} size={18} color={colors.textMuted} style={styles.leftIcon} /> : null}
        <TextInput
          placeholderTextColor={colors.textMuted}
          secureTextEntry={isPassword && !revealed}
          accessibilityLabel={props.accessibilityLabel || label}
          aria-invalid={error ? true : undefined}
          onFocus={(e) => {
            setFocused(true);
            onFocus?.(e);
          }}
          onBlur={(e) => {
            setFocused(false);
            onBlur?.(e);
          }}
          style={[styles.input, { color: colors.text }, webNoOutline, inputStyle]}
          {...props}
        />
        {isPassword ? (
          <Pressable
            onPress={() => setRevealed((v) => !v)}
            accessibilityRole="button"
            accessibilityLabel={revealed ? 'Masquer le mot de passe' : 'Afficher le mot de passe'}
            hitSlop={6}
            style={({ pressed }) => [styles.eye, pressed && { opacity: 0.6 }]}
          >
            <Icon name={revealed ? 'eye-off' : 'eye'} size={18} color={colors.textMuted} />
          </Pressable>
        ) : null}
      </View>
      {error ? (
        <Text style={[styles.helperText, { color: colors.danger }]} accessibilityLiveRegion="polite">
          {error}
        </Text>
      ) : helperText ? (
        <Text style={[styles.helperText, { color: colors.textMuted }]}>{helperText}</Text>
      ) : null}
    </View>
  );
}

// Anneau de focus discret (web : box-shadow ; mobile : la bordure colorée suffit).
function ring(color) {
  return Platform.OS === 'web' ? { boxShadow: `0 0 0 3px ${color}26` } : null;
}
const webNoOutline = Platform.OS === 'web' ? { outlineStyle: 'none' } : null;

const styles = StyleSheet.create({
  container: {
    marginBottom: spacing.md,
  },
  label: {
    ...typography.caption,
    ...font('600'),
    marginBottom: 6,
  },
  field: {
    minHeight: 46,
    borderWidth: 1,
    borderRadius: radius.md,
    flexDirection: 'row',
    alignItems: 'center',
  },
  leftIcon: {
    marginLeft: spacing.md,
  },
  input: {
    flex: 1,
    // Sans minWidth: 0, un champ web garde sa largeur naturelle et déborde des petits cadres.
    minWidth: 0,
    width: '100%',
    minHeight: 44,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
    ...typography.body,
    // 16 px minimum sur le web : en dessous, Safari (iPhone) et certains Android zooment
    // sur le champ pendant la saisie et la page reste agrandie ensuite.
    ...(Platform.OS === 'web' ? { fontSize: 16, lineHeight: 22 } : null),
  },
  eye: {
    width: 44,
    height: 44,
    alignItems: 'center',
    justifyContent: 'center',
  },
  helperText: {
    ...typography.caption,
    marginTop: 6,
  },
});
