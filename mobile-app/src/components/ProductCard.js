import React from 'react';
import { Platform, Pressable, StyleSheet, Text, View } from 'react-native';
import { Icon } from './Icon';
import { Badge } from './Badge';
import { getCategoryMeta, fmtFCFA } from '../constants';
import { font, radius, spacing, typography, useTheme } from '../theme';

export function stockStatus(item) {
  const stock = Number(item.currentStock || 0);
  if (stock <= 0) return { key: 'out', label: 'Rupture', variant: 'danger' };
  if (stock <= Number(item.reorderLevel || 0)) return { key: 'low', label: 'Stock faible', variant: 'warning' };
  return { key: 'ok', label: 'En stock', variant: 'success' };
}

function IconButton({ icon, label, onPress, tone }) {
  const { colors } = useTheme();
  const color = tone === 'danger' ? colors.danger : colors.textSecondary;
  return (
    <Pressable
      onPress={onPress}
      accessibilityRole="button"
      accessibilityLabel={label}
      hitSlop={4}
      style={({ pressed, hovered }) => [
        styles.iconBtn,
        Platform.OS === 'web' && { cursor: 'pointer' },
        (pressed || hovered) && { backgroundColor: tone === 'danger' ? colors.dangerSoft : colors.surfaceMuted },
      ]}
    >
      <Icon name={icon} size={18} color={color} />
    </Pressable>
  );
}

/**
 * Ligne produit. Toucher la ligne ouvre la fiche (modification) ;
 * « Entrée » / « Sortie » ouvrent la saisie rapide de stock ; la corbeille retire le produit.
 * Chaque action n'apparaît que si le rôle y a droit (le serveur le vérifie aussi).
 */
export function ProductCard({ item, onEdit, onDelete, onQuickStock, showCategory = false }) {
  const { colors } = useTheme();
  const stock = Number(item.currentStock || 0);
  const status = stockStatus(item);
  const meta = getCategoryMeta(item.categoryName);

  // Pas de bouton dans un bouton : la zone nom + stock ouvre la fiche, les actions sont à côté.
  return (
    <View style={[styles.row, { backgroundColor: colors.surface, borderColor: colors.border }]}>
      <Pressable
        onPress={onEdit ? () => onEdit(item) : undefined}
        disabled={!onEdit}
        android_ripple={onEdit ? { color: colors.ripple } : undefined}
        accessibilityRole={onEdit ? 'button' : undefined}
        accessibilityLabel={`${onEdit ? 'Modifier ' : ''}${item.itemName}, ${item.unit}, ${fmtFCFA(item.unitPrice)}, ${stock} en stock, ${status.label}`}
        style={({ pressed }) => [styles.main, pressed && styles.pressed]}
      >
        <View style={styles.info}>
          <Text style={[styles.name, { color: colors.text }]} numberOfLines={1}>
            {item.itemName}
          </Text>
          <Text style={[styles.meta, { color: colors.textMuted }]} numberOfLines={1}>
            {item.unit}
            {showCategory ? ` · ${meta.label}` : ''}
          </Text>
          <Text style={[styles.price, { color: colors.text }]}>{fmtFCFA(item.unitPrice)}</Text>
        </View>
      </Pressable>
      <View style={styles.right}>
        <View style={styles.stockCol}>
          <Text style={[styles.stockNum, { color: status.key === 'ok' ? colors.text : colors[status.variant] }]}>
            {stock}
          </Text>
          <Badge dot label={status.label} variant={status.variant} />
        </View>
      {onQuickStock || onDelete ? (
        <View style={styles.actions}>
          {onQuickStock ? (
            <>
              <IconButton icon="arrow-down-circle" label={`Entrée de stock : ${item.itemName}`} onPress={() => onQuickStock(item, 'entry')} />
              <IconButton icon="arrow-up-circle" label={`Sortie de stock : ${item.itemName}`} onPress={() => onQuickStock(item, 'exit')} />
            </>
          ) : null}
          {onDelete ? (
            <IconButton icon="trash-outline" label={`Retirer ${item.itemName}`} onPress={() => onDelete(item.itemID)} tone="danger" />
          ) : null}
        </View>
      ) : null}
      </View>
    </View>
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
    paddingRight: spacing.sm,
    paddingVertical: spacing.md,
  },
  main: { flex: 1, minWidth: 0, flexDirection: 'row', alignItems: 'center', gap: spacing.md, alignSelf: 'stretch' },
  pressed: { opacity: 0.85 },
  icon: {
    width: 42,
    height: 42,
    borderRadius: radius.md,
    alignItems: 'center',
    justifyContent: 'center',
  },
  info: { flex: 1, minWidth: 0 },
  name: { ...typography.headline },
  meta: { ...typography.caption, marginTop: 1 },
  price: { ...typography.callout, ...font('700'), ...typography.tabular, marginTop: 4 },
  right: { alignItems: 'flex-end', gap: spacing.xs },
  stockCol: { flexDirection: 'row', alignItems: 'center', gap: spacing.sm },
  stockNum: { ...typography.title2, ...typography.tabular },
  actions: { flexDirection: 'row', alignItems: 'center' },
  iconBtn: {
    width: 44,
    height: 44,
    borderRadius: radius.md,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
