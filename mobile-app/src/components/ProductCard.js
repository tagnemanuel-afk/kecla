import React from 'react';
import { StyleSheet, Text, View } from 'react-native';
import { getCategoryMeta, fmtFCFA } from '../constants';
import { colors, spacing, typography } from '../theme';
import { Badge } from './Badge';
import { Button } from './Button';
import { Card } from './Card';

/**
 * Shared product card used in DashboardScreen and CategoryScreen.
 */
export function ProductCard({ item, onAdjustStock, onEdit, onDelete }) {
  const isLow = Number(item.currentStock) <= Number(item.reorderLevel);
  const meta = getCategoryMeta(item.categoryName);

  return (
    <Card style={styles.card}>
      <View style={styles.headerRow}>
        <View style={styles.info}>
          <Text style={styles.name}>
            {meta.icon} {item.itemName}
          </Text>
          <Text style={styles.meta}>
            {meta.label} • {item.unit} • {fmtFCFA(item.unitPrice)}
          </Text>
        </View>
        <Badge
          label={`Restant : ${item.currentStock}`}
          variant={isLow ? 'danger' : 'success'}
        />
      </View>

      <View style={styles.actions}>
        <Button
          title="+1 Entrée"
          onPress={() => onAdjustStock(item.itemID, 1)}
          variant="primary"
          size="md"
          style={styles.actionBtn}
        />
        <Button
          title="-1 Sortie"
          onPress={() => onAdjustStock(item.itemID, -1)}
          variant="ghost"
          size="md"
          style={styles.actionBtn}
        />
        <Button
          title="Modifier"
          onPress={() => onEdit(item)}
          variant="ghost"
          size="md"
          style={styles.actionBtn}
        />
        <Button
          title="Retirer"
          onPress={() => onDelete(item.itemID)}
          variant="ghost"
          size="md"
          style={[styles.actionBtn, styles.deleteBtn]}
          textStyle={styles.deleteText}
        />
      </View>
    </Card>
  );
}

const styles = StyleSheet.create({
  card: {
    gap: spacing.md,
  },
  headerRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'flex-start',
    gap: spacing.sm,
  },
  info: {
    flex: 1,
  },
  name: {
    ...typography.headline,
    color: colors.text,
  },
  meta: {
    ...typography.caption,
    color: colors.textMuted,
    marginTop: 2,
  },
  actions: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.sm,
  },
  actionBtn: {
    minHeight: 38,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.xs,
  },
  deleteBtn: {
    borderColor: colors.danger,
  },
  deleteText: {
    color: colors.danger,
  },
});
