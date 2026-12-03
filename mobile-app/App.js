import React, { useState, useEffect, useCallback } from 'react';
import {
  Image,
  View,
  Text,
  Pressable,
  ScrollView,
  StyleSheet,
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
import {
  BottomNav,
  Button,
  EditProductModal,
  ExportModal,
  InvoicePreviewModal,
  ScreenHeader,
  ThemeSelector,
} from './src/components';
import {
  AuthScreen,
  CategoryScreen,
  DashboardScreen,
  HistoryScreen,
  NewItemScreen,
  PosScreen,
} from './src/screens';
import { ThemeProvider, radius, spacing, useTheme } from './src/theme';
import { triggerNotification } from './src/utils/feedback';

export default function App() {
  return (
    <SafeAreaProvider>
      <ThemeProvider>
        <AppShell />
      </ThemeProvider>
    </SafeAreaProvider>
  );
}

function AppShell() {
  const { colors, isDark } = useTheme();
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

  // Edit & Export & Invoice Modals
  const [editModalVisible, setEditModalVisible] = useState(false);
  const [editingItem, setEditingItem] = useState(null);
  const [exportModalVisible, setExportModalVisible] = useState(false);
  const [invoicePreviewVisible, setInvoicePreviewVisible] = useState(false);
  const [previewInvoice, setPreviewInvoice] = useState(null);
  const [loadingInvoiceId, setLoadingInvoiceId] = useState(null);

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
    const trimmedName = newName.trim();
    const trimmedUnit = newUnit.trim();
    if (!trimmedName || !newPrice) {
      showNotice(
        'Champs requis',
        'Veuillez sélectionner ou saisir le nom de la boisson et le prix en FCFA.'
      );
      return;
    }

    const isDuplicate = items.some(
      (it) =>
        (it.itemName || '').trim().toLowerCase() === trimmedName.toLowerCase() &&
        (it.unit || '').trim().toLowerCase() === trimmedUnit.toLowerCase()
    );
    if (isDuplicate) {
      triggerNotification('error');
      showNotice(
        'Produit déjà existant',
        `${trimmedName} (${trimmedUnit}) existe déjà dans votre inventaire.`
      );
      return;
    }

    setSavingNew(true);
    try {
      await apiRequest('/api/items', {
        method: 'POST',
        token,
        body: {
          itemName: trimmedName,
          categoryName: newCat.key,
          unitPrice: Number(newPrice),
          unit: trimmedUnit,
          initialStock: Number(newStock || 0),
          reorderLevel: 5,
        },
      });
      await loadDashboard();
      triggerNotification('success');
      navigateTo('category', newCat.key);
    } catch (err) {
      triggerNotification('error');
      showNotice('Erreur', err.message);
    } finally {
      setSavingNew(false);
    }
  }

  function openEditItem(item) {
    setEditingItem(item);
    setEditModalVisible(true);
  }

  async function saveEditItem({ itemID, itemName, categoryName, unit, unitPrice }) {
    if (!itemName || unitPrice == null) {
      showNotice('Attention', 'Nom et prix requis.');
      return;
    }
    try {
      await apiRequest(`/api/items/${itemID}`, {
        method: 'PUT',
        token,
        body: {
          itemName,
          categoryName,
          unitPrice,
          unit,
          reorderLevel: editingItem?.reorderLevel || 5,
        },
      });
      setEditModalVisible(false);
      triggerNotification('success');
      await loadDashboard();
    } catch (err) {
      triggerNotification('error');
      showNotice('Erreur', err.message);
    }
  }

  async function adjustStock({ itemID, operationType, quantity, reason }) {
    try {
      const res = await apiRequest('/api/stock/adjust', {
        method: 'POST',
        token,
        body: { itemID, operationType, quantity, reason },
      });
      triggerNotification('success');
      await loadDashboard();
      setEditingItem((prev) =>
        prev && prev.itemID === itemID
          ? { ...prev, currentStock: res.newStock }
          : prev
      );
      setEditModalVisible(false);
    } catch (err) {
      triggerNotification('error');
      showNotice('Erreur Stock', err.message);
    }
  }

  async function deleteItem(itemID) {
    try {
      await apiRequest(`/api/items/${itemID}`, { method: 'DELETE', token });
      triggerNotification('success');
      loadDashboard();
    } catch (err) {
      triggerNotification('error');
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

      let fullInvoice = {
        salesOrderID: data.salesOrderID,
        customerName: data.customerName,
        totalAmount: data.totalAmount,
        items: [...cart],
        date: new Date().toLocaleString('fr-FR'),
        paymentStatus: 'Paid',
      };

      try {
        const detail = await apiRequest(`/api/sales/${data.salesOrderID}`, { token });
        if (detail?.order) {
          fullInvoice = {
            ...detail.order,
            items: Array.isArray(detail.items) ? detail.items : [...cart],
          };
        }
      } catch {
        // Fallback to local snapshot if detail fetch fails
      }

      setLastInvoice(fullInvoice);
      setPreviewInvoice(fullInvoice);
      setInvoicePreviewVisible(true);
      setCart([]);
      setClientName('');
      triggerNotification('success');
      loadDashboard();
      loadSales();
    } catch (err) {
      triggerNotification('error');
      showNotice('Erreur Facture', err.message);
    } finally {
      setSubmittingInvoice(false);
    }
  }

  async function openHistoricalInvoice(salesOrderID) {
    if (loadingInvoiceId) return;
    setLoadingInvoiceId(salesOrderID);
    try {
      const detail = await apiRequest(`/api/sales/${salesOrderID}`, { token });
      if (detail?.order) {
        setPreviewInvoice({
          ...detail.order,
          items: Array.isArray(detail.items) ? detail.items : [],
        });
        setInvoicePreviewVisible(true);
      }
    } catch (err) {
      triggerNotification('error');
      showNotice('Erreur Facture', err.message);
    } finally {
      setLoadingInvoiceId(null);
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
    );
  }

  const SidebarContent = () => (
    <View style={[styles.sidebar, { backgroundColor: colors.sidebar }]}>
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
          <Text style={[styles.sidebarTitle, { color: colors.sidebarText }]}>KeclaSARL</Text>
          <Text style={[styles.sidebarSub, { color: colors.sidebarMuted }]}>
            Yaoundé • Jouvence
          </Text>
        </View>
      </View>

      <ScrollView style={{ flex: 1 }} showsVerticalScrollIndicator={false}>
        <Text style={[styles.sideSection, { color: colors.sidebarMuted }]}>MENU PRINCIPAL</Text>
        <Pressable
          onPress={() => navigateTo('dashboard')}
          accessibilityRole="button"
          style={({ pressed }) => [
            styles.sideItem,
            screen === 'dashboard' && styles.sideItemActive,
            pressed && { opacity: 0.75 },
          ]}
        >
          <Ionicons
            name="grid-outline"
            size={16}
            color={screen === 'dashboard' ? '#FFFFFF' : colors.sidebarText}
          />
          <Text
            style={[
              styles.sideText,
              { color: colors.sidebarText },
              screen === 'dashboard' && styles.sideTextActive,
            ]}
          >
            Tableau de bord
          </Text>
        </Pressable>

        <Pressable
          onPress={() => navigateTo('new')}
          accessibilityRole="button"
          style={({ pressed }) => [
            styles.sideItemCta,
            { backgroundColor: screen === 'new' ? colors.accent : colors.primaryAction },
            pressed && { opacity: 0.85 },
          ]}
        >
          <Ionicons name="add-circle-outline" size={16} color="#FFFFFF" />
          <Text style={styles.sideTextCta}>Nouvel Enregistrement</Text>
        </Pressable>

        <Pressable
          onPress={() => navigateTo('pos')}
          accessibilityRole="button"
          style={({ pressed }) => [
            styles.sideItem,
            screen === 'pos' && styles.sideItemActive,
            pressed && { opacity: 0.75 },
          ]}
        >
          <Ionicons
            name="receipt-outline"
            size={16}
            color={screen === 'pos' ? '#FFFFFF' : colors.sidebarText}
          />
          <Text
            style={[
              styles.sideText,
              { color: colors.sidebarText },
              screen === 'pos' && styles.sideTextActive,
            ]}
          >
            Caisse & Facture
          </Text>
        </Pressable>

        <Pressable
          onPress={() => navigateTo('history')}
          accessibilityRole="button"
          style={({ pressed }) => [
            styles.sideItem,
            screen === 'history' && styles.sideItemActive,
            pressed && { opacity: 0.75 },
          ]}
        >
          <Ionicons
            name="time-outline"
            size={16}
            color={screen === 'history' ? '#FFFFFF' : colors.sidebarText}
          />
          <Text
            style={[
              styles.sideText,
              { color: colors.sidebarText },
              screen === 'history' && styles.sideTextActive,
            ]}
          >
            Historique Factures
          </Text>
        </Pressable>

        <Pressable
          onPress={() => setExportModalVisible(true)}
          accessibilityRole="button"
          style={({ pressed }) => [styles.sideItem, pressed && { opacity: 0.75 }]}
        >
          <Ionicons name="download-outline" size={16} color={colors.sidebarText} />
          <Text style={[styles.sideText, { color: colors.sidebarText }]}>
            Exporter (.xlsx)
          </Text>
        </Pressable>

        <Text style={[styles.sideSection, { marginTop: 18, color: colors.sidebarMuted }]}>
          CATÉGORIES (RESTANT)
        </Text>
        {categoryStats.map((cat) => {
          const active = screen === 'category' && selectedCategory === cat.key;
          return (
            <Pressable
              key={cat.key}
              onPress={() => navigateTo('category', cat.key)}
              accessibilityRole="button"
              style={({ pressed }) => [
                styles.sideCatItem,
                active && styles.sideItemActive,
                pressed && { opacity: 0.75 },
              ]}
            >
              <View style={styles.sideCatLeft}>
                <Ionicons
                  name={cat.iconName || 'cube-outline'}
                  size={15}
                  color={active ? '#FFFFFF' : colors.sidebarMuted}
                />
                <Text
                  style={[
                    styles.sideText,
                    { color: colors.sidebarText },
                    active && styles.sideTextActive,
                  ]}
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
          <Ionicons name="person-circle-outline" size={18} color={colors.sidebarText} />
          <Text style={[styles.sidebarUser, { color: colors.sidebarText }]} numberOfLines={1}>
            {user?.name}
          </Text>
        </View>
        <Pressable
          onPress={() => {
            setToken(null);
            setUser(null);
          }}
          accessibilityRole="button"
          style={({ pressed }) => [styles.logoutBtn, pressed && { opacity: 0.75 }]}
        >
          <Text style={styles.logoutText}>Déconnexion</Text>
        </Pressable>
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
      ? activeCatStats.label
      : screen === 'new'
      ? 'Nouvel Enregistrement'
      : screen === 'pos'
      ? 'Caisse & Facture Client'
      : 'Historique des Factures';

  return (
    <SafeAreaView
      style={[styles.safe, { backgroundColor: colors.bg }]}
      edges={isDesktop ? ['top', 'bottom', 'left', 'right'] : ['top', 'left', 'right']}
    >
      <StatusBar style={isDark ? 'light' : 'dark'} />
      <View style={styles.shell}>
        {isDesktop && <SidebarContent />}

        <KeyboardAvoidingView
          style={[styles.mainArea, { backgroundColor: colors.bg }]}
          behavior={Platform.OS === 'ios' ? 'padding' : undefined}
        >
          <ScreenHeader
            title={screenTitle}
            subtitle="KeclaSARL • Yaoundé, Jouvence"
            rightAction={
              <View style={styles.headerActions}>
                {!isDesktop && <ThemeSelector compact />}
                <Button
                  title="Excel"
                  onPress={() => setExportModalVisible(true)}
                  variant="secondary"
                  size="md"
                  leftIcon={<Ionicons name="download-outline" size={16} color={colors.primary} />}
                  style={styles.headerCta}
                />
                {isDesktop && (
                  <Button
                    title="+ Enregistrer"
                    onPress={() => navigateTo('new')}
                    size="md"
                    style={styles.headerCta}
                  />
                )}
                {!isDesktop && (
                  <Pressable
                    onPress={() => {
                      setToken(null);
                      setUser(null);
                    }}
                    accessibilityRole="button"
                    accessibilityLabel="Déconnexion"
                    style={({ pressed }) => [
                      styles.mobileLogoutBtn,
                      { backgroundColor: colors.dangerSoft },
                      pressed && { opacity: 0.75 },
                    ]}
                  >
                    <Ionicons name="log-out-outline" size={20} color={colors.danger} />
                  </Pressable>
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
                onEditItem={openEditItem}
                onDeleteItem={deleteItem}
              />
            )}

            {screen === 'new' && (
              <NewItemScreen
                items={items}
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
                onOpenInvoice={(inv) => {
                  setPreviewInvoice(inv);
                  setInvoicePreviewVisible(true);
                }}
              />
            )}

            {screen === 'history' && (
              <HistoryScreen
                orders={orders}
                onOpenInvoice={openHistoricalInvoice}
                loadingInvoiceId={loadingInvoiceId}
              />
            )}
          </View>

          {!isDesktop && <BottomNav activeScreen={screen} onNavigate={navigateTo} />}
        </KeyboardAvoidingView>
      </View>

      <EditProductModal
        visible={editModalVisible}
        item={editingItem}
        isDesktop={isDesktop}
        onClose={() => setEditModalVisible(false)}
        onSaveInfo={saveEditItem}
        onAdjustStock={adjustStock}
      />

      <ExportModal
        visible={exportModalVisible}
        token={token}
        items={items}
        isDesktop={isDesktop}
        onClose={() => setExportModalVisible(false)}
      />

      <InvoicePreviewModal
        visible={invoicePreviewVisible}
        invoice={previewInvoice}
        isDesktop={isDesktop}
        onClose={() => setInvoicePreviewVisible(false)}
      />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safe: { flex: 1 },
  shell: { flex: 1, flexDirection: 'row' },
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
  sidebarTitle: { fontSize: 16, fontWeight: '700' },
  sidebarSub: { fontSize: 11 },
  sideSection: {
    fontSize: 10,
    fontWeight: '700',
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
  sideText: { fontSize: 13, fontWeight: '500', flex: 1 },
  sideTextActive: { color: '#FFFFFF', fontWeight: '700' },
  sideItemCta: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
    paddingVertical: 11,
    paddingHorizontal: spacing.md,
    borderRadius: 8,
    marginVertical: 6,
  },
  sideTextCta: { color: '#FFFFFF', fontSize: 13, fontWeight: '700' },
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
  sideBadgeText: { color: '#FFFFFF', fontSize: 11, fontWeight: '700' },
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
  logoutText: { color: '#FCA5A5', fontSize: 11, fontWeight: '700' },
  mainArea: { flex: 1 },
  headerActions: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.xs + 2,
  },
  headerCta: {
    minHeight: 36,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.xs,
  },
  mobileLogoutBtn: {
    width: 36,
    height: 36,
    borderRadius: radius.sm,
    alignItems: 'center',
    justifyContent: 'center',
  },
  contentWrap: { flex: 1 },
});
