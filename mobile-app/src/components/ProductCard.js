import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { getCategoryMeta, fmtFCFA } from '../constants';
import { radius, spacing, typography, useTheme } from '../theme';
import { Badge } from './Badge';

/**
 * Theme-aware dense industrial ERP inventory row.
 */
export function ProductCard({ item, onEdit, onDelete }) {
  const { colors } = useTheme();
  const isLow = Number(item.currentStock) <= Number(item.reorderLevel);
  const meta = getCategoryMeta(item.categoryName);

  return (
    <View
      style={[
        styles.row,
        { backgroundColor: colors.surface, borderColor: colors.borderStrong },
      ]}
    >
      <View style={styles.topLine}>
        <View style={styles.info}>
          <View style={styles.nameRow}>
            <Ionicons name={meta.iconName || 'cube-outline'} size={15} color={colors.primary} />
            <Text style={[styles.name, { color: colors.text }]} numberOfLines={1}>
              {item.itemName}
            </Text>
          </View>
          <Text style={[styles.meta, { color: colors.textSecondary }]}>
            {meta.label} • {item.unit} •{' '}
            <Text style={[styles.price, { color: colors.text }]}>{fmtFCFA(item.unitPrice)}</Text>
          </Text>
        </View>
        <Badge
          label={`${item.currentStock} u.`}
          variant={isLow ? 'danger' : 'success'}
        />
      </View>

      <View style={styles.actions}>
        <Pressable
          onPress={() => onEdit(item)}
          hitSlop={{ top: 6, bottom: 6, left: 4, right: 4 }}
          android_ripple={{ color: colors.ripple }}
          accessibilityRole="button"
          accessibilityLabel={`Modifier ${item.itemName}`}
          style={({ pressed }) => [
            styles.actBtn,
            { backgroundColor: colors.primaryAction, borderColor: colors.primaryAction },
            pressed && styles.pressed,
          ]}
        >
          <Ionicons name="create-outline" size={14} color={colors.onPrimary} />
          <Text style={[styles.actText, { color: colors.onPrimary }]}>Modifier</Text>
        </Pressable>

        <Pressable
          onPress={() => onDelete(item.itemID)}
          hitSlop={{ top: 6, bottom: 6, left: 4, right: 4 }}
          android_ripple={{ color: colors.ripple }}
          accessibilityRole="button"
          accessibilityLabel={`Retirer ${item.itemName}`}
          style={({ pressed }) => [
            styles.actBtn,
            { borderColor: colors.danger, backgroundColor: colors.dangerSoft },
            pressed && styles.pressed,
          ]}
        >
          <Ionicons name="trash-outline" size={14} color={colors.danger} />
          <Text style={[styles.actText, { color: colors.danger }]}>Retirer</Text>
        </Pressable>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  row: {
    borderWidth: 1,
    borderRadius: radius.md,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm + 2,
    gap: spacing.sm,
  },
  topLine: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    gap: spacing.sm,
  },
  info: {
    flex: 1,
  },
  nameRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.xs + 2,
  },
  name: {
    ...typography.headline,
    flex: 1,
  },
  meta: {
    ...typography.caption,
    marginTop: 2,
  },
  price: {
    ...typography.tabular,
    fontWeight: '700',
  },
  actions: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.xs + 2,
  },
  actBtn: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 5,
    minHeight: 38,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.xs,
    borderRadius: radius.sm,
    borderWidth: 1,
  },
  actText: {
    ...typography.caption,
    fontWeight: '700',
  },
  pressed: {
    opacity: 0.78,
  },
});
