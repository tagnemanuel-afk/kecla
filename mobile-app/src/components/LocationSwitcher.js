import React, { useState } from 'react';
import { Modal, Pressable, StyleSheet, Text, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { radius, spacing, typography, useTheme } from '../theme';
import { triggerSelection } from '../utils/feedback';

/**
 * Choix du dépôt affiché (gérant) : « Tous les dépôts » ou un dépôt précis.
 */
export function LocationSwitcher({ locations, value, onChange, compact = false }) {
  const { colors } = useTheme();
  const [open, setOpen] = useState(false);
  const current = locations.find((l) => l.locationID === value);
  const label = current ? current.locationName : 'Tous les dépôts';
  const options = [{ locationID: null, locationName: 'Tous les dépôts' }, ...locations];

  return (
    <>
      <Pressable
        onPress={() => setOpen(true)}
        accessibilityRole="button"
        accessibilityLabel={`Dépôt affiché : ${label}. Changer`}
        style={({ pressed }) => [
          styles.pill,
          { backgroundColor: colors.primarySoft, borderColor: colors.border },
          compact && styles.pillCompact,
          pressed && { opacity: 0.8 },
        ]}
      >
        <Ionicons name="business-outline" size={15} color={colors.primary} />
        <Text style={[styles.pillText, { color: colors.primary }]} numberOfLines={1}>
          {label}
        </Text>
        <Ionicons name="chevron-down" size={14} color={colors.primary} />
      </Pressable>

      <Modal visible={open} transparent animationType="fade" onRequestClose={() => setOpen(false)}>
        <Pressable style={[styles.overlay, { backgroundColor: colors.scrim }]} onPress={() => setOpen(false)}>
          <Pressable style={[styles.sheet, { backgroundColor: colors.surface, borderColor: colors.border }]}>
            <Text style={[styles.title, { color: colors.text }]}>Afficher le dépôt</Text>
            {options.map((loc) => {
              const active = loc.locationID === value;
              return (
                <Pressable
                  key={String(loc.locationID)}
                  onPress={() => {
                    triggerSelection();
                    onChange(loc.locationID);
                    setOpen(false);
                  }}
                  accessibilityRole="radio"
                  accessibilityState={{ selected: active }}
                  style={({ pressed }) => [
                    styles.option,
                    { borderColor: colors.border },
                    active && { backgroundColor: colors.primarySoft },
                    pressed && { opacity: 0.8 },
                  ]}
                >
                  <Ionicons
                    name={loc.locationID ? 'business-outline' : 'layers-outline'}
                    size={18}
                    color={active ? colors.primary : colors.textSecondary}
                  />
                  <Text style={[styles.optionText, { color: active ? colors.primary : colors.text }]} numberOfLines={1}>
                    {loc.locationName}
                  </Text>
                  {active ? <Ionicons name="checkmark" size={18} color={colors.primary} /> : null}
                </Pressable>
              );
            })}
          </Pressable>
        </Pressable>
      </Modal>
    </>
  );
}

const styles = StyleSheet.create({
  pill: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.xs,
    minHeight: 36,
    maxWidth: 220,
    paddingHorizontal: spacing.md,
    borderRadius: radius.full,
    borderWidth: 1,
  },
  pillCompact: {
    maxWidth: 160,
    paddingHorizontal: spacing.sm,
  },
  pillText: {
    ...typography.callout,
    flexShrink: 1,
  },
  overlay: {
    flex: 1,
    justifyContent: 'center',
    padding: spacing.xl,
  },
  sheet: {
    width: '100%',
    maxWidth: 380,
    alignSelf: 'center',
    borderRadius: radius.xl,
    borderWidth: 1,
    padding: spacing.lg,
    gap: spacing.xs,
  },
  title: {
    ...typography.title2,
    marginBottom: spacing.sm,
  },
  option: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.md,
    minHeight: 48,
    paddingHorizontal: spacing.md,
    borderRadius: radius.md,
  },
  optionText: {
    ...typography.headline,
    flex: 1,
  },
});
