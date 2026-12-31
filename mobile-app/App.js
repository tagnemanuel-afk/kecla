import React, { useState, useEffect, useCallback, useMemo, useRef } from 'react';
import {
  ActivityIndicator,
  Text,
  View,
  Pressable,
  StyleSheet,
  Platform,
  KeyboardAvoidingView,
  useWindowDimensions,
} from 'react-native';
import { SafeAreaProvider, SafeAreaView } from 'react-native-safe-area-context';
import { Icon } from './src/components/Icon';
import { StatusBar } from 'expo-status-bar';
import { apiRequest, getApiUrl } from './src/api';
import { CATEGORIES, getCategoryMeta } from './src/constants';
import {
  BottomNav,
  Button,
  EditProductModal,
  ExportModal,
  InvoicePreviewModal,
  ScreenHeader,
  Sidebar,
  QuickStockModal,
} from './src/components';
import {
  AccountsScreen,
  AuthScreen,
  CataloguePricesScreen,
  CategoryScreen,
  CreateDepotScreen,
  DashboardScreen,
  HistoryScreen,
  LocationsScreen,
  NewItemScreen,
  PosScreen,
  SettingsScreen,
} from './src/screens';
import { useFonts } from 'expo-font';
import { appFonts, font, radius, spacing, ThemeProvider, useTheme } from './src/theme';
import { useSession } from './src/hooks/useSession';
import { useCart } from './src/hooks/useCart';
import { useSalesHistory } from './src/hooks/useSalesHistory';
import { useLiveRefresh } from './src/hooks/useLiveRefresh';
import { parseAmount } from './src/utils/number';
import { confirmAction, showNotice } from './src/utils/confirm';
import { triggerNotification } from './src/utils/feedback';
import { registerServiceWorker } from './src/utils/pwa';

const EMPTY_SUMMARY = { totalItems: 0, totalUnits: 0, totalValue: 0, lowStockItems: 0 };

// Titres courts : ils doivent tenir sur un écran de téléphone.
const SCREEN_TITLES = {
  dashboard: 'Accueil',
  new: 'Nouveau produit',
  pos: 'Caisse',
  history: 'Historique',
  settings: 'Réglages',
  accounts: 'Comptes',
  locations: 'Mon dépôt',
};

// Le super admin a son propre espace : la liste des dépôts et les comptes administrateurs.
const SUPER_TABS = [
  { key: 'locations', label: 'Dépôts', icon: 'business-outline', activeIcon: 'business' },
  { key: 'accounts', label: 'Administrateurs', icon: 'people-outline', activeIcon: 'people' },
  { key: 'catalogue', label: 'Prix', icon: 'pricetag-outline', activeIcon: 'pricetag' },
  { key: 'settings', label: 'Réglages', icon: 'settings-outline', activeIcon: 'settings' },
];
const SUPER_TITLES = {
  locations: 'Dépôts',
  accounts: 'Administrateurs',
  catalogue: 'Prix du catalogue',
  settings: 'Réglages',
};

/** Écrans permis selon le rôle, dans un dépôt. */
function allowedScreens(role) {
  const base = ['dashboard', 'category', 'settings'];
  if (role === 'ADMIN') return new Set([...base, 'new', 'pos', 'history', 'accounts', 'locations']);
  if (role === 'MAGASINIER') return new Set([...base, 'new']);
  return new Set([...base, 'pos', 'history']); // caissier
}

registerServiceWorker();

export default function App() {
  // Polices Inter : en cas d'échec de chargement, l'app s'affiche quand même (police du système).
  const [fontsLoaded, fontError] = useFonts(appFonts);
  if (!fontsLoaded && !fontError) return null;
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

  const { token, user, restoring, sessionMessage, authenticate, logout, refreshUser } = useSession();

  // Formulaire de connexion
  const [authMode, setAuthMode] = useState('login');
  const [serverUrl, setServerUrl] = useState(getApiUrl());
  const [userID, setUserID] = useState('');
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [setupCode, setSetupCode] = useState('');
  const [authLoading, setAuthLoading] = useState(false);
  const [authError, setAuthError] = useState('');

  // Navigation : 'dashboard' | 'category' | 'new' | 'pos' | 'history' | 'settings' | 'accounts'
  const [screen, setScreen] = useState('dashboard');
  const [selectedCategory, setSelectedCategory] = useState('all');

  // Données
  const [loading, setLoading] = useState(false);
  const [refreshing, setRefreshing] = useState(false);
  const [summary, setSummary] = useState(EMPTY_SUMMARY);
  const [salesOverview, setSalesOverview] = useState(null);
  const [items, setItems] = useState([]);
  const [search, setSearch] = useState('');

  // Formulaire « Nouvel Enregistrement »
  const [newCat, setNewCat] = useState(null);
  const [newUnit, setNewUnit] = useState('Casier 12');
  const [newName, setNewName] = useState('');
  const [newPrice, setNewPrice] = useState('');
  // Article du catalogue choisi à l'ajout : { key, suggested } (prix proposé à l'écran).
  const [newCatalog, setNewCatalog] = useState(null);
  const setNewCatalogKey = useCallback(
    (key, suggested) => setNewCatalog(key ? { key, suggested: Number(suggested) || null } : null),
    []
  );
  // Prix par défaut du catalogue (fixés par le super admin) : { catalogKey: prix }.
  const [catalogPrices, setCatalogPrices] = useState({});
  const [newStock, setNewStock] = useState('0');
  const [newReorder, setNewReorder] = useState('5');
  const [savingNew, setSavingNew] = useState(false);

  // Modales
  const [editModalVisible, setEditModalVisible] = useState(false);
  const [editingItem, setEditingItem] = useState(null);
  const [quickStock, setQuickStock] = useState(null); // { item, operation }
  const [exportModalVisible, setExportModalVisible] = useState(false);
  const [invoicePreviewVisible, setInvoicePreviewVisible] = useState(false);
  const [previewInvoice, setPreviewInvoice] = useState(null);
  const [loadingInvoiceId, setLoadingInvoiceId] = useState(null);

  // Caisse
  const [clientName, setClientName] = useState('');
  const [clientPhone, setClientPhone] = useState('');
  const [discount, setDiscount] = useState('');
  const [notes, setNotes] = useState('');
  const [paymentMethod, setPaymentMethod] = useState('ESPECES');
  const [lastInvoice, setLastInvoice] = useState(null);
  const [submittingInvoice, setSubmittingInvoice] = useState(false);

  // Droits. Chaque compte (sauf le super admin) ne voit que son dépôt.
  const isSuper = user?.role === 'SUPER_ADMIN';
  const isAdmin = user?.role === 'ADMIN';
  const canEditProducts = isAdmin || user?.role === 'MAGASINIER';
  const canSell = isAdmin || user?.role === 'CAISSIER';
  const depotReady = Boolean(token && !isSuper && user?.locationID);
  const [locations, setLocations] = useState([]);

  const loadLocations = useCallback(async () => {
    if (!token) return;
    try {
      const data = await apiRequest('/api/locations', { token });
      setLocations(Array.isArray(data.locations) ? data.locations : []);
    } catch (err) {
      if (err.status !== 401) showNotice('Erreur', err.message);
    }
  }, [token]);

  const onCartLimit = useCallback((msg) => {
    triggerNotification('error');
    showNotice('Stock limité', msg);
  }, []);
  const { cart, cartTotal, addToCart, updateCartQty, clearCart } = useCart(items, onCartLimit);
  // Clé unique de l'encaissement en cours : un double envoi de la même vente n'est enregistré qu'une fois.
  // Elle change dès que la vente change (panier, client, remise).
  const saleKeyRef = useRef(null);
  useEffect(() => {
    saleKeyRef.current = null;
  }, [cart, clientName, clientPhone, discount, notes, paymentMethod]);

  // silent : actualisation automatique en arrière-plan (pas de squelette de chargement ni de message d'erreur).
  const loadDashboard = useCallback(async ({ silent = false } = {}) => {
    if (!depotReady) return;
    if (!silent) setLoading(true);
    try {
      const data = await apiRequest('/api/dashboard', { token });
      setSummary(data.summary || EMPTY_SUMMARY);
      setItems(Array.isArray(data.items) ? data.items : []);
      setSalesOverview(data.sales || null);
    } catch (err) {
      if (!silent && err.status !== 401) showNotice('Erreur', err.message);
    } finally {
      if (!silent) setLoading(false);
    }
  }, [token, depotReady]);

  const onHistoryError = useCallback((err) => showNotice('Erreur', err.message), []);
  const history = useSalesHistory(depotReady && canSell ? token : null, onHistoryError);
  const reloadHistory = history.reload;
  const resetHistory = history.reset;

  // Actualisation automatique entre appareils (stock, ventes du jour, historique).
  useLiveRefresh(
    async () => {
      await loadDashboard({ silent: true });
      if (canSell) await history.refreshSilently();
    },
    { enabled: Boolean(token && depotReady) }
  );

  const refreshDashboard = useCallback(async () => {
    setRefreshing(true);
    try {
      await Promise.all([loadDashboard(), loadLocations()]);
    } finally {
      setRefreshing(false);
    }
  }, [loadDashboard, loadLocations]);

  useEffect(() => {
    if (depotReady) loadDashboard();
  }, [depotReady, loadDashboard]);

  useEffect(() => {
    if (token) loadLocations();
  }, [token, loadLocations]);

  // Prix du catalogue : lus par tous (ajout de produit), modifiés par le super admin seulement.
  useEffect(() => {
    if (!token) {
      setCatalogPrices({});
      return;
    }
    apiRequest('/api/catalogue/prices', { token })
      .then((d) => setCatalogPrices(d?.prices || {}))
      .catch(() => {});
  }, [token]);

  // Chacun reste sur les écrans permis par son rôle.
  useEffect(() => {
    if (!user) return;
    if (isSuper) {
      if (!SUPER_TITLES[screen]) setScreen('locations');
    } else if (!allowedScreens(user.role).has(screen)) {
      setScreen('dashboard');
    }
  }, [user, isSuper, screen]);

  // Vider les données et revenir à l'accueil après une déconnexion.
  useEffect(() => {
    if (!token) {
      setItems([]);
      setLocations([]);
      resetHistory();
      setSummary(EMPTY_SUMMARY);
      setDiscount('');
      setNotes('');
      clearCart();
      setLastInvoice(null);
      setScreen('dashboard');
      setPassword('');
    }
  }, [token, clearCart, resetHistory]);

  async function handleAuth() {
    setAuthError('');
    setAuthLoading(true);
    try {
      await authenticate(authMode, { userID, name, email, password, serverUrl, setupCode });
    } catch (err) {
      setAuthError(err.message);
    } finally {
      setAuthLoading(false);
    }
  }

  function handleLogout() {
    logout();
  }

  function navigateTo(nextScreen, catKey) {
    if (catKey) setSelectedCategory(catKey);
    if (nextScreen === 'new') {
      setNewCat(null);
      setNewName('');
      setNewPrice('');
      setNewCatalogKey(null);
      setNewStock('0');
      setNewReorder('5');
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
    const price = parseAmount(newPrice);
    const initialStock = newStock.trim() ? parseAmount(newStock) : 0;
    const reorderLevel = newReorder.trim() ? parseAmount(newReorder) : 5;
    if (!trimmedName || !newPrice.trim()) {
      showNotice('Champs requis', 'Choisissez ou saisissez le nom de la boisson, puis son prix en FCFA.');
      return;
    }
    if (Number.isNaN(price) || price < 0) {
      showNotice('Prix invalide', 'Saisissez un prix en chiffres, par exemple 9 000.');
      return;
    }
    if (!Number.isInteger(initialStock) || initialStock < 0 || !Number.isInteger(reorderLevel) || reorderLevel < 0) {
      showNotice('Quantité invalide', 'La quantité initiale et le seuil d’alerte doivent être des nombres entiers.');
      return;
    }

    const isDuplicate = items.some(
      (it) =>
        (it.itemName || '').trim().toLowerCase() === trimmedName.toLowerCase() &&
        (it.unit || '').trim().toLowerCase() === trimmedUnit.toLowerCase()
    );
    if (isDuplicate) {
      triggerNotification('error');
      showNotice('Produit déjà existant', `${trimmedName} (${trimmedUnit}) existe déjà dans votre inventaire.`);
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
          unitPrice: price,
          unit: trimmedUnit,
          initialStock,
          reorderLevel,
          catalogKey: newCatalog?.key || undefined,
          suggestedPrice: newCatalog?.suggested || undefined,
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

  async function saveEditItem({ itemID, itemName, categoryName, unit, unitPrice, reorderLevel }) {
    if (!itemName || unitPrice == null) {
      showNotice('Nom et prix requis', 'Indiquez le nom et le prix du produit.');
      return;
    }
    try {
      await apiRequest(`/api/items/${itemID}`, {
        method: 'PUT',
        token,
        body: { itemName, categoryName, unitPrice, unit, reorderLevel: reorderLevel ?? editingItem?.reorderLevel ?? 5 },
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
      loadLocations();
      setEditingItem((prev) => (prev && prev.itemID === itemID ? { ...prev, currentStock: res.newStock } : prev));
      setEditModalVisible(false);
      return true;
    } catch (err) {
      triggerNotification('error');
      showNotice('Erreur', err.message);
      return false;
    }
  }

  function openQuickStock(item, operation) {
    setQuickStock({ item, operation });
  }

  async function submitQuickStock(payload) {
    const ok = await adjustStock(payload);
    if (ok) setQuickStock(null);
  }

  async function deleteItem(itemID) {
    const item = items.find((it) => it.itemID === itemID);
    const label = item ? `${item.itemName} (${item.unit})` : 'ce produit';
    const ok = await confirmAction(
      'Retirer le produit',
      `Voulez-vous vraiment retirer ${label} de l'inventaire ?`,
      'Retirer'
    );
    if (!ok) return;
    try {
      await apiRequest(`/api/items/${itemID}`, { method: 'DELETE', token });
      triggerNotification('success');
      loadDashboard();
    } catch (err) {
      triggerNotification('error');
      showNotice('Erreur', err.message);
    }
  }

  async function submitInvoice() {
    if (submittingInvoice) return;
    if (cart.length === 0) {
      showNotice('Panier vide', 'Ajoutez au moins une boisson.');
      return;
    }
    const discountAmount = discount.trim() ? parseAmount(discount) : 0;
    if (Number.isNaN(discountAmount) || discountAmount < 0 || discountAmount > cartTotal) {
      showNotice('Remise invalide', 'La remise doit être un montant entre 0 et le sous-total.');
      return;
    }
    setSubmittingInvoice(true);
    if (!saleKeyRef.current) {
      saleKeyRef.current = `${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 12)}`;
    }
    try {
      const data = await apiRequest('/api/sales', {
        method: 'POST',
        token,
        headers: { 'Idempotency-Key': saleKeyRef.current },
        body: {
          // Sans nom saisi : client de passage (une vente de plus en moins de clics).
          customerName: clientName.trim() || 'Client comptoir',
          paymentMethod,
          customerPhone: clientPhone.trim() || undefined,
          discountAmount: discountAmount || undefined,
          notes: notes.trim() || undefined,
          items: cart.map(({ itemID, quantity }) => ({ itemID, quantity })),
        },
      });

      let fullInvoice = {
        salesOrderID: data.salesOrderID,
        customerName: data.customerName,
        totalAmount: data.totalAmount,
        subtotal: cartTotal,
        discount: discountAmount,
        notes: notes.trim(),
        items: [...cart],
        date: new Date().toLocaleString('fr-FR'),
        paymentStatus: 'Paid',
      };

      try {
        const detail = await apiRequest(`/api/sales/${data.salesOrderID}`, { token });
        if (detail?.order) {
          fullInvoice = { ...detail.order, items: Array.isArray(detail.items) ? detail.items : [...cart] };
        }
      } catch {
        // Repli sur la copie locale si le détail ne se charge pas
      }

      setLastInvoice(fullInvoice);
      // justCreated : la facture s'ouvre en « Vente enregistrée », avec le bouton « Nouvelle vente ».
      setPreviewInvoice({ ...fullInvoice, phone: fullInvoice.phone || clientPhone.trim(), justCreated: true });
      setInvoicePreviewVisible(true);
      clearCart();
      setClientName('');
      setClientPhone('');
      setDiscount('');
      setNotes('');
      setPaymentMethod('ESPECES');
      triggerNotification('success');
      loadDashboard();
      loadLocations();
      reloadHistory();
    } catch (err) {
      triggerNotification('error');
      showNotice('Erreur', err.message);
      // Le stock a pu changer (autre caisse) : on rafraîchit.
      loadDashboard();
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
        setPreviewInvoice({ ...detail.order, items: Array.isArray(detail.items) ? detail.items : [] });
        setInvoicePreviewVisible(true);
      }
    } catch (err) {
      triggerNotification('error');
      showNotice('Erreur', err.message);
    } finally {
      setLoadingInvoiceId(null);
    }
  }

  const categoryStats = useMemo(
    () =>
      CATEGORIES.map((cat) => {
        const catItems = items.filter((it) => getCategoryMeta(it.categoryName).key === cat.key);
        const totalQty = catItems.reduce((s, it) => s + Number(it.currentStock || 0), 0);
        const totalVal = catItems.reduce((s, it) => s + Number(it.currentStock || 0) * Number(it.unitPrice || 0), 0);
        return { ...cat, items: catItems, totalQty, totalVal };
      }),
    [items]
  );

  if (restoring) {
    return (
      <View style={[styles.center, { backgroundColor: colors.bg }]}>
        <ActivityIndicator size="large" color={colors.primary} />
      </View>
    );
  }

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
        setupCode={setupCode}
        setSetupCode={setSetupCode}
        serverUrl={serverUrl}
        setServerUrl={setServerUrl}
        authLoading={authLoading}
        authError={authError || sessionMessage}
        setAuthError={setAuthError}
        onSubmit={handleAuth}
      />
    );
  }

  const safeEdges = isDesktop ? ['top', 'bottom', 'left', 'right'] : ['top', 'left', 'right'];

  // ===== Super admin : liste des dépôts et comptes administrateurs, sans stock ni ventes =====
  if (isSuper) {
    return (
      <SafeAreaView style={[styles.safe, { backgroundColor: colors.bg }]} edges={safeEdges}>
        <StatusBar style={isDark ? 'light' : 'dark'} />
        <View style={[styles.mainArea, { backgroundColor: colors.bg }]}>
          <ScreenHeader title={SUPER_TITLES[screen] || 'Dépôts'} subtitle="Super admin" />
          <View style={styles.contentWrap}>
            {screen === 'locations' && (
              <LocationsScreen token={token} locations={locations} onChanged={loadLocations} isSuper />
            )}
            {screen === 'accounts' && <AccountsScreen token={token} currentUser={user} />}
            {screen === 'catalogue' && (
              <CataloguePricesScreen token={token} prices={catalogPrices} onSaved={setCatalogPrices} />
            )}
            {screen === 'settings' && (
              <SettingsScreen
                user={user}
                onOpenAccounts={() => setScreen('accounts')}
                onOpenLocations={() => setScreen('locations')}
                onLogout={handleLogout}
              />
            )}
          </View>
          <BottomNav tabs={SUPER_TABS} activeScreen={screen} onNavigate={setScreen} />
        </View>
      </SafeAreaView>
    );
  }

  // ===== Administrateur qui n'a pas encore de dépôt : il le crée =====
  if (!user?.locationID) {
    return (
      <SafeAreaView style={[styles.safe, { backgroundColor: colors.bg }]} edges={safeEdges}>
        <StatusBar style={isDark ? 'light' : 'dark'} />
        {isAdmin ? (
          <CreateDepotScreen
            token={token}
            user={user}
            onCreated={async () => {
              await refreshUser();
              await loadLocations();
            }}
            onLogout={handleLogout}
          />
        ) : (
          <View style={styles.center}>
            <Text style={{ color: colors.textSecondary, marginBottom: spacing.md }}>
              Aucun dépôt n’est rattaché à votre compte.
            </Text>
            <Button title="Déconnexion" variant="ghost" onPress={handleLogout} />
          </View>
        )}
      </SafeAreaView>
    );
  }

  // ===== Équipe d'un dépôt =====
  const activeCatStats = categoryStats.find((c) => c.key === selectedCategory) || categoryStats[0];
  const stockScreenTitle = selectedCategory === 'all' ? 'Stock' : `Stock · ${activeCatStats.label}`;
  const normalizedSearch = search.trim().toLowerCase();
  const filteredItems = items.filter((it) =>
    `${it.itemName} ${it.categoryName || ''}`.toLowerCase().includes(normalizedSearch)
  );

  const screenTitle = screen === 'category' ? stockScreenTitle : SCREEN_TITLES[screen] || 'KECLA';
  const showBack = screen === 'accounts' || screen === 'locations';
  const hiddenTabs = [!canEditProducts && 'new', !canSell && 'pos', !canSell && 'history'].filter(Boolean);

  return (
    <SafeAreaView style={[styles.safe, { backgroundColor: colors.bg }]} edges={safeEdges}>
      <StatusBar style={isDark ? 'light' : 'dark'} />
      <View style={styles.shell}>
        {isDesktop && (
          <Sidebar
            screen={screen}
            selectedCategory={selectedCategory}
            categoryStats={categoryStats}
            user={user}
            onNavigate={navigateTo}
            onExport={isAdmin ? () => setExportModalVisible(true) : undefined}
            onOpenAccounts={isAdmin ? () => setScreen('accounts') : undefined}
            onOpenLocations={isAdmin ? () => setScreen('locations') : undefined}
            onLogout={handleLogout}
          />
        )}

        <KeyboardAvoidingView
          style={[styles.mainArea, { backgroundColor: colors.bg }]}
          behavior={Platform.OS === 'ios' ? 'padding' : undefined}
        >
          <ScreenHeader
            title={screenTitle}
            subtitle={user?.locationName || undefined}
            leftAction={
              showBack ? (
                <Pressable
                  onPress={() => setScreen(isDesktop ? 'dashboard' : 'settings')}
                  accessibilityRole="button"
                  accessibilityLabel="Retour"
                  style={({ pressed }) => [styles.iconBtn, { backgroundColor: colors.surfaceMuted }, pressed && { opacity: 0.75 }]}
                >
                  <Icon name="chevron-back" size={20} color={colors.text} />
                </Pressable>
              ) : null
            }
            rightAction={
              isDesktop ? (
                <View style={styles.headerActions}>
                  {isAdmin ? (
                    <Button
                      title="Excel"
                      onPress={() => setExportModalVisible(true)}
                      variant="secondary"
                      leftIcon={<Icon name="download-outline" size={16} color={colors.primary} />}
                      style={styles.headerCta}
                    />
                  ) : null}
                  {canEditProducts ? (
                    <Button title="Nouveau produit" onPress={() => navigateTo('new')} style={styles.headerCta} />
                  ) : null}
                </View>
              ) : screen !== 'settings' && !showBack ? (
                <Pressable
                  onPress={() => setScreen('settings')}
                  accessibilityRole="button"
                  accessibilityLabel="Réglages et compte"
                  style={({ pressed }) => [styles.avatarBtn, { backgroundColor: colors.primaryAction }, pressed && { opacity: 0.8 }]}
                >
                  <Text style={[styles.avatarText, { color: colors.onPrimary }]}>
                    {(user?.name || '?').trim().charAt(0).toUpperCase()}
                  </Text>
                </Pressable>
              ) : null
            }
          />

          <View style={styles.contentWrap}>
            {screen === 'dashboard' && (
              <DashboardScreen
                summary={summary}
                sales={salesOverview}
                onOpenSale={canSell ? openHistoricalInvoice : undefined}
                categoryStats={categoryStats}
                filteredItems={filteredItems}
                allItems={items}
                search={search}
                setSearch={setSearch}
                loading={loading}
                refreshing={refreshing}
                onRefresh={refreshDashboard}
                userName={user?.name}
                canManage={canEditProducts}
                onNavigate={navigateTo}
                onEditItem={canEditProducts ? openEditItem : undefined}
                onDeleteItem={isAdmin ? deleteItem : undefined}
                onQuickStock={canEditProducts ? openQuickStock : undefined}
              />
            )}

            {screen === 'category' && (
              <CategoryScreen
                categoryStats={categoryStats}
                selectedCategory={selectedCategory}
                onSelectCategory={(catKey) => setSelectedCategory(catKey)}
                items={items}
                loading={loading}
                onAddProduct={
                  canEditProducts
                    ? (cat) => {
                        navigateTo('new');
                        if (cat) selectNewCategory(cat);
                      }
                    : undefined
                }
                onEditItem={canEditProducts ? openEditItem : undefined}
                onDeleteItem={isAdmin ? deleteItem : undefined}
                onQuickStock={canEditProducts ? openQuickStock : undefined}
                refreshing={refreshing}
                onRefresh={refreshDashboard}
              />
            )}

            {screen === 'new' && canEditProducts && (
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
                newReorder={newReorder}
                setNewReorder={setNewReorder}
                savingNew={savingNew}
                onSave={saveNewProduct}
                catalogPrices={catalogPrices}
                setNewCatalogKey={setNewCatalogKey}
              />
            )}

            {screen === 'pos' && canSell && (
              <PosScreen
                clientName={clientName}
                setClientName={setClientName}
                clientPhone={clientPhone}
                setClientPhone={setClientPhone}
                discount={discount}
                setDiscount={setDiscount}
                notes={notes}
                setNotes={setNotes}
                paymentMethod={paymentMethod}
                setPaymentMethod={setPaymentMethod}
                items={items}
                cart={cart}
                cartTotal={cartTotal}
                lastInvoice={lastInvoice}
                submittingInvoice={submittingInvoice}
                onAddToCart={addToCart}
                onUpdateCartQty={updateCartQty}
                onClearCart={clearCart}
                onSubmitInvoice={submitInvoice}
                onOpenInvoice={(inv) => {
                  setPreviewInvoice(inv);
                  setInvoicePreviewVisible(true);
                }}
              />
            )}

            {screen === 'history' && canSell && (
              <HistoryScreen
                orders={history.orders}
                query={history.query}
                onChangeQuery={history.setQuery}
                period={history.period}
                onChangePeriod={history.setPeriod}
                summary={history.summary}
                hasMore={history.hasMore}
                loading={history.loading}
                loadingMore={history.loadingMore}
                onRefresh={() => history.reload()}
                onLoadMore={history.loadMore}
                onOpenInvoice={openHistoricalInvoice}
                loadingInvoiceId={loadingInvoiceId}
              />
            )}

            {screen === 'settings' && (
              <SettingsScreen
                user={user}
                onExport={() => setExportModalVisible(true)}
                onOpenAccounts={() => setScreen('accounts')}
                onOpenLocations={() => setScreen('locations')}
                onLogout={handleLogout}
              />
            )}

            {screen === 'accounts' && isAdmin && <AccountsScreen token={token} currentUser={user} />}

            {screen === 'locations' && isAdmin && (
              <LocationsScreen
                token={token}
                locations={locations}
                onChanged={async () => {
                  await loadLocations();
                  await refreshUser();
                }}
              />
            )}
          </View>

          {!isDesktop && <BottomNav activeScreen={screen} onNavigate={navigateTo} hiddenTabs={hiddenTabs} />}
        </KeyboardAvoidingView>
      </View>

      <QuickStockModal
        visible={Boolean(quickStock)}
        item={quickStock?.item}
        initialOperation={quickStock?.operation || 'entry'}
        onClose={() => setQuickStock(null)}
        onSubmit={submitQuickStock}
      />

      <EditProductModal
        visible={editModalVisible}
        item={editingItem}
        isDesktop={isDesktop}
        onClose={() => setEditModalVisible(false)}
        onSaveInfo={canEditProducts ? saveEditItem : undefined}
        onAdjustStock={adjustStock}
        lockSource
      />

      <ExportModal
        visible={exportModalVisible}
        token={token}
        locationID={null}
        locationName={user?.locationName || ''}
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
  center: { flex: 1, alignItems: 'center', justifyContent: 'center' },
  shell: { flex: 1, flexDirection: 'row' },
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
  iconBtn: {
    width: 36,
    height: 36,
    borderRadius: radius.md,
    alignItems: 'center',
    justifyContent: 'center',
  },
  avatarBtn: {
    width: 36,
    height: 36,
    borderRadius: 18,
    alignItems: 'center',
    justifyContent: 'center',
  },
  avatarText: {
    fontSize: 15,
    ...font('700'),
  },
  contentWrap: { flex: 1 },
});
