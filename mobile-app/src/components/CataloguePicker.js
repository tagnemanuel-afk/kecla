import React, { useMemo, useState } from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import {
  BEER_CATALOGUE,
  SUPPLIER_COMPANIES,
  buildCatalogueItemName,
} from '../data/beerCatalogue';
import { radius, spacing, typography, useTheme } from '../theme';
import { triggerSelection } from '../utils/feedback';
import { Badge } from './Badge';
import { Input } from './Input';

const COMPANY_FILTERS = [
  { key: 'ALL', label: 'Toutes (2)' },
  { key: SUPPLIER_COMPANIES.SABC, label: 'Boissons du Cameroun' },
  { key: SUPPLIER_COMPANIES.UCB, label: 'UCB / Kadji' },
];

/**
 * Theme-aware guided two-company beer catalogue selector.
 */
export function CataloguePicker({ existingItems = [], onSelect }) {
  const { colors } = useTheme();
  const [brandSearch, setBrandSearch] = useState('');
  const [companyFilter, setCompanyFilter] = useState('ALL');
  const [selectedBrandId, setSelectedBrandId] = useState(null);
  const [selectedVariantId, setSelectedVariantId] = useState(null);
  const [selectedSize, setSelectedSize] = useState(null);
  const [selectedPkg, setSelectedPkg] = useState(null);

  const filteredBrands = useMemo(() => {
    const q = brandSearch.trim().toLowerCase();
    return BEER_CATALOGUE.filter((b) => {
      const matchesCompany = companyFilter === 'ALL' || b.company === companyFilter;
      const matchesQuery =
        !q ||
        b.brand.toLowerCase().includes(q) ||
        b.variants.some((v) => v.name.toLowerCase().includes(q));
      return matchesCompany && matchesQuery;
    });
  }, [brandSearch, companyFilter]);

  const activeBrand = useMemo(
    () => BEER_CATALOGUE.find((b) => b.id === selectedBrandId) || null,
    [selectedBrandId]
  );

  const activeVariant = useMemo(() => {
    if (!activeBrand) return null;
    return (
      activeBrand.variants.find((v) => v.id === selectedVariantId) ||
      activeBrand.variants[0]
    );
  }, [activeBrand, selectedVariantId]);

  const activeFormat = useMemo(() => {
    if (!activeVariant) return null;
    return (
      activeVariant.formats.find((f) => f.size === selectedSize) ||
      activeVariant.formats[0]
    );
  }, [activeVariant, selectedSize]);

  const emitSelection = (variant, format, pkg, brandCompany) => {
    if (!variant || !format || !pkg) return;
    const itemName = buildCatalogueItemName(variant.name, format.size);
    onSelect?.({
      itemName,
      unit: pkg,
      provisionalPrice: String(format.provisionalPrice),
      company: brandCompany,
    });
  };

  const handleSelectBrand = (brand) => {
    triggerSelection();
    const firstVar = brand.variants[0];
    const firstFmt = firstVar.formats[0];
    const firstPkg = firstFmt.packaging[0];
    setSelectedBrandId(brand.id);
    setSelectedVariantId(firstVar.id);
    setSelectedSize(firstFmt.size);
    setSelectedPkg(firstPkg);
    emitSelection(firstVar, firstFmt, firstPkg, brand.company);
  };

  const handleSelectVariant = (variant) => {
    triggerSelection();
    const firstFmt = variant.formats[0];
    const firstPkg = firstFmt.packaging[0];
    setSelectedVariantId(variant.id);
    setSelectedSize(firstFmt.size);
    setSelectedPkg(firstPkg);
    emitSelection(variant, firstFmt, firstPkg, activeBrand.company);
  };

  const handleSelectSize = (fmt) => {
    triggerSelection();
    const firstPkg = fmt.packaging[0];
    setSelectedSize(fmt.size);
    setSelectedPkg(firstPkg);
    emitSelection(activeVariant, fmt, firstPkg, activeBrand.company);
  };

  const handleSelectPkg = (pkg) => {
    triggerSelection();
    setSelectedPkg(pkg);
    emitSelection(activeVariant, activeFormat, pkg, activeBrand.company);
  };

  const currentItemName =
    activeVariant && activeFormat
      ? buildCatalogueItemName(activeVariant.name, activeFormat.size)
      : '';
  const isDuplicate =
    Boolean(currentItemName && selectedPkg) &&
    existingItems.some(
      (it) =>
        (it.itemName || '').trim().toLowerCase() === currentItemName.toLowerCase() &&
        (it.unit || '').trim().toLowerCase() === selectedPkg.toLowerCase()
    );

  return (
    <View style={styles.container}>
      <Text style={[styles.stepLabel, { color: colors.text }]}>
        1. Entreprise & Marque (Catalogue SABC / UCB)
      </Text>

      <View style={styles.companyRow}>
        {COMPANY_FILTERS.map((cf) => {
          const active = companyFilter === cf.key;
          return (
            <Pressable
              key={cf.key}
              onPress={() => {
                triggerSelection();
                setCompanyFilter(cf.key);
              }}
              accessibilityRole="tab"
              accessibilityState={{ selected: active }}
              style={({ pressed }) => [
                styles.filterPill,
                {
                  borderColor: active ? colors.primaryAction : colors.borderStrong,
                  backgroundColor: active ? colors.primaryAction : colors.surfaceMuted,
                },
                pressed && styles.pressed,
              ]}
            >
              <Text
                style={[
                  styles.filterPillText,
                  { color: active ? colors.onPrimary : colors.textSecondary },
                  active && { fontWeight: '700' },
                ]}
              >
                {cf.label}
              </Text>
            </Pressable>
          );
        })}
      </View>

      <Input
        placeholder="Rechercher une marque (33 Export, Guinness, Kadji...)"
        value={brandSearch}
        onChangeText={setBrandSearch}
        containerStyle={styles.searchWrap}
      />

      <View style={styles.brandGrid}>
        {filteredBrands.map((b) => {
          const active = b.id === selectedBrandId;
          return (
            <Pressable
              key={b.id}
              onPress={() => handleSelectBrand(b)}
              accessibilityRole="radio"
              accessibilityState={{ selected: active }}
              style={({ pressed }) => [
                styles.brandChip,
                {
                  borderColor: active ? colors.primary : colors.borderStrong,
                  backgroundColor: active ? colors.primarySoft : colors.surface,
                },
                pressed && styles.pressed,
              ]}
            >
              <Text
                style={[
                  styles.brandName,
                  { color: active ? colors.primary : colors.text },
                  active && { fontWeight: '700' },
                ]}
              >
                {b.brand}
              </Text>
              <Text style={[styles.brandCompany, { color: colors.textMuted }]}>
                {b.company === SUPPLIER_COMPANIES.SABC ? 'SABC' : 'UCB'}
              </Text>
            </Pressable>
          );
        })}
      </View>

      {activeBrand && activeVariant && activeFormat ? (
        <View
          style={[
            styles.detailsBox,
            { backgroundColor: colors.surfaceMuted, borderColor: colors.borderStrong },
          ]}
        >
          {activeBrand.variants.length > 1 && (
            <View style={styles.subStep}>
              <Text style={[styles.stepLabel, { color: colors.text }]}>2. Variante</Text>
              <View style={styles.pillRow}>
                {activeBrand.variants.map((v) => {
                  const active = v.id === activeVariant.id;
                  return (
                    <Pressable
                      key={v.id}
                      onPress={() => handleSelectVariant(v)}
                      accessibilityRole="radio"
                      accessibilityState={{ selected: active }}
                      style={({ pressed }) => [
                        styles.optionChip,
                        {
                          borderColor: active ? colors.primaryAction : colors.borderStrong,
                          backgroundColor: active ? colors.primaryAction : colors.surface,
                        },
                        pressed && styles.pressed,
                      ]}
                    >
                      <Text
                        style={[
                          styles.optionText,
                          { color: active ? colors.onPrimary : colors.text },
                        ]}
                      >
                        {v.label}
                      </Text>
                    </Pressable>
                  );
                })}
              </View>
            </View>
          )}

          <View style={styles.subStep}>
            <Text style={[styles.stepLabel, { color: colors.text }]}>
              {activeBrand.variants.length > 1 ? '3.' : '2.'} Format / Contenance vérifié(e)
            </Text>
            <View style={styles.pillRow}>
              {activeVariant.formats.map((fmt) => {
                const active = fmt.size === activeFormat.size;
                return (
                  <Pressable
                    key={fmt.size}
                    onPress={() => handleSelectSize(fmt)}
                    accessibilityRole="radio"
                    accessibilityState={{ selected: active }}
                    style={({ pressed }) => [
                      styles.optionChip,
                      {
                        borderColor: active ? colors.primaryAction : colors.borderStrong,
                        backgroundColor: active ? colors.primaryAction : colors.surface,
                      },
                      pressed && styles.pressed,
                    ]}
                  >
                    <Text
                      style={[
                        styles.optionText,
                        { color: active ? colors.onPrimary : colors.text },
                      ]}
                    >
                      {fmt.size}
                    </Text>
                  </Pressable>
                );
              })}
            </View>
          </View>

          <View style={styles.subStep}>
            <Text style={[styles.stepLabel, { color: colors.text }]}>
              {activeBrand.variants.length > 1 ? '4.' : '3.'} Conditionnement
            </Text>
            <View style={styles.pillRow}>
              {activeFormat.packaging.map((pkg) => {
                const active = pkg === selectedPkg;
                return (
                  <Pressable
                    key={pkg}
                    onPress={() => handleSelectPkg(pkg)}
                    accessibilityRole="radio"
                    accessibilityState={{ selected: active }}
                    style={({ pressed }) => [
                      styles.optionChip,
                      {
                        borderColor: active ? colors.primaryAction : colors.borderStrong,
                        backgroundColor: active ? colors.primaryAction : colors.surface,
                      },
                      pressed && styles.pressed,
                    ]}
                  >
                    <Text
                      style={[
                        styles.optionText,
                        { color: active ? colors.onPrimary : colors.text },
                      ]}
                    >
                      {pkg}
                    </Text>
                  </Pressable>
                );
              })}
            </View>
          </View>

          <View style={[styles.summaryBar, { borderTopColor: colors.borderStrong }]}>
            <View style={styles.summaryLeft}>
              <Ionicons name="checkmark-circle" size={16} color={colors.accent} />
              <Text style={[styles.summaryText, { color: colors.text }]}>
                {currentItemName} • {selectedPkg}
              </Text>
            </View>
            <Badge label="Prix provisoire" variant="warning" />
          </View>

          {isDuplicate ? (
            <View style={[styles.duplicateWarn, { backgroundColor: colors.dangerSoft }]}>
              <Ionicons name="alert-circle" size={16} color={colors.danger} />
              <Text style={[styles.duplicateText, { color: colors.danger }]}>
                Ce produit ({currentItemName} • {selectedPkg}) existe déjà en stock.
              </Text>
            </View>
          ) : null}
        </View>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    gap: spacing.sm,
    marginBottom: spacing.md,
  },
  stepLabel: {
    ...typography.caption,
    fontWeight: '700',
  },
  companyRow: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.xs + 2,
  },
  filterPill: {
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.xs + 2,
    borderRadius: radius.sm,
    borderWidth: 1,
  },
  filterPillText: {
    ...typography.caption,
  },
  searchWrap: {
    marginBottom: spacing.xs,
  },
  brandGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.xs + 2,
  },
  brandChip: {
    minHeight: 44,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.xs + 2,
    borderRadius: radius.md,
    borderWidth: 1,
    justifyContent: 'center',
  },
  brandName: {
    ...typography.callout,
  },
  brandCompany: {
    ...typography.overline,
    fontSize: 9,
  },
  detailsBox: {
    borderWidth: 1,
    borderRadius: radius.md,
    padding: spacing.md,
    gap: spacing.md,
    marginTop: spacing.xs,
  },
  subStep: {
    gap: spacing.xs + 2,
  },
  pillRow: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.xs + 2,
  },
  optionChip: {
    minHeight: 40,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.xs + 2,
    borderRadius: radius.sm,
    borderWidth: 1,
    justifyContent: 'center',
  },
  optionText: {
    ...typography.callout,
  },
  summaryBar: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    flexWrap: 'wrap',
    gap: spacing.sm,
    paddingTop: spacing.xs,
    borderTopWidth: 1,
  },
  summaryLeft: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.xs,
  },
  summaryText: {
    ...typography.callout,
  },
  duplicateWarn: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.xs,
    padding: spacing.sm,
    borderRadius: radius.sm,
  },
  duplicateText: {
    ...typography.caption,
    flex: 1,
  },
  pressed: {
    opacity: 0.78,
  },
});
