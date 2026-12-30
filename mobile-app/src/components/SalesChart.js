import React, { useMemo, useState } from 'react';
import { Platform, Pressable, StyleSheet, Text, View } from 'react-native';
import { fmtFCFA } from '../constants';
import { font, radius, spacing, typography, useTheme } from '../theme';

const PLOT_HEIGHT = 140;
const BAR_MAX = 24;

const dayShort = (iso) =>
  new Date(`${iso}T12:00:00Z`).toLocaleDateString('fr-FR', { weekday: 'short', timeZone: 'UTC' }).replace('.', '');
const dayLong = (iso) =>
  new Date(`${iso}T12:00:00Z`).toLocaleDateString('fr-FR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' });

/** Montant court pour les étiquettes : 43 100 → « 43 k ». */
function compact(n) {
  if (n >= 1_000_000) return `${(n / 1_000_000).toFixed(n >= 10_000_000 ? 0 : 1).replace('.', ',')} M`;
  if (n >= 1000) return `${Math.round(n / 1000)} k`;
  return String(Math.round(n));
}

/**
 * Ventes des 7 derniers jours : une série, une couleur, barres fines ancrées sur la ligne de base.
 * La valeur du jour sélectionné (aujourd'hui par défaut) s'affiche au-dessus du graphique ;
 * survol (ordinateur) ou appui (téléphone) sur une barre pour voir un autre jour.
 */
export function SalesChart({ days = [] }) {
  const { colors } = useTheme();
  const [selected, setSelected] = useState(null);
  const max = useMemo(() => Math.max(1, ...days.map((d) => d.total)), [days]);
  const active = selected ?? days.length - 1;
  const current = days[active];

  if (days.length === 0) return null;

  return (
    <View>
      <View style={styles.readout} accessibilityLiveRegion="polite">
        <Text style={[styles.readoutDay, { color: colors.textMuted }]}>
          {active === days.length - 1 ? 'Aujourd’hui' : dayLong(current.date)}
        </Text>
        <Text style={[styles.readoutValue, { color: colors.text }]}>
          {fmtFCFA(current.total)}
          <Text style={[styles.readoutCount, { color: colors.textMuted }]}>
            {'  '}
            {current.count} {current.count > 1 ? 'ventes' : 'vente'}
          </Text>
        </Text>
      </View>

      <View style={[styles.plot, { borderBottomColor: colors.borderStrong }]}>
        {/* Ligne de repère au maximum de la semaine, discrète */}
        <View style={[styles.gridLine, { borderTopColor: colors.border }]} />
        <Text style={[styles.gridLabel, { color: colors.textMuted }]}>{compact(max)}</Text>
        {days.map((d, i) => {
          const h = d.total > 0 ? Math.max(4, Math.round((d.total / max) * (PLOT_HEIGHT - 8))) : 0;
          const isActive = i === active;
          return (
            <Pressable
              key={d.date}
              onPress={() => setSelected(i)}
              onHoverIn={() => setSelected(i)}
              onHoverOut={() => setSelected(null)}
              onFocus={() => setSelected(i)}
              accessibilityRole="button"
              accessibilityLabel={`${dayLong(d.date)} : ${fmtFCFA(d.total)}, ${d.count} ${d.count > 1 ? 'ventes' : 'vente'}`}
              style={[styles.slot, Platform.OS === 'web' && { cursor: 'pointer' }]}
            >
              <View
                style={[
                  styles.bar,
                  {
                    height: h,
                    backgroundColor: colors.primaryAction,
                    opacity: isActive ? 1 : 0.45,
                  },
                ]}
              />
            </Pressable>
          );
        })}
      </View>
      <View style={styles.axis}>
        {days.map((d, i) => (
          <Text
            key={d.date}
            style={[styles.axisLabel, { color: i === active ? colors.text : colors.textMuted }, i === active && font('600')]}
          >
            {i === days.length - 1 ? 'Auj.' : dayShort(d.date)}
          </Text>
        ))}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  readout: { marginBottom: spacing.md, minHeight: 44 },
  readoutDay: { ...typography.caption, textTransform: 'capitalize' },
  readoutValue: { ...typography.title1, ...typography.tabular, marginTop: 2 },
  readoutCount: { ...typography.caption },
  plot: {
    height: PLOT_HEIGHT,
    flexDirection: 'row',
    alignItems: 'flex-end',
    borderBottomWidth: 1,
    position: 'relative',
  },
  gridLine: { position: 'absolute', left: 0, right: 0, top: 8, borderTopWidth: 1, borderStyle: 'dashed' },
  gridLabel: { position: 'absolute', right: 0, top: -10, ...typography.caption, fontSize: 11 },
  slot: { flex: 1, height: '100%', alignItems: 'center', justifyContent: 'flex-end' },
  bar: {
    width: '56%',
    maxWidth: BAR_MAX,
    borderTopLeftRadius: 4,
    borderTopRightRadius: 4,
  },
  axis: { flexDirection: 'row', marginTop: spacing.xs },
  axisLabel: { flex: 1, textAlign: 'center', ...typography.caption, fontSize: 11.5, textTransform: 'capitalize' },
});
