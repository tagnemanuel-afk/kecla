import React, { useState, useEffect, useCallback } from 'react';
import {
  Image,
  View,
  Text,
  TouchableOpacity,
  ScrollView,
  StyleSheet,
  Modal,
  Alert,
  Platform,
  KeyboardAvoidingView,
  useWindowDimensions,
} from 'react-native';
import { SafeAreaProvider, SafeAreaView } from 'react-native-safe-area-context';
import { Ionicons } from '@expo/vector-icons';
import { StatusBar } from 'expo-status-bar';
import { apiRequest, getApiUrl, setApiUrl } from './src/api';
import { CATEGORIES, getCategoryMeta } from './src/constants';
import { BottomNav, Button, Input, ScreenHeader } from './src/components';
import {
  AuthScreen,
  CategoryScreen,
  DashboardScreen,
  HistoryScreen,
  NewItemScreen,
  PosScreen,
} from './src/screens';
import { colors, radius, spacing, typography } from './src/theme';

export default function App() {
  const { width } = useWindowDimensions();
  const isDesktop = width >= 768;

  const [token, setToken] = useState(null);
  const [user, setUser] = useState(null);
  const [authMode, setAuthMode] = useState('login');
  const [serverUrl, setServerUrl] = useState(getApiUrl());

  // Auth form
  const [userID, setUserID] = useState('');
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [authLoading, setAuthLoading] = useState(false);
  const [authError, setAuthError] = useState('');

  // Navigation: 'dashboard' | 'category' | 'new' | 'pos' | 'history'
  const [screen, setScreen] = useState('dashboard');
  const [selectedCategory, setSelectedCategory] = useState(CATEGORIES[0].key);

  // Data
  const [loading, setLoading] = useState(false);
  const [summary, setSummary] = useState({
    totalItems: 0,
    totalUnits: 0,
    totalValue: 0,
    lowStockItems: 0,
  });
  const [items, setItems] = useState([]);
  const [search, setSearch] = useState('');

  // Guided "Nouvel Enregistrement" form
  const [newCat, setNewCat] = useState(null);
  const [newUnit, setNewUnit] = useState('Casier 12');
  const [newName, setNewName] = useState('');
  const [newPrice, setNewPrice] = useState('');
  const [newStock, setNewStock] = useState('0');
  const [savingNew, setSavingNew] = useState(false);

  // Edit Modal
  const [editModalVisible, setEditModalVisible] = useState(false);
  const [editingItem, setEditingItem] = useState(null);
  const [eName, setEName] = useState('');
  const [eUnit, setEUnit] = useState('Casier 12');
  const [ePrice, setEPrice] = useState('');

  // POS / Facture
  const [clientName, setClientName] = useState('');
  const [cart, setCart] = useState([]);
  const [lastInvoice, setLastInvoice] = useState(null);
  const [orders, setOrders] = useState([]);
  const [submittingInvoice, setSubmittingInvoice] = useState(false);

  const showNotice = (title, msg) => {
    if (Platform.OS === 'web') window.alert(`${title}: ${msg}`);
    else Alert.alert(title, msg);
  };

  const loadDashboard = useCallback(async () => {
    if (!token) return;
    setLoading(true);
    try {
      const data = await apiRequest('/api/dashboard', { token });
      setSummary(
        data.summary || {
          totalItems: 0,
          totalUnits: 0,
          totalValue: 0,
          lowStockItems: 0,
        }
      );
      setItems(Array.isArray(data.items) ? data.items : []);
    } catch (err) {
      showNotice('Erreur', err.message);
    } finally {
      setLoading(false);
    }
  }, [token]);

  const loadSales = useCallback(async () => {
    if (!token) return;
    try {
      const data = await apiRequest('/api/sales', { token });
      setOrders(Array.isArray(data.orders) ? data.orders : []);
    } catch (err) {
      showNotice('Erreur', err.message);
    }
  }, [token]);

  useEffect(() => {
    if (token) {
      loadDashboard();
      loadSales();
    }
  }, [token, loadDashboard, loadSales]);

  async function handleAuth() {
    setAuthError('');
    setApiUrl(serverUrl);
    setAuthLoading(true);
    try {
      const endpoint =
        authMode === 'register' ? '/api/auth/register' : '/api/auth/login';
      const body =
        authMode === 'register'
          ? { userID, name, email, password }
          : { userID, password };
      const data = await apiRequest(endpoint, { method: 'POST', body });
      setToken(data.token);
      setUser(data.user);
    } catch (err) {
      setAuthError(err.message);
    } finally {
      setAuthLoading(false);
    }
  }

  function navigateTo(nextScreen, catKey) {
    if (catKey) setSelectedCategory(catKey);
    if (nextScreen === 'new') {
      setNewCat(null);
      setNewName('');
      setNewPrice('');
      setNewStock('0');
    }
    setScreen(nextScreen);
  }

  function selectNewCategory(cat) {
    setNewCat(cat);
    setNewUnit(cat.defaultUnit);
  }

  async function saveNewProduct() {
    if (!newCat) return;
    if (!newName.trim() || !newPrice) {
      showNotice(
        'Champs requis',
        'Veuillez saisir le nom de la boisson et le prix en FCFA.'
      );
      return;
    }
    setSavingNew(true);
    try {
      await apiRequest('/api/items', {
        method: 'POST',
        token,
        body: {
          itemName: newName.trim(),
          categoryName: newCat.key,
          unitPrice: Number(newPrice),
          unit: newUnit,
          initialStock: Number(newStock || 0),
          reorderLevel: 5,
        },
      });
      await loadDashboard();
      navigateTo('category', newCat.key);
    } catch (err) {
      showNotice('Erreur', err.message);
    } finally {
      setSavingNew(false);
    }
  }

  function openEditItem(item) {
    setEditingItem(item);
    setEName(item.itemName || '');
    setEUnit(item.unit || 'Casier 12');
    setEPrice(String(item.unitPrice || ''));
    setEditModalVisible(true);
  }

  async function saveEditItem() {
    if (!eName.trim() || !ePrice) {
      showNotice('Attention', 'Nom et prix requis.');
      return;
    }
    try {
      await apiRequest(`/api/items/${editingItem.itemID}`, {
        method: 'PUT',
        token,
        body: {
          itemName: eName.trim(),
          unitPrice: Number(ePrice),
          unit: eUnit,
          reorderLevel: 5,
        },
      });
      setEditModalVisible(false);
      loadDashboard();
    } catch (err) {
      showNotice('Erreur', err.message);
    }
  }

  async function adjustStock(itemID, delta) {
    try {
      await apiRequest('/api/stock/adjust', {
        method: 'POST',
        token,
        body: { itemID, delta },
      });
      loadDashboard();
    } catch (err) {
      showNotice('Erreur', err.message);
    }
  }

  async function deleteItem(itemID) {
    try {
      await apiRequest(`/api/items/${itemID}`, { method: 'DELETE', token });
      loadDashboard();
    } catch (err) {
      showNotice('Erreur', err.message);
    }
  }

  function addToCart(item) {
    setCart((prev) => {
      const existing = prev.find((c) => c.itemID === item.itemID);
      if (existing) {
        return prev.map((c) =>
          c.itemID === item.itemID ? { ...c, quantity: c.quantity + 1 } : c
        );
      }
      return [
        ...prev,
        {
          itemID: item.itemID,
          itemName: item.itemName,
          unitPrice: Number(item.unitPrice),
          quantity: 1,
        },
      ];
    });
  }

  function updateCartQty(itemID, delta) {
    setCart((prev) =>
      prev
        .map((c) =>
          c.itemID === itemID ? { ...c, quantity: c.quantity + delta } : c
        )
        .filter((c) => c.quantity > 0)
    );
  }

  async function submitInvoice() {
    if (submittingInvoice) return;
    if (!clientName.trim()) {
      showNotice('Client requis', 'Veuillez saisir le nom du client.');
      return;
    }
    if (cart.length === 0) {
      showNotice('Panier vide', 'Ajoutez au moins une boisson.');
      return;
    }
    setSubmittingInvoice(true);
    try {
      const data = await apiRequest('/api/sales', {
        method: 'POST',
        token,
        body: { customerName: clientName.trim(), items: cart },
      });
      setLastInvoice({
        salesOrderID: data.salesOrderID,
        customerName: data.customerName,
        totalAmount: data.totalAmount,
        items: [...cart],
        date: new Date().toLocaleString('fr-FR'),
      });
      setCart([]);
      setClientName('');
      loadDashboard();
      loadSales();
    } catch (err) {
      showNotice('Erreur Facture', err.message);
    } finally {
      setSubmittingInvoice(false);
    }
  }

  const categoryStats = CATEGORIES.map((cat) => {
    const catItems = items.filter(
      (it) => getCategoryMeta(it.categoryName).key === cat.key
    );
    const totalQty = catItems.reduce(
      (s, it) => s + Number(it.currentStock || 0),
      0
    );
    const totalVal = catItems.reduce(
      (s, it) => s + Number(it.currentStock || 0) * Number(it.unitPrice || 0),
      0
    );
    return { ...cat, items: catItems, totalQty, totalVal };
  });

  if (!token) {
    return (
      <SafeAreaProvider>
        <AuthScreen
          authMode={authMode}
          setAuthMode={setAuthMode}
          name={name}
          setName={setName}
          email={email}
          setEmail={setEmail}
          userID={userID}
          setUserID={setUserID}
          password={password}
          setPassword={setPassword}
          serverUrl={serverUrl}
          setServerUrl={setServerUrl}
          authLoading={authLoading}
          authError={authError}
          setAuthError={setAuthError}
          onSubmit={handleAuth}
        />
      </SafeAreaProvider>
    );
  }

  const SidebarContent = () => (
    <View style={styles.sidebar}>
      <View style={styles.sidebarBrand}>
        <View style={styles.sidebarLogo}>
          <Image
            source={require('./assets/logo.png')}
            style={styles.sidebarLogoImg}
            resizeMode="contain"
            accessibilityLabel="Logo KeclaSARL"
          />
        </View>
        <View style={{ flex: 1 }}>
          <Text style={styles.sidebarTitle}>KeclaSARL</Text>
          <Text style={styles.sidebarSub}>Yaoundé • Jouvence</Text>
        </View>
      </View>

      <ScrollView style={{ flex: 1 }} showsVerticalScrollIndicator={false}>
        <Text style={styles.sideSection}>MENU PRINCIPAL</Text>
        <TouchableOpacity
          onPress={() => navigateTo('dashboard')}
          style={[styles.sideItem, screen === 'dashboard' && styles.sideItemActive]}
        >
          <Text style={[styles.sideText, screen === 'dashboard' && styles.sideTextActive]}>
            📊 Tableau de bord
          </Text>
        </TouchableOpacity>

        <TouchableOpacity
          onPress={() => navigateTo('new')}
          style={[
            styles.sideItemCta,
            screen === 'new' && { backgroundColor: colors.accent },
          ]}
        >
          <Text style={styles.sideTextCta}>➕ Nouvel Enregistrement</Text>
        </TouchableOpacity>

        <TouchableOpacity
          onPress={() => navigateTo('pos')}
          style={[styles.sideItem, screen === 'pos' && styles.sideItemActive]}
        >
          <Text style={[styles.sideText, screen === 'pos' && styles.sideTextActive]}>
            🧾 Caisse & Facture
          </Text>
        </TouchableOpacity>

        <TouchableOpacity
          onPress={() => navigateTo('history')}
          style={[styles.sideItem, screen === 'history' && styles.sideItemActive]}
        >
          <Text style={[styles.sideText, screen === 'history' && styles.sideTextActive]}>
            📜 Historique Factures
          </Text>
        </TouchableOpacity>

        <Text style={[styles.sideSection, { marginTop: 18 }]}>
          CATÉGORIES (RESTANT)
        </Text>
        {categoryStats.map((cat) => {
          const active = screen === 'category' && selectedCategory === cat.key;
          return (
            <TouchableOpacity
              key={cat.key}
              onPress={() => navigateTo('category', cat.key)}
              style={[styles.sideCatItem, active && styles.sideItemActive]}
            >
              <Text
                style={[styles.sideText, active && styles.sideTextActive]}
                numberOfLines={1}
              >
                {cat.icon} {cat.label}
              </Text>
              <View style={styles.sideBadge}>
                <Text style={styles.sideBadgeText}>{cat.totalQty}</Text>
              </View>
            </TouchableOpacity>
          );
        })}
      </ScrollView>

      <View style={styles.sidebarFooter}>
        <Text style={styles.sidebarUser} numberOfLines={1}>
          👤 {user?.name}
        </Text>
        <TouchableOpacity
          onPress={() => {
            setToken(null);
            setUser(null);
          }}
          style={styles.logoutBtn}
        >
          <Text style={styles.logoutText}>Déconnexion</Text>
        </TouchableOpacity>
      </View>
    </View>
  );

  const activeCatStats =
    categoryStats.find((c) => c.key === selectedCategory) || categoryStats[0];
  const normalizedSearch = search.trim().toLowerCase();
  const filteredItems = items.filter((it) =>
    `${it.itemName} ${it.categoryName || ''}`
      .toLowerCase()
      .includes(normalizedSearch)
  );
  const cartTotal = cart.reduce((s, c) => s + c.quantity * c.unitPrice, 0);

  const screenTitle =
    screen === 'dashboard'
      ? 'Tableau de bord Magasin'
      : screen === 'category'
      ? `${activeCatStats.icon} ${activeCatStats.label}`
      : screen === 'new'
      ? '➕ Nouvel Enregistrement'
      : screen === 'pos'
      ? '🧾 Caisse & Facture Client'
      : '📜 Historique des Factures';

  return (
    <SafeAreaProvider>
      <SafeAreaView
        style={styles.safe}
        edges={isDesktop ? ['top', 'bottom', 'left', 'right'] : ['top', 'left', 'right']}
      >
        <StatusBar style="dark" />
        <View style={styles.shell}>
          {isDesktop && <SidebarContent />}

          <KeyboardAvoidingView
            style={styles.mainArea}
            behavior={Platform.OS === 'ios' ? 'padding' : undefined}
          >
            <ScreenHeader
              title={screenTitle}
              subtitle="KeclaSARL • Yaoundé, Jouvence"
              rightAction={
                <View style={styles.headerActions}>
                  <Button
                    title="+ Enregistrer"
                    onPress={() => navigateTo('new')}
                    size="md"
                    style={styles.headerCta}
                  />
                  {!isDesktop && (
                    <TouchableOpacity
                      onPress={() => {
                        setToken(null);
                        setUser(null);
                      }}
                      accessibilityRole="button"
                      accessibilityLabel="Déconnexion"
                      style={styles.mobileLogoutBtn}
                    >
                      <Ionicons
                        name="log-out-outline"
                        size={20}
                        color={colors.danger}
                      />
                    </TouchableOpacity>
                  )}
                </View>
              }
            />

            <View style={styles.contentWrap}>
              {screen === 'dashboard' && (
                <DashboardScreen
                  summary={summary}
                  categoryStats={categoryStats}
                  filteredItems={filteredItems}
                  search={search}
                  setSearch={setSearch}
                  loading={loading}
                  onNavigate={navigateTo}
                  onAdjustStock={adjustStock}
                  onEditItem={openEditItem}
                  onDeleteItem={deleteItem}
                />
              )}

              {screen === 'category' && (
                <CategoryScreen
                  categoryStats={categoryStats}
                  activeCatStats={activeCatStats}
                  onSelectCategory={(catKey) => setSelectedCategory(catKey)}
                  onAddInCategory={(cat) => {
                    setScreen('new');
                    selectNewCategory(cat);
                  }}
                  onAdjustStock={adjustStock}
                  onEditItem={openEditItem}
                  onDeleteItem={deleteItem}
                />
              )}

              {screen === 'new' && (
                <NewItemScreen
                  newCat={newCat}
                  setNewCat={setNewCat}
                  selectNewCategory={selectNewCategory}
                  newUnit={newUnit}
                  setNewUnit={setNewUnit}
                  newName={newName}
                  setNewName={setNewName}
                  newPrice={newPrice}
                  setNewPrice={setNewPrice}
                  newStock={newStock}
                  setNewStock={setNewStock}
                  savingNew={savingNew}
                  onSave={saveNewProduct}
                />
              )}

              {screen === 'pos' && (
                <PosScreen
                  clientName={clientName}
                  setClientName={setClientName}
                  items={items}
                  cart={cart}
                  cartTotal={cartTotal}
                  lastInvoice={lastInvoice}
                  submittingInvoice={submittingInvoice}
                  onAddToCart={addToCart}
                  onUpdateCartQty={updateCartQty}
                  onSubmitInvoice={submitInvoice}
                />
              )}

              {screen === 'history' && <HistoryScreen orders={orders} />}
            </View>

            {!isDesktop && (
              <BottomNav activeScreen={screen} onNavigate={navigateTo} />
            )}
          </KeyboardAvoidingView>
        </View>

        {/* Edit Modal */}
        <Modal visible={editModalVisible} transparent animationType="fade">
          <KeyboardAvoidingView
            style={styles.modalOverlay}
            behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
          >
            <View style={styles.modalCard}>
              <Text style={styles.modalTitle}>Modifier la boisson</Text>
              <Input label="Nom" value={eName} onChangeText={setEName} />
              <Text style={styles.label}>Conditionnement (sélectionner)</Text>
              <View style={styles.unitGrid}>
                {[
                  'Casier 12',
                  'Casier 24',
                  'Pack 6',
                  'Pack 12',
                  'Carton 12',
                  'Palette',
                  'Bouteille',
                ].map((u) => (
                  <TouchableOpacity
                    key={u}
                    onPress={() => setEUnit(u)}
                    style={[styles.unitChip, eUnit === u && styles.unitChipActive]}
                  >
                    <Text
                      style={[
                        styles.unitChipText,
                        eUnit === u && styles.unitChipTextActive,
                      ]}
                    >
                      {u}
                    </Text>
                  </TouchableOpacity>
                ))}
              </View>
              <Input
                label="Prix unitaire (FCFA)"
                value={ePrice}
                onChangeText={setEPrice}
                keyboardType="numeric"
              />
              <View style={styles.modalActions}>
                <Button
                  title="Annuler"
                  onPress={() => setEditModalVisible(false)}
                  variant="ghost"
                  style={{ flex: 1 }}
                />
                <Button
                  title="Enregistrer"
                  onPress={saveEditItem}
                  variant="primary"
                  style={{ flex: 1 }}
                />
              </View>
            </View>
          </KeyboardAvoidingView>
        </Modal>
      </SafeAreaView>
    </SafeAreaProvider>
  );
}

const styles = StyleSheet.create({
  safe: { flex: 1, backgroundColor: colors.bg },
  shell: { flex: 1, flexDirection: 'row' },
  sidebar: {
    width: 265,
    backgroundColor: colors.sidebar,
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
    borderColor: 'rgba(255,255,255,0.1)',
    marginBottom: 14,
  },
  sidebarLogo: {
    width: 44,
    height: 44,
    borderRadius: 10,
    backgroundColor: colors.surface,
    padding: 3,
    alignItems: 'center',
    justifyContent: 'center',
  },
  sidebarLogoImg: { width: '100%', height: '100%' },
  sidebarTitle: { color: colors.onPrimary, fontSize: 16, fontWeight: '700' },
  sidebarSub: { color: colors.sidebarMuted, fontSize: 11 },
  sideSection: {
    color: colors.sidebarMuted,
    fontSize: 10,
    fontWeight: '700',
    letterSpacing: 1,
    marginBottom: 6,
    paddingHorizontal: spacing.sm,
  },
  sideItem: {
    paddingVertical: 10,
    paddingHorizontal: 10,
    borderRadius: 10,
    marginBottom: spacing.xs,
  },
  sideItemActive: { backgroundColor: 'rgba(255,255,255,0.14)' },
  sideText: { color: colors.sidebarText, fontSize: 13, fontWeight: '500', flex: 1 },
  sideTextActive: { color: colors.onPrimary, fontWeight: '700' },
  sideItemCta: {
    backgroundColor: colors.primaryLight,
    paddingVertical: 11,
    paddingHorizontal: spacing.md,
    borderRadius: 10,
    marginVertical: 6,
  },
  sideTextCta: { color: colors.onPrimary, fontSize: 13, fontWeight: '700' },
  sideCatItem: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingVertical: spacing.sm,
    paddingHorizontal: 10,
    borderRadius: 10,
    marginBottom: 3,
  },
  sideBadge: {
    backgroundColor: 'rgba(255,255,255,0.15)',
    paddingHorizontal: spacing.sm,
    paddingVertical: 2,
    borderRadius: radius.md,
  },
  sideBadgeText: { color: colors.onPrimary, fontSize: 11, fontWeight: '700' },
  sidebarFooter: {
    borderTopWidth: 1,
    borderColor: 'rgba(255,255,255,0.1)',
    paddingTop: spacing.md,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: spacing.sm,
  },
  sidebarUser: { color: colors.sidebarText, fontSize: 12, flex: 1 },
  logoutBtn: {
    backgroundColor: 'rgba(220,38,38,0.25)',
    paddingHorizontal: 10,
    paddingVertical: 6,
    borderRadius: radius.sm,
  },
  logoutText: { color: '#FCA5A5', fontSize: 11, fontWeight: '700' },
  mainArea: { flex: 1, backgroundColor: colors.bg },
  headerActions: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
  },
  headerCta: {
    minHeight: 38,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.xs,
  },
  mobileLogoutBtn: {
    width: 38,
    height: 38,
    borderRadius: radius.sm,
    backgroundColor: colors.dangerSoft,
    alignItems: 'center',
    justifyContent: 'center',
  },
  contentWrap: { flex: 1 },
  modalOverlay: {
    flex: 1,
    backgroundColor: colors.scrim,
    justifyContent: 'center',
    padding: 18,
  },
  modalCard: {
    backgroundColor: colors.surface,
    borderRadius: radius.lg,
    padding: spacing.xl,
    maxWidth: 460,
    width: '100%',
    alignSelf: 'center',
  },
  modalTitle: {
    ...typography.headline,
    marginBottom: spacing.md,
    color: colors.text,
  },
  label: {
    ...typography.caption,
    fontWeight: '600',
    color: colors.text,
    marginBottom: spacing.xs,
  },
  unitGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.sm,
    marginBottom: 14,
  },
  unitChip: {
    paddingHorizontal: 14,
    paddingVertical: 10,
    borderRadius: 10,
    borderWidth: 1.5,
    borderColor: colors.border,
    backgroundColor: colors.bg,
  },
  unitChipActive: {
    borderColor: colors.primary,
    backgroundColor: colors.primarySoft,
  },
  unitChipText: { ...typography.callout, color: colors.text },
  unitChipTextActive: { color: colors.primary, fontWeight: '700' },
  modalActions: {
    flexDirection: 'row',
    gap: 10,
    marginTop: spacing.sm,
  },
});
