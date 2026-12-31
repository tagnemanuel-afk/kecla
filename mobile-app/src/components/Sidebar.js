import React from 'react';
import { Image, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { Icon } from './Icon';
import { font, radius, spacing, useTheme } from '../theme';
import { ThemeSelector } from './ThemeSelector';

function NavItem({ icon, label, active, onPress }) {
  const { colors } = useTheme();
  return (
    <Pressable
      onPress={onPress}
      accessibilityRole="button"
      style={({ pressed }) => [styles.sideItem, active && styles.sideItemActive, pressed && { opacity: 0.75 }]}
    >
      <Icon name={icon} size={16} color={active ? '#FFFFFF' : colors.sidebarText} />
      <Text style={[styles.sideText, { color: colors.sidebarText }, active && styles.sideTextActive]}>{label}</Text>
    </Pressable>
  );
}

/**
 * Barre latérale (version bureau / tablette).
 */
export function Sidebar({ screen, selectedCategory, categoryStats, user, onNavigate, onExport, onOpenAccounts, onOpenLocations, onLogout }) {
  // Droits dans le dépôt : produits (administrateur, magasinier), caisse (administrateur, caissier).
  const canEditProducts = user?.role === 'ADMIN' || user?.role === 'MAGASINIER';
  const canSell = user?.role === 'ADMIN' || user?.role === 'CAISSIER';
  const { colors } = useTheme();

  return (
    <View style={[styles.sidebar, { backgroundColor: colors.sidebar }]}>
      <View style={styles.sidebarBrand}>
        <View style={styles.sidebarLogo}>
          <Image
            source={require('../../assets/logo.png')}
            style={styles.sidebarLogoImg}
            resizeMode="contain"
            accessibilityLabel="Logo KECLA SARL"
          />
        </View>
        <View style={{ flex: 1 }}>
          <Text style={[styles.sidebarTitle, { color: colors.sidebarText }]}>KECLA SARL</Text>
          <Text style={[styles.sidebarSub, { color: colors.sidebarMuted }]} numberOfLines={1}>
            {user?.locationName || 'Gestion de stock'}
          </Text>
        </View>
      </View>

      <ScrollView style={{ flex: 1 }} showsVerticalScrollIndicator={false}>
        <Text style={[styles.sideSection, { color: colors.sidebarMuted }]}>MENU</Text>
        <NavItem
          icon="grid-outline"
          label="Accueil"
          active={screen === 'dashboard'}
          onPress={() => onNavigate('dashboard')}
        />
        <NavItem
          icon="cube-outline"
          label="Stock"
          active={screen === 'category' && selectedCategory === 'all'}
          onPress={() => onNavigate('category', 'all')}
        />

        {canEditProducts ? (
        <Pressable
          onPress={() => onNavigate('new')}
          accessibilityRole="button"
          style={({ pressed }) => [
            styles.sideItemCta,
            { backgroundColor: screen === 'new' ? colors.accent : colors.primaryAction },
            pressed && { opacity: 0.85 },
          ]}
        >
          <Icon name="add-circle-outline" size={16} color="#FFFFFF" />
          <Text style={styles.sideTextCta}>Nouveau produit</Text>
        </Pressable>
        ) : null}

        {canSell ? (
          <>
            <NavItem
              icon="receipt-outline"
              label="Caisse"
              active={screen === 'pos'}
              onPress={() => onNavigate('pos')}
            />
            <NavItem
              icon="time-outline"
              label="Historique"
              active={screen === 'history'}
              onPress={() => onNavigate('history')}
            />
          </>
        ) : null}
        {onExport ? <NavItem icon="download-outline" label="Export Excel" active={false} onPress={onExport} /> : null}
        {onOpenLocations ? (
          <NavItem icon="business-outline" label="Mon dépôt" active={screen === 'locations'} onPress={onOpenLocations} />
        ) : null}
        {onOpenAccounts ? (
          <NavItem icon="people-outline" label="Comptes" active={screen === 'accounts'} onPress={onOpenAccounts} />
        ) : null}

        <Text style={[styles.sideSection, { marginTop: 18, color: colors.sidebarMuted }]}>STOCK PAR CATÉGORIE</Text>
        {categoryStats.map((cat) => {
          const active = screen === 'category' && selectedCategory === cat.key;
          return (
            <Pressable
              key={cat.key}
              onPress={() => onNavigate('category', cat.key)}
              accessibilityRole="button"
              style={({ pressed }) => [styles.sideCatItem, active && styles.sideItemActive, pressed && { opacity: 0.75 }]}
            >
              <View style={styles.sideCatLeft}>
                <Icon
                  name={cat.iconName || 'cube-outline'}
                  size={15}
                  color={active ? '#FFFFFF' : colors.sidebarMuted}
                />
                <Text
                  style={[styles.sideText, { color: colors.sidebarText }, active && styles.sideTextActive]}
                  numberOfLines={1}
                >
                  {cat.label}
                </Text>
              </View>
              <View style={styles.sideBadge}>
                <Text style={styles.sideBadgeText}>{cat.totalQty}</Text>
              </View>
            </Pressable>
          );
        })}
      </ScrollView>

      <View style={styles.sidebarThemeBox}>
        <ThemeSelector />
      </View>

      <View style={styles.sidebarFooter}>
        <View style={styles.sidebarUserRow}>
          <Icon name="person-circle-outline" size={18} color={colors.sidebarText} />
          <Text style={[styles.sidebarUser, { color: colors.sidebarText }]} numberOfLines={1}>
            {user?.name}
          </Text>
        </View>
        <Pressable
          onPress={onLogout}
          accessibilityRole="button"
          style={({ pressed }) => [styles.logoutBtn, pressed && { opacity: 0.75 }]}
        >
          <Text style={styles.logoutText}>Déconnexion</Text>
        </Pressable>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  sidebar: {
    width: 265,
    padding: spacing.lg,
    justifyContent: 'space-between',
    height: '100%',
  },
  sidebarBrand: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    paddingBottom: spacing.lg,
    borderBottomWidth: 1,
    borderColor: 'rgba(255,255,255,0.12)',
    marginBottom: 14,
  },
  sidebarLogo: {
    width: 44,
    height: 44,
    borderRadius: 10,
    backgroundColor: '#FFFFFF',
    padding: 3,
    alignItems: 'center',
    justifyContent: 'center',
  },
  sidebarLogoImg: { width: '100%', height: '100%' },
  sidebarTitle: { fontSize: 16, ...font('700') },
  sidebarSub: { fontSize: 11 },
  sideSection: {
    fontSize: 10,
    ...font('700'),
    letterSpacing: 1,
    marginBottom: 6,
    paddingHorizontal: spacing.sm,
  },
  sideItem: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
    paddingVertical: 10,
    paddingHorizontal: 10,
    borderRadius: 8,
    marginBottom: spacing.xs,
  },
  sideItemActive: { backgroundColor: 'rgba(255,255,255,0.14)' },
  sideText: { fontSize: 13, ...font('500'), flex: 1 },
  sideTextActive: { color: '#FFFFFF', ...font('700') },
  sideItemCta: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
    paddingVertical: 11,
    paddingHorizontal: spacing.md,
    borderRadius: 8,
    marginVertical: 6,
  },
  sideTextCta: { color: '#FFFFFF', fontSize: 13, ...font('700') },
  sideCatItem: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingVertical: spacing.sm,
    paddingHorizontal: 10,
    borderRadius: 8,
    marginBottom: 3,
  },
  sideCatLeft: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
    paddingRight: spacing.xs,
  },
  sideBadge: {
    backgroundColor: 'rgba(255,255,255,0.15)',
    paddingHorizontal: spacing.sm,
    paddingVertical: 2,
    borderRadius: radius.md,
  },
  sideBadgeText: { color: '#FFFFFF', fontSize: 11, ...font('700') },
  sidebarThemeBox: {
    paddingTop: spacing.sm,
    paddingBottom: spacing.sm,
  },
  sidebarFooter: {
    borderTopWidth: 1,
    borderColor: 'rgba(255,255,255,0.12)',
    paddingTop: spacing.md,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: spacing.sm,
  },
  sidebarUserRow: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.xs,
  },
  sidebarUser: { fontSize: 12, flex: 1 },
  logoutBtn: {
    backgroundColor: 'rgba(220,38,38,0.25)',
    paddingHorizontal: 10,
    paddingVertical: 6,
    borderRadius: radius.sm,
  },
  logoutText: { color: '#FCA5A5', fontSize: 11, ...font('700') },
});
