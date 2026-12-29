import React, { useState, useEffect, useCallback, useMemo } from 'react';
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
import { Ionicons } from '@expo/vector-icons';
import { StatusBar } from 'expo-status-bar';
import { apiRequest, getApiUrl } from './src/api';
import { CATEGORIES, getCategoryMeta } from './src/constants';
import {
  BottomNav,
  Button,
  EditProductModal,
  ExportModal,
  InvoicePreviewModal,
  LocationSwitcher,
  ScreenHeader,
  Sidebar,
} from './src/components';
import {
  AccountsScreen,
  AuthScreen,
  CategoryScreen,
  DashboardScreen,
  HistoryScreen,
  LocationsScreen,
  NewItemScreen,
  PosScreen,
  SettingsScreen,
} from './src/screens';
import { ThemeProvider, radius, spacing, useTheme } from './src/theme';
import { useSession } from './src/hooks/useSession';
import { useCart } from './src/hooks/useCart';
import { useSalesHistory } from './src/hooks/useSalesHistory';
import { parseAmount } from './src/utils/number';
import { confirmAction, showNotice } from './src/utils/confirm';
import { triggerNotification } from './src/utils/feedback';

const EMPTY_SUMMARY = { totalItems: 0, totalUnits: 0, totalValue: 0, lowStockItems: 0 };

// Titres courts : ils doivent tenir sur un écran de téléphone.
const SCREEN_TITLES = {
  dashboard: 'Accueil',
  new: 'Nouveau produit',
  pos: 'Caisse',
  history: 'Historique',
  settings: 'Réglages',
  accounts: 'Comptes',
  locations: 'Dépôts',
};

// Écrans réservés au gérant.
const SUPER_SCREENS = new Set(['new', 'locations']);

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

  const { token, user, restoring, sessionMessage, authenticate, logout } = useSession();

  // Formulaire de connexion
  const [authMode, setAuthMode] = useState('login');
  const [serverUrl, setServerUrl] = useState(getApiUrl());
  const [userID, setUserID] = useState('');
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [authLoading, setAuthLoading] = useState(false);
  const [authError, setAuthError] = useState('');

  // Navigation : 'dashboard' | 'category' | 'new' | 'pos' | 'history' | 'settings' | 'accounts'
  const [screen, setScreen] = useState('dashboard');
  const [selectedCategory, setSelectedCategory] = useState(CATEGORIES[0].key);

  // Données
  const [loading, setLoading] = useState(false);
  const [refreshing, setRefreshing] = useState(false);
  const [summary, setSummary] = useState(EMPTY_SUMMARY);
  const [items, setItems] = useState([]);
  const [search, setSearch] = useState('');

  // Formulaire « Nouvel Enregistrement »
  const [newCat, setNewCat] = useState(null);
  const [newUnit, setNewUnit] = useState('Casier 12');
  const [newName, setNewName] = useState('');
  const [newPrice, setNewPrice] = useState('');
  const [newStock, setNewStock] = useState('0');
  const [newReorder, setNewReorder] = useState('5');
  const [newLocationID, setNewLocationID] = useState(null);
  const [savingNew, setSavingNew] = useState(false);

  // Modales
  const [editModalVisible, setEditModalVisible] = useState(false);
  const [editingItem, setEditingItem] = useState(null);
  const [exportModalVisible, setExportModalVisible] = useState(false);
  const [invoicePreviewVisible, setInvoicePreviewVisible] = useState(false);
  const [previewInvoice, setPreviewInvoice] = useState(null);
  const [loadingInvoiceId, setLoadingInvoiceId] = useState(null);

  // Caisse
  const [clientName, setClientName] = useState('');
  const [clientPhone, setClientPhone] = useState('');
  const [discount, setDiscount] = useState('');
  const [notes, setNotes] = useState('');
  const [lastInvoice, setLastInvoice] = useState(null);
  const [submittingInvoice, setSubmittingInvoice] = useState(false);

  // Dépôts et droits
  // isSuper : tous les dépôts, produits et prix. canManage : super admin ou chef de dépôt.
  const isSuper = user?.role === 'SUPER_ADMIN';
  const canManage = isSuper || user?.role === 'ADMIN';
  const [locations, setLocations] = useState([]);
  const openLocations = useMemo(() => locations.filter((l) => l.isActive), [locations]);
  const multiLocation = openLocations.length > 1;
  // Dépôt affiché : null = tous (gérant). Un caissier voit toujours le sien.
  const [viewLocationID, setViewLocationID] = useState(null);
  const effectiveView = isSuper ? viewLocationID : user?.locationID ?? null;
  const viewLocationName = locations.find((l) => l.locationID === effectiveView)?.locationName || '';
  // Dépôt de la caisse : celui affiché, sinon le premier dépôt ouvert.
  const [saleLocationID, setSaleLocationID] = useState(null);
  const effectiveSaleLocation = isSuper
    ? saleLocationID ?? viewLocationID ?? openLocations[0]?.locationID ?? null
    : user?.locationID ?? null;

  const loadLocations = useCallback(async () => {
    if (!token) return;
    try {
      const data = await apiRequest('/api/locations', { token });
      setLocations(Array.isArray(data.locations) ? data.locations : []);
    } catch (err) {
      if (err.status !== 401) showNotice('Erreur', err.message);
    }
  }, [token]);

  // À la caisse, chaque produit montre le stock du dépôt de vente.
  const posItems = useMemo(() => {
    if (!multiLocation || !effectiveSaleLocation || effectiveView) return items;
    return items.map((it) => ({
      ...it,
      currentStock: Number(it.stockByLocation?.[effectiveSaleLocation] || 0),
    }));
  }, [items, multiLocation, effectiveSaleLocation, effectiveView]);

  const onCartLimit = useCallback((msg) => {
    triggerNotification('error');
    showNotice('Stock limité', msg);
  }, []);
  const { cart, cartTotal, addToCart, updateCartQty, clearCart } = useCart(posItems, onCartLimit);

  const loadDashboard = useCallback(async () => {
    if (!token) return;
    setLoading(true);
    try {
      const qs = isSuper && viewLocationID ? `?locationID=${viewLocationID}` : '';
      const data = await apiRequest(`/api/dashboard${qs}`, { token });
      setSummary(data.summary || EMPTY_SUMMARY);
      setItems(Array.isArray(data.items) ? data.items : []);
    } catch (err) {
      if (err.status !== 401) showNotice('Erreur', err.message);
    } finally {
      setLoading(false);
    }
  }, [token, isSuper, viewLocationID]);

  const onHistoryError = useCallback((err) => showNotice('Erreur', err.message), []);
  const history = useSalesHistory(token, onHistoryError, isSuper ? viewLocationID : null);
  const reloadHistory = history.reload;
  const resetHistory = history.reset;

  const refreshDashboard = useCallback(async () => {
    setRefreshing(true);
    try {
      await Promise.all([loadDashboard(), loadLocations()]);
    } finally {
      setRefreshing(false);
    }
  }, [loadDashboard, loadLocations]);

  useEffect(() => {
    if (token) loadDashboard();
  }, [token, loadDashboard]);

  useEffect(() => {
    if (token) loadLocations();
  }, [token, loadLocations]);

  // Changer de dépôt de vente vide le panier (le stock n'est pas le même).
  function changeSaleLocation(id) {
    if (id === effectiveSaleLocation) return;
    clearCart();
    setSaleLocationID(id);
  }

  function changeViewLocation(id) {
    setViewLocationID(id);
    setSaleLocationID(null);
    clearCart();
  }

  // Un caissier n'a pas accès aux écrans du gérant.
  useEffect(() => {
    if (!user) return;
    if ((!isSuper && SUPER_SCREENS.has(screen)) || (!canManage && screen === 'accounts')) setScreen('dashboard');
  }, [user, isSuper, canManage, screen]);

  // Vider les données et revenir à l'accueil après une déconnexion.
  useEffect(() => {
    if (!token) {
      setItems([]);
      setLocations([]);
      setViewLocationID(null);
      setSaleLocationID(null);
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
      await authenticate(authMode, { userID, name, email, password, serverUrl });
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
      setNewStock('0');
      setNewReorder('5');
      setNewLocationID(viewLocationID ?? openLocations[0]?.locationID ?? null);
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
          locationID: multiLocation ? newLocationID ?? openLocations[0]?.locationID : undefined,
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

  async function transferStock(body) {
    try {
      await apiRequest('/api/stock/transfer', { method: 'POST', token, body });
      triggerNotification('success');
      await Promise.all([loadDashboard(), loadLocations()]);
      setEditModalVisible(false);
    } catch (err) {
      triggerNotification('error');
      showNotice('Transfert impossible', err.message);
    }
  }

  async function adjustStock({ itemID, operationType, quantity, reason, locationID }) {
    try {
      const res = await apiRequest('/api/stock/adjust', {
        method: 'POST',
        token,
        body: { itemID, operationType, quantity, reason, locationID },
      });
      triggerNotification('success');
      await loadDashboard();
      loadLocations();
      setEditingItem((prev) => (prev && prev.itemID === itemID ? { ...prev, currentStock: res.newStock } : prev));
      setEditModalVisible(false);
    } catch (err) {
      triggerNotification('error');
      showNotice('Erreur', err.message);
    }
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
    if (!clientName.trim()) {
      showNotice('Client requis', 'Saisissez le nom du client.');
      return;
    }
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
    try {
      const data = await apiRequest('/api/sales', {
        method: 'POST',
        token,
        body: {
          customerName: clientName.trim(),
          customerPhone: clientPhone.trim() || undefined,
          discountAmount: discountAmount || undefined,
          notes: notes.trim() || undefined,
          locationID: effectiveSaleLocation || undefined,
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
      setPreviewInvoice(fullInvoice);
      setInvoicePreviewVisible(true);
      clearCart();
      setClientName('');
      setClientPhone('');
      setDiscount('');
      setNotes('');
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
        serverUrl={serverUrl}
        setServerUrl={setServerUrl}
        authLoading={authLoading}
        authError={authError || sessionMessage}
        setAuthError={setAuthError}
        onSubmit={handleAuth}
      />
    );
  }

  const activeCatStats = categoryStats.find((c) => c.key === selectedCategory) || categoryStats[0];
  const normalizedSearch = search.trim().toLowerCase();
  const filteredItems = items.filter((it) =>
    `${it.itemName} ${it.categoryName || ''}`.toLowerCase().includes(normalizedSearch)
  );

  const screenTitle = screen === 'category' ? activeCatStats.label : SCREEN_TITLES[screen] || 'KECLA SARL';
  const showBack = screen === 'accounts' || screen === 'locations';
  const showSwitcher = isSuper && multiLocation;

  return (
    <SafeAreaView
      style={[styles.safe, { backgroundColor: colors.bg }]}
      edges={isDesktop ? ['top', 'bottom', 'left', 'right'] : ['top', 'left', 'right']}
    >
      <StatusBar style={isDark ? 'light' : 'dark'} />
      <View style={styles.shell}>
        {isDesktop && (
          <Sidebar
            screen={screen}
            selectedCategory={selectedCategory}
            categoryStats={categoryStats}
            user={user}
            onNavigate={navigateTo}
            onExport={() => setExportModalVisible(true)}
            onOpenAccounts={canManage ? () => setScreen('accounts') : undefined}
            onOpenLocations={isSuper ? () => setScreen('locations') : undefined}
            onLogout={handleLogout}
          />
        )}

        <KeyboardAvoidingView
          style={[styles.mainArea, { backgroundColor: colors.bg }]}
          behavior={Platform.OS === 'ios' ? 'padding' : undefined}
        >
          <ScreenHeader
            title={screenTitle}
            subtitle={
              !isSuper && user?.locationName
                ? user.locationName
                : isDesktop
                ? 'KECLA SARL • Yaoundé, Jouvence'
                : undefined
            }
            leftAction={
              showBack ? (
                <Pressable
                  onPress={() => setScreen(isDesktop ? 'dashboard' : 'settings')}
                  accessibilityRole="button"
                  accessibilityLabel="Retour"
                  style={({ pressed }) => [styles.iconBtn, { backgroundColor: colors.surfaceMuted }, pressed && { opacity: 0.75 }]}
                >
                  <Ionicons name="chevron-back" size={20} color={colors.text} />
                </Pressable>
              ) : null
            }
            rightAction={
              isDesktop ? (
                <View style={styles.headerActions}>
                  {showSwitcher ? (
                    <LocationSwitcher locations={openLocations} value={viewLocationID} onChange={changeViewLocation} />
                  ) : null}
                  {canManage ? (
                  <Button
                    title="Excel"
                    onPress={() => setExportModalVisible(true)}
                    variant="secondary"
                    leftIcon={<Ionicons name="download-outline" size={16} color={colors.primary} />}
                    style={styles.headerCta}
                  />
                  ) : null}
                  {isSuper ? (
                  <Button title="Nouveau produit" onPress={() => navigateTo('new')} style={styles.headerCta} />
                  ) : null}
                </View>
              ) : screen !== 'settings' && !showBack ? (
                <View style={styles.headerActions}>
                {showSwitcher ? (
                  <LocationSwitcher compact locations={openLocations} value={viewLocationID} onChange={changeViewLocation} />
                ) : null}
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
                </View>
              ) : null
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
                refreshing={refreshing}
                onRefresh={refreshDashboard}
                userName={user?.name}
                canManage={isSuper}
                onNavigate={navigateTo}
                onEditItem={canManage ? openEditItem : undefined}
                onDeleteItem={isSuper ? deleteItem : undefined}
              />
            )}

            {screen === 'category' && (
              <CategoryScreen
                categoryStats={categoryStats}
                activeCatStats={activeCatStats}
                onSelectCategory={(catKey) => setSelectedCategory(catKey)}
                onAddInCategory={
                  isSuper
                    ? (cat) => {
                        navigateTo('new');
                        selectNewCategory(cat);
                      }
                    : undefined
                }
                onEditItem={canManage ? openEditItem : undefined}
                onDeleteItem={isSuper ? deleteItem : undefined}
                refreshing={refreshing}
                onRefresh={refreshDashboard}
              />
            )}

            {screen === 'new' && isSuper && (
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
                locations={openLocations}
                newLocationID={newLocationID}
                setNewLocationID={setNewLocationID}
                savingNew={savingNew}
                onSave={saveNewProduct}
              />
            )}

            {screen === 'pos' && (
              <PosScreen
                clientName={clientName}
                setClientName={setClientName}
                clientPhone={clientPhone}
                setClientPhone={setClientPhone}
                discount={discount}
                setDiscount={setDiscount}
                notes={notes}
                setNotes={setNotes}
                saleLocations={isSuper && !effectiveView ? openLocations : []}
                saleLocationID={effectiveSaleLocation}
                onChangeSaleLocation={changeSaleLocation}
                items={posItems}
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
                orders={history.orders}
                query={history.query}
                onChangeQuery={history.setQuery}
                hasMore={history.hasMore}
                loading={history.loading}
                loadingMore={history.loadingMore}
                onRefresh={() => history.reload()}
                onLoadMore={history.loadMore}
                onOpenInvoice={openHistoricalInvoice}
                loadingInvoiceId={loadingInvoiceId}
                showLocation={isSuper && multiLocation && !viewLocationID}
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

            {screen === 'accounts' && canManage && (
              <AccountsScreen token={token} currentUser={user} locations={locations} />
            )}

            {screen === 'locations' && isSuper && (
              <LocationsScreen token={token} locations={locations} onChanged={loadLocations} />
            )}
          </View>

          {!isDesktop && (
            <BottomNav activeScreen={screen} onNavigate={navigateTo} hiddenTabs={isSuper ? [] : ['new']} />
          )}
        </KeyboardAvoidingView>
      </View>

      <EditProductModal
        visible={editModalVisible}
        item={editingItem}
        isDesktop={isDesktop}
        onClose={() => setEditModalVisible(false)}
        onSaveInfo={isSuper ? saveEditItem : undefined}
        onAdjustStock={adjustStock}
        onTransfer={transferStock}
        locations={openLocations}
        defaultLocationID={isSuper ? viewLocationID : user?.locationID ?? null}
        lockSource={!isSuper}
      />

      <ExportModal
        visible={exportModalVisible}
        token={token}
        locationID={isSuper ? viewLocationID : null}
        locationName={viewLocationName}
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
    fontWeight: '700',
  },
  contentWrap: { flex: 1 },
});
