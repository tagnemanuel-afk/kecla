import React from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { getCategoryMeta, fmtFCFA } from '../constants';
import { radius, shadows, spacing, typography, useTheme } from '../theme';

/**
 * Ligne produit : toucher la ligne ouvre la modification, la corbeille retire le produit.
 */
export function ProductCard({ item, onEdit, onDelete }) {
  const { colors } = useTheme();
  const stock = Number(item.currentStock || 0);
  const isOut = stock <= 0;
  const isLow = !isOut && stock <= Number(item.reorderLevel || 0);
  const meta = getCategoryMeta(item.categoryName);

  const stockColor = isOut ? colors.danger : isLow ? colors.warning : colors.success;
  const stockBg = isOut ? colors.dangerSoft : isLow ? colors.warningSoft : colors.successSoft;
  const stockLabel = isOut ? 'Rupture' : isLow ? 'Stock faible' : 'En stock';

  return (
    <Pressable
      onPress={onEdit ? () => onEdit(item) : undefined}
      disabled={!onEdit}
      android_ripple={onEdit ? { color: colors.ripple } : undefined}
      accessibilityRole="button"
      accessibilityLabel={`Modifier ${item.itemName}`}
      style={({ pressed }) => [
        styles.row,
        shadows.sm,
        { backgroundColor: colors.surface, borderColor: colors.border },
        pressed && styles.pressed,
      ]}
    >
      <View style={[styles.icon, { backgroundColor: colors.primarySoft }]}>
        <Ionicons name={meta.iconName || 'cube-outline'} size={20} color={colors.primary} />
      </View>

      <View style={styles.info}>
        <Text style={[styles.name, { color: colors.text }]} numberOfLines={1}>
          {item.itemName}
        </Text>
        <Text style={[styles.meta, { color: colors.textMuted }]} numberOfLines={1}>
          {item.unit} • <Text style={[styles.price, { color: colors.text }]}>{fmtFCFA(item.unitPrice)}</Text>
        </Text>
      </View>

      <View style={styles.right}>
        <View style={[styles.stockPill, { backgroundColor: stockBg }]}>
          <Text style={[styles.stockNum, { color: stockColor }]}>{stock}</Text>
          <Text style={[styles.stockLabel, { color: stockColor }]}>{stockLabel}</Text>
        </View>
        {onDelete ? (
        <Pressable
          onPress={() => onDelete(item.itemID)}
          hitSlop={8}
          accessibilityRole="button"
          accessibilityLabel={`Retirer ${item.itemName}`}
          style={({ pressed }) => [styles.trash, pressed && { backgroundColor: colors.dangerSoft }]}
        >
          <Ionicons name="trash-outline" size={18} color={colors.textMuted} />
        </Pressable>
        ) : null}
      </View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.md,
    borderWidth: 1,
    borderRadius: radius.lg,
    paddingLeft: spacing.md,
    paddingRight: spacing.xs,
    paddingVertical: spacing.md,
  },
  pressed: {
    opacity: 0.85,
  },
  icon: {
    width: 42,
    height: 42,
    borderRadius: radius.md,
    alignItems: 'center',
    justifyContent: 'center',
  },
  info: {
    flex: 1,
    minWidth: 0,
  },
  name: {
    ...typography.headline,
  },
  meta: {
    ...typography.caption,
    marginTop: 2,
  },
  price: {
    ...typography.tabular,
    fontWeight: '700',
  },
  right: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.xs,
  },
  stockPill: {
    alignItems: 'center',
    minWidth: 64,
    paddingHorizontal: spacing.sm,
    paddingVertical: spacing.xs,
    borderRadius: radius.md,
  },
  stockNum: {
    ...typography.headline,
    ...typography.tabular,
    lineHeight: 18,
  },
  stockLabel: {
    fontSize: 10,
    fontWeight: '600',
  },
  trash: {
    width: 36,
    height: 36,
    borderRadius: radius.md,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
