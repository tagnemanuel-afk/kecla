import React, { useEffect, useMemo, useRef, useState } from 'react';
import {
  Modal,
  Platform,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  useWindowDimensions,
  View,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Icon } from '../components/Icon';
import { CATEGORIES, fmtFCFA, getCategoryMeta } from '../constants';
import { Badge, Button, Input } from '../components';
import { font, radius, shadows, spacing, typography, useTheme } from '../theme';
import { triggerSelection } from '../utils/feedback';
import { keepDigits, parseAmount } from '../utils/number';

export const PAYMENT_METHODS = [
  { key: 'ESPECES', label: 'Espèces', icon: 'cash-outline' },
  { key: 'ORANGE_MONEY', label: 'Orange Money', icon: 'phone-portrait-outline' },
  { key: 'MTN_MOMO', label: 'MTN MoMo', icon: 'phone-portrait-outline' },
];

/** Largeur (fenêtre entière) à partir de laquelle produits et panier sont côte à côte. */
const TWO_COLUMNS_MIN = 1100;

/**
 * Caisse : choisir des boissons, ajuster le panier, encaisser.
 * Ordinateur : produits à gauche, panier toujours visible à droite.
 * Téléphone : grille de produits et barre « panier » en bas, qui ouvre le panier complet.
 */
export function PosScreen({
  clientName,
  setClientName,
  clientPhone = '',
  setClientPhone,
  discount = '',
  setDiscount,
  notes = '',
  setNotes,
  paymentMethod = 'ESPECES',
  setPaymentMethod,
  items,
  cart,
  cartTotal,
  lastInvoice,
  submittingInvoice = false,
  onAddToCart,
  onUpdateCartQty,
  onClearCart,
  onSubmitInvoice,
  onOpenInvoice,
}) {
  const { colors } = useTheme();
  const { width } = useWindowDimensions();
  const twoColumns = width >= TWO_COLUMNS_MIN;
  const [search, setSearch] = useState('');
  const [category, setCategory] = useState('all');
  const [cartOpen, setCartOpen] = useState(false);
  const [gridWidth, setGridWidth] = useState(0);

  // Catégories réellement présentes dans le dépôt, dans l'ordre habituel.
  const categories = useMemo(() => {
    const present = new Set(items.map((it) => getCategoryMeta(it.categoryName).key));
    return CATEGORIES.filter((c) => present.has(c.key));
  }, [items]);

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    return items.filter((it) => {
      if (category !== 'all' && getCategoryMeta(it.categoryName).key !== category) return false;
      if (!q) return true;
      return `${it.itemName} ${it.unit || ''} ${it.categoryName || ''}`.toLowerCase().includes(q);
    });
  }, [items, search, category]);

  const qtyInCart = useMemo(() => new Map(cart.map((c) => [c.itemID, c.quantity])), [cart]);
  const articleCount = cart.reduce((s, c) => s + c.quantity, 0);

  const discountValue = discount.trim() ? parseAmount(discount) : 0;
  const discountInvalid = Number.isNaN(discountValue) || discountValue < 0 || discountValue > cartTotal;
  const totalToPay = Math.max(0, cartTotal - (discountInvalid ? 0 : discountValue));
  const canSubmit = cart.length > 0 && !(discountInvalid && discount.trim());

  // Le panier (téléphone) se referme quand la vente est passée ou le panier vidé.
  useEffect(() => {
    if (cartOpen && cart.length === 0 && !submittingInvoice) setCartOpen(false);
  }, [cartOpen, cart.length, submittingInvoice]);

  const add = (it) => {
    triggerSelection();
    onAddToCart(it);
  };

  // Entrée dans la recherche : ajoute la première boisson trouvée (caisse au clavier).
  const addFirstResult = () => {
    const first = filtered.find((it) => Number(it.currentStock || 0) > 0);
    if (first) {
      add(first);
      setSearch('');
    }
  };

  const columns = Math.max(2, Math.min(5, Math.floor((gridWidth || 360) / 190)));

  const productPanel = (
    <>
      <Input
        placeholder="Chercher une boisson"
        value={search}
        onChangeText={setSearch}
        leftIcon="search-outline"
        returnKeyType="done"
        onSubmitEditing={addFirstResult}
        autoFocus={twoColumns && Platform.OS === 'web'}
        accessibilityLabel="Chercher une boisson"
        containerStyle={styles.searchField}
      />

      {categories.length > 1 ? (
        <ScrollView
          horizontal
          showsHorizontalScrollIndicator={false}
          contentContainerStyle={styles.chipsRow}
          style={styles.chipsScroll}
        >
          {[{ key: 'all', label: 'Toutes' }, ...categories].map((c) => {
            const active = category === c.key;
            return (
              <Pressable
                key={c.key}
                onPress={() => setCategory(c.key)}
                accessibilityRole="button"
                accessibilityState={{ selected: active }}
                style={({ pressed }) => [
                  styles.chip,
                  {
                    backgroundColor: active ? colors.text : colors.surface,
                    borderColor: active ? colors.text : colors.border,
                  },
                  pressed && { opacity: 0.8 },
                ]}
              >
                <Text style={[styles.chipText, { color: active ? colors.bg : colors.textSecondary }]}>{c.label}</Text>
              </Pressable>
            );
          })}
        </ScrollView>
      ) : null}

      {!twoColumns && cart.length === 0 && items.length > 0 ? (
        <View style={styles.hint}>
          <StepNumber n={1} />
          <Text style={[styles.hintText, { color: colors.textSecondary }]}>
            Touchez les boissons vendues pour commencer la facture.
          </Text>
        </View>
      ) : null}

      {filtered.length === 0 ? (
        <View style={[styles.emptyBox, { borderColor: colors.border }]}>
          <Icon name="search-outline" size={20} color={colors.textMuted} />
          <Text style={[styles.emptyText, { color: colors.textMuted }]}>
            {items.length === 0 ? 'Aucun produit dans ce dépôt pour le moment.' : 'Aucune boisson ne correspond.'}
          </Text>
        </View>
      ) : (
        <View style={styles.grid} onLayout={(e) => setGridWidth(e.nativeEvent.layout.width)}>
          {filtered.map((it) => (
            <ProductTile
              key={it.itemID}
              item={it}
              inCart={qtyInCart.get(it.itemID) || 0}
              width={`${100 / columns}%`}
              onPress={() => add(it)}
            />
          ))}
        </View>
      )}
    </>
  );

  const footer = (
    <CartFooter
      {...{
        cart,
        cartTotal,
        discountValue,
        discountInvalid,
        totalToPay,
        canSubmit,
        submittingInvoice,
        onSubmitInvoice,
        paymentMethod,
        setPaymentMethod,
      }}
    />
  );

  const cartPanel = (
    <CartPanel
      {...{
        cart,
        cartTotal,
        articleCount,
        clientName,
        setClientName,
        clientPhone,
        setClientPhone,
        discount,
        setDiscount,
        notes,
        setNotes,
        paymentMethod,
        setPaymentMethod,
        discountValue,
        discountInvalid,
        totalToPay,
        canSubmit,
        submittingInvoice,
        onUpdateCartQty,
        onClearCart,
        onSubmitInvoice,
        lastInvoice,
        onOpenInvoice,
      }}
    />
  );

  if (twoColumns) {
    return (
      <View style={styles.twoCol}>
        <ScrollView
          style={styles.productsCol}
          contentContainerStyle={styles.productsContent}
          keyboardShouldPersistTaps="handled"
        >
          {productPanel}
        </ScrollView>
        <View style={[styles.cartCol, { backgroundColor: colors.surface, borderLeftColor: colors.border }]}>
          <ScrollView contentContainerStyle={styles.cartColContent} keyboardShouldPersistTaps="handled">
            {cartPanel}
          </ScrollView>
          {footer}
        </View>
      </View>
    );
  }

  return (
    <View style={styles.flex1}>
      <ScrollView
        contentContainerStyle={[styles.productsContent, cart.length > 0 && styles.productsContentWithBar]}
        keyboardShouldPersistTaps="handled"
        showsVerticalScrollIndicator={false}
      >
        {productPanel}
        {cart.length === 0 && lastInvoice ? (
          <LastSale invoice={lastInvoice} onOpenInvoice={onOpenInvoice} />
        ) : null}
      </ScrollView>

      {cart.length > 0 ? (
        <View style={[styles.bar, shadows.lg, { backgroundColor: colors.surface, borderColor: colors.border }]}>
          <View style={styles.flex1}>
            <Text style={[styles.barCount, { color: colors.textMuted }]}>
              Facture · {articleCount} {articleCount > 1 ? 'articles' : 'article'}
            </Text>
            <Text style={[styles.barTotal, { color: colors.text }]} numberOfLines={1}>
              {fmtFCFA(totalToPay)}
            </Text>
          </View>
          <Button
            title="Facturer"
            onPress={() => setCartOpen(true)}
            leftIcon={<Icon name="receipt-outline" size={18} color={colors.onPrimary} />}
          />
        </View>
      ) : null}

      <Modal
        visible={cartOpen}
        animationType="slide"
        presentationStyle="pageSheet"
        onRequestClose={() => setCartOpen(false)}
      >
        <SafeAreaView style={[styles.flex1, { backgroundColor: colors.surface }]} edges={['top', 'bottom']}>
          <View style={[styles.sheetHeader, { borderBottomColor: colors.border }]}>
            <Text style={[styles.sheetTitle, { color: colors.text }]}>Nouvelle facture</Text>
            <Pressable
              onPress={() => setCartOpen(false)}
              accessibilityRole="button"
              accessibilityLabel="Revenir aux boissons"
              style={({ pressed }) => [styles.iconBtn, { backgroundColor: colors.surfaceMuted }, pressed && { opacity: 0.7 }]}
            >
              <Icon name="close" size={20} color={colors.text} />
            </Pressable>
          </View>
          <ScrollView contentContainerStyle={styles.sheetContent} keyboardShouldPersistTaps="handled">
            {React.cloneElement(cartPanel, { inSheet: true })}
          </ScrollView>
          {footer}
        </SafeAreaView>
      </Modal>
    </View>
  );
}

/** Tuile d'une boisson : un appui l'ajoute au panier. */
function ProductTile({ item, inCart, width, onPress }) {
  const { colors } = useTheme();
  const stock = Number(item.currentStock || 0);
  const out = stock <= 0;
  const low = !out && stock <= Number(item.reorderLevel || 0);
  const remaining = stock - inCart;

  return (
    <View style={[styles.tileWrap, { width }]}>
      <Pressable
        onPress={onPress}
        disabled={out}
        accessibilityRole="button"
        accessibilityState={{ disabled: out }}
        accessibilityLabel={`Ajouter ${item.itemName}, ${item.unit}, ${fmtFCFA(item.unitPrice)}${inCart ? `, ${inCart} dans le panier` : ''}`}
        style={({ pressed, hovered }) => [
          styles.tile,
          {
            backgroundColor: colors.surface,
            borderColor: inCart ? colors.primary : colors.border,
          },
          inCart ? { borderWidth: 1.5 } : null,
          hovered && !out && { borderColor: colors.primary },
          pressed && !out && { transform: [{ scale: 0.98 }], opacity: 0.9 },
          out && { opacity: 0.5 },
        ]}
      >
        <View style={styles.tileTop}>
          <Text style={[styles.tileName, styles.flex1, { color: colors.text }]} numberOfLines={2}>
            {item.itemName}
          </Text>
          {inCart ? (
            <View style={[styles.inCart, { backgroundColor: colors.primaryAction }]}>
              <Text style={[styles.inCartText, { color: colors.onPrimary }]}>×{inCart}</Text>
            </View>
          ) : null}
        </View>
        <Text style={[styles.tileUnit, { color: colors.textMuted }]} numberOfLines={1}>
          {item.unit}
        </Text>
        <View style={styles.tileBottom}>
          <Text style={[styles.tilePrice, { color: colors.text }]} numberOfLines={1}>
            {fmtFCFA(item.unitPrice)}
          </Text>
          <Badge
            dot
            label={out ? 'Rupture' : String(remaining)}
            variant={out ? 'danger' : low || remaining <= 0 ? 'warning' : 'success'}
          />
        </View>
      </Pressable>
    </View>
  );
}

/** Panier, client, paiement, totaux et bouton d'encaissement. */
function CartPanel({
  cart,
  cartTotal,
  articleCount,
  clientName,
  setClientName,
  clientPhone,
  setClientPhone,
  discount,
  setDiscount,
  notes,
  setNotes,
  paymentMethod,
  setPaymentMethod,
  discountValue,
  discountInvalid,
  totalToPay,
  canSubmit,
  submittingInvoice,
  onUpdateCartQty,
  onClearCart,
  onSubmitInvoice,
  lastInvoice,
  onOpenInvoice,
  inSheet = false,
}) {
  const { colors } = useTheme();
  // Options repliées par défaut : la plupart des ventes n'en ont pas besoin.
  const [showMore, setShowMore] = useState(Boolean(discount || notes));
  const wasEmpty = useRef(cart.length === 0);
  useEffect(() => {
    // Nouvelle vente : on replie de nouveau les options.
    if (cart.length === 0) wasEmpty.current = true;
    else if (wasEmpty.current) {
      wasEmpty.current = false;
      if (!discount && !notes) setShowMore(false);
    }
  }, [cart.length, discount, notes]);

  const discountError =
    discountInvalid && discount.trim()
      ? Number.isNaN(discountValue)
        ? 'Montant invalide.'
        : 'La remise ne peut pas dépasser le sous-total.'
      : undefined;

  return (
    <View>
      <View style={styles.cartHeader}>
        {/* Dans la feuille du téléphone, le titre est déjà en haut. */}
        {inSheet ? null : <Text style={[styles.cartTitle, { color: colors.text }]}>Nouvelle facture</Text>}
        {cart.length > 0 ? (
          <>
            <Text style={[styles.cartCount, { color: colors.textMuted }]}>
              {articleCount} {articleCount > 1 ? 'articles' : 'article'}
            </Text>
            <View style={styles.flex1} />
            {onClearCart ? (
              <Pressable
                onPress={onClearCart}
                accessibilityRole="button"
                accessibilityLabel="Vider le panier"
                hitSlop={8}
                style={({ pressed }) => [styles.linkBtn, pressed && { opacity: 0.6 }]}
              >
                <Text style={[styles.linkText, { color: colors.danger }]}>Vider</Text>
              </Pressable>
            ) : null}
          </>
        ) : null}
      </View>

      <StepTitle n={1} title="Boissons" done={cart.length > 0} />
      {cart.length === 0 ? (
        <View style={[styles.emptyCart, { borderColor: colors.border }]}>
          <Text style={[styles.emptyText, { color: colors.textMuted }]}>
            Touchez les boissons vendues dans la liste. Elles s’ajoutent ici.
          </Text>
        </View>
      ) : (
        <View style={[styles.lines, { borderColor: colors.border }]}>
          {cart.map((c, i) => (
            <View
              key={c.itemID}
              style={[styles.line, i > 0 && { borderTopWidth: 1, borderTopColor: colors.border }]}
            >
              <View style={styles.lineTop}>
                <Text style={[styles.lineName, { color: colors.text }]} numberOfLines={2}>
                  {c.itemName}
                </Text>
                <Text style={[styles.lineTotal, { color: colors.text }]}>{fmtFCFA(c.unitPrice * c.quantity)}</Text>
              </View>
              <View style={styles.lineBottom}>
                <Text style={[styles.lineMeta, { color: colors.textMuted }]}>{fmtFCFA(c.unitPrice)} l’unité</Text>
                <View style={[styles.stepper, { borderColor: colors.borderStrong }]}>
                  <QtyButton
                    icon={c.quantity === 1 ? 'trash-outline' : 'remove'}
                    label={c.quantity === 1 ? `Retirer ${c.itemName}` : `Diminuer la quantité de ${c.itemName}`}
                    danger={c.quantity === 1}
                    onPress={() => {
                      triggerSelection();
                      onUpdateCartQty(c.itemID, -1);
                    }}
                  />
                  <Text style={[styles.qty, { color: colors.text }]} accessibilityLabel={`Quantité ${c.quantity}`}>
                    {c.quantity}
                  </Text>
                  <QtyButton
                    icon="add"
                    label={`Augmenter la quantité de ${c.itemName}`}
                    onPress={() => {
                      triggerSelection();
                      onUpdateCartQty(c.itemID, 1);
                    }}
                  />
                </View>
              </View>
            </View>
          ))}
        </View>
      )}

      <StepTitle n={2} title="Client" style={styles.stepGap} />
      <Input
        label="Nom du client"
        placeholder="Ex : Bar Le Carrefour"
        value={clientName}
        onChangeText={setClientName}
        helperText={clientName.trim() ? undefined : 'Facultatif. Vide = « Client comptoir ».'}
        autoCapitalize="words"
      />
      {setClientPhone ? (
        <Input
          label="Téléphone du client"
          placeholder="Ex : 6 90 00 00 00"
          value={clientPhone}
          onChangeText={setClientPhone}
          keyboardType="phone-pad"
          helperText="Facultatif. Sert à envoyer la facture par WhatsApp."
        />
      ) : null}

      <Pressable
        onPress={() => setShowMore((v) => !v)}
        accessibilityRole="button"
        accessibilityState={{ expanded: showMore }}
        style={({ pressed }) => [styles.moreBtn, pressed && { opacity: 0.6 }]}
      >
        <Icon name={showMore ? 'remove' : 'add'} size={16} color={colors.primary} />
        <Text style={[styles.linkText, { color: colors.primary }]}>
          {showMore ? 'Masquer la remise et la note' : 'Ajouter une remise ou une note'}
        </Text>
      </Pressable>

      {showMore ? (
        <View>
          {setDiscount ? (
            <Input
              label="Remise en FCFA"
              placeholder="0"
              value={discount}
              onChangeText={(v) => setDiscount(keepDigits(v))}
              keyboardType="number-pad"
              error={discountError}
            />
          ) : null}
          {setNotes ? (
            <Input
              label="Note sur la facture"
              placeholder="Ex : livraison demain, 2 casiers consignés"
              value={notes}
              onChangeText={setNotes}
              multiline
              maxLength={500}
              inputStyle={styles.notesInput}
            />
          ) : null}
        </View>
      ) : null}


      {lastInvoice ? <LastSale invoice={lastInvoice} onOpenInvoice={onOpenInvoice} /> : null}
    </View>
  );
}

/** Totaux et bouton d'encaissement : toujours visibles en bas du panier. */
function CartFooter({
  cart,
  cartTotal,
  discountValue,
  discountInvalid,
  totalToPay,
  canSubmit,
  submittingInvoice,
  onSubmitInvoice,
  paymentMethod,
  setPaymentMethod,
}) {
  const { colors } = useTheme();
  return (
    <View style={[styles.footer, { borderTopColor: colors.border, backgroundColor: colors.surface }]}>
      {setPaymentMethod ? (
        <View style={styles.paySection}>
          <StepTitle n={3} title="Paiement" compact />
          <View style={[styles.segment, { backgroundColor: colors.surfaceMuted, borderColor: colors.border }]}>
            {PAYMENT_METHODS.map((m) => {
              const active = paymentMethod === m.key;
              return (
                <Pressable
                  key={m.key}
                  onPress={() => setPaymentMethod(m.key)}
                  accessibilityRole="radio"
                  accessibilityState={{ checked: active }}
                  style={({ pressed }) => [
                    styles.segmentItem,
                    active && [styles.segmentActive, { backgroundColor: colors.surface, borderColor: colors.border }],
                    pressed && { opacity: 0.8 },
                  ]}
                >
                  <Text
                    style={[styles.segmentText, { color: active ? colors.text : colors.textMuted }, active && font('600')]}
                    numberOfLines={1}
                  >
                    {m.label}
                  </Text>
                </Pressable>
              );
            })}
          </View>
        </View>
      ) : null}
      <View style={styles.summary}>
        <Row label="Sous-total" value={fmtFCFA(cartTotal)} />
        {discountValue > 0 && !discountInvalid ? (
          <Row label="Remise" value={`− ${fmtFCFA(discountValue)}`} color={colors.danger} />
        ) : null}
        <View style={styles.totalRow}>
          <Text style={[styles.totalLabel, { color: colors.text }]}>Total</Text>
          <Text style={[styles.totalValue, { color: colors.text }]} numberOfLines={1} adjustsFontSizeToFit>
            {fmtFCFA(totalToPay)}
          </Text>
        </View>
      </View>

      <Button
        title={cart.length ? `Valider la facture · ${fmtFCFA(totalToPay)}` : 'Valider la facture'}
        onPress={onSubmitInvoice}
        disabled={!canSubmit}
        loading={submittingInvoice}
        size="lg"
        style={styles.submit}
      />
    </View>
  );
}

/** Numéro d'étape : la facture se fait dans cet ordre (boissons, client, paiement). */
function StepNumber({ n, done }) {
  const { colors } = useTheme();
  return (
    <View
      style={[styles.stepNum, { backgroundColor: done ? colors.successSoft : colors.primarySoft }]}
      accessibilityElementsHidden
      importantForAccessibility="no"
    >
      {done ? (
        <Icon name="checkmark" size={13} color={colors.success} />
      ) : (
        <Text style={[styles.stepNumText, { color: colors.primary }]}>{n}</Text>
      )}
    </View>
  );
}

function StepTitle({ n, title, done, compact, style }) {
  const { colors } = useTheme();
  return (
    <View style={[styles.stepTitle, compact && styles.stepTitleCompact, style]} accessibilityRole="header">
      <StepNumber n={n} done={done} />
      <Text style={[styles.stepTitleText, { color: colors.text }]}>
        {title}
      </Text>
    </View>
  );
}

function QtyButton({ icon, label, onPress, danger }) {
  const { colors } = useTheme();
  return (
    <Pressable
      onPress={onPress}
      accessibilityRole="button"
      accessibilityLabel={label}
      hitSlop={4}
      style={({ pressed }) => [styles.qtyBtn, pressed && { backgroundColor: colors.surfaceMuted }]}
    >
      <Icon name={icon} size={16} color={danger ? colors.danger : colors.text} />
    </Pressable>
  );
}

function Row({ label, value, color }) {
  const { colors } = useTheme();
  return (
    <View style={styles.row}>
      <Text style={[styles.rowText, { color: color || colors.textSecondary }]}>{label}</Text>
      <Text style={[styles.rowText, styles.tabular, { color: color || colors.textSecondary }]}>{value}</Text>
    </View>
  );
}

/** Rappel de la dernière vente, avec accès direct à la facture. */
function LastSale({ invoice, onOpenInvoice }) {
  const { colors } = useTheme();
  return (
    <Pressable
      onPress={onOpenInvoice ? () => onOpenInvoice(invoice) : undefined}
      accessibilityRole="button"
      accessibilityLabel={`Voir la facture FAC-${invoice.salesOrderID}`}
      style={({ pressed }) => [
        styles.lastSale,
        { backgroundColor: colors.successSoft, borderColor: colors.border },
        pressed && { opacity: 0.85 },
      ]}
    >
      <Icon name="checkmark-circle" size={20} color={colors.success} />
      <View style={styles.flex1}>
        <Text style={[styles.lastSaleTitle, { color: colors.text }]}>
          Dernière vente · FAC-{invoice.salesOrderID}
        </Text>
        <Text style={[styles.lastSaleSub, { color: colors.textSecondary }]} numberOfLines={1}>
          {invoice.customerName} · {fmtFCFA(invoice.totalAmount)}
        </Text>
      </View>
      <Text style={[styles.linkText, { color: colors.primary }]}>Facture</Text>
      <Icon name="chevron-forward" size={16} color={colors.primary} />
    </Pressable>
  );
}

const styles = StyleSheet.create({
  flex1: { flex: 1 },
  tabular: typography.tabular,

  // Mise en page
  twoCol: { flex: 1, flexDirection: 'row' },
  productsCol: { flex: 1 },
  productsContent: { padding: spacing.lg, paddingBottom: spacing['3xl'] },
  productsContentWithBar: { paddingBottom: 120 },
  cartCol: { width: 400, borderLeftWidth: 1 },
  cartColContent: { padding: spacing.xl, paddingBottom: spacing['3xl'] },

  // Recherche et catégories
  searchField: { marginBottom: spacing.sm },
  chipsScroll: { marginBottom: spacing.md, flexGrow: 0 },
  chipsRow: { gap: spacing.sm, paddingRight: spacing.lg },
  chip: {
    minHeight: 36,
    paddingHorizontal: 14,
    borderRadius: radius.full,
    borderWidth: 1,
    alignItems: 'center',
    justifyContent: 'center',
  },
  chipText: { ...typography.caption, ...font('600'), fontSize: 13 },
  hint: { flexDirection: 'row', alignItems: 'center', gap: spacing.sm, marginBottom: spacing.md },
  hintText: { ...typography.bodySmall, flex: 1 },
  stepTitle: { flexDirection: 'row', alignItems: 'center', gap: spacing.sm, marginBottom: spacing.sm },
  stepTitleCompact: { marginBottom: spacing.xs },
  stepGap: { marginTop: spacing.xl },
  stepNum: { width: 22, height: 22, borderRadius: 11, alignItems: 'center', justifyContent: 'center' },
  stepNumText: { fontSize: 12, lineHeight: 14, ...font('700') },
  stepTitleText: { ...typography.callout, ...font('600') },
  cartCount: { ...typography.caption, ...typography.tabular },

  // Grille de produits
  grid: { flexDirection: 'row', flexWrap: 'wrap', marginHorizontal: -spacing.xs },
  tileWrap: { padding: spacing.xs },
  tile: {
    minHeight: 112,
    borderWidth: 1,
    borderRadius: radius.lg,
    padding: spacing.md,
  },
  tileTop: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'flex-start', gap: spacing.sm },
  inCart: { minWidth: 32, height: 24, paddingHorizontal: 8, borderRadius: radius.full, alignItems: 'center', justifyContent: 'center' },
  inCartText: { ...typography.caption, ...font('700'), ...typography.tabular },
  tileName: { ...typography.callout, lineHeight: 18 },
  tileUnit: { ...typography.caption, marginTop: 2 },
  tileBottom: {
    marginTop: 'auto',
    paddingTop: spacing.sm,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: spacing.xs,
  },
  tilePrice: { ...typography.callout, ...font('700'), ...typography.tabular, flexShrink: 1 },
  emptyBox: {
    borderWidth: 1,
    borderStyle: 'dashed',
    borderRadius: radius.lg,
    padding: spacing['2xl'],
    alignItems: 'center',
    gap: spacing.sm,
  },
  emptyText: { ...typography.bodySmall, textAlign: 'center' },

  // Barre panier (téléphone)
  bar: {
    position: 'absolute',
    left: spacing.md,
    right: spacing.md,
    bottom: spacing.md,
    borderRadius: radius.lg,
    borderWidth: 1,
    paddingVertical: spacing.sm,
    paddingLeft: spacing.lg,
    paddingRight: spacing.sm,
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.md,
  },
  barCount: { ...typography.caption },
  barTotal: { ...typography.title2, ...typography.tabular },
  sheetHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: spacing.lg,
    paddingVertical: spacing.md,
    borderBottomWidth: 1,
  },
  sheetTitle: { ...typography.title2 },
  sheetContent: { padding: spacing.lg, paddingBottom: spacing['3xl'] },
  iconBtn: { width: 44, height: 44, borderRadius: radius.full, alignItems: 'center', justifyContent: 'center' },

  // Panier
  cartHeader: { flexDirection: 'row', alignItems: 'center', gap: spacing.sm, marginBottom: spacing.md, minHeight: 32 },
  cartTitle: { ...typography.title2 },
  linkBtn: { minHeight: 32, justifyContent: 'center', paddingHorizontal: spacing.xs },
  linkText: { ...typography.callout },
  emptyCart: {
    borderWidth: 1,
    borderStyle: 'dashed',
    borderRadius: radius.md,
    paddingVertical: spacing.xl,
    paddingHorizontal: spacing.lg,
    alignItems: 'center',
  },
  lines: { borderWidth: 1, borderRadius: radius.md },
  line: { padding: spacing.md, gap: spacing.sm },
  lineTop: { flexDirection: 'row', alignItems: 'flex-start', justifyContent: 'space-between', gap: spacing.md },
  lineBottom: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', gap: spacing.md },
  lineName: { ...typography.callout, flex: 1 },
  lineMeta: { ...typography.caption, ...typography.tabular },
  lineTotal: { ...typography.callout, ...font('700'), ...typography.tabular },
  stepper: { flexDirection: 'row', alignItems: 'center', borderWidth: 1, borderRadius: radius.md, overflow: 'hidden' },
  qtyBtn: { width: 44, height: 40, alignItems: 'center', justifyContent: 'center' },
  qty: { ...typography.headline, ...typography.tabular, minWidth: 28, textAlign: 'center' },

  fieldTop: { marginTop: spacing.lg },
  fieldLabel: { ...typography.caption, ...font('600'), marginBottom: 6 },
  moreBtn: { flexDirection: 'row', alignItems: 'center', gap: 6, minHeight: 36, marginBottom: spacing.sm },
  notesInput: { minHeight: 64, textAlignVertical: 'top' },

  paySection: { marginBottom: spacing.md },
  segment: { flexDirection: 'row', borderWidth: 1, borderRadius: radius.md, padding: 3, gap: 3 },
  segmentItem: {
    flex: 1,
    minHeight: 42,
    borderRadius: radius.sm + 1,
    alignItems: 'center',
    justifyContent: 'center',
    paddingHorizontal: 4,
    borderWidth: 1,
    borderColor: 'transparent',
  },
  segmentActive: shadows.sm,
  segmentText: { ...typography.caption, fontSize: 13 },

  footer: { borderTopWidth: 1, paddingHorizontal: spacing.xl, paddingTop: spacing.md, paddingBottom: spacing.lg },
  summary: { gap: spacing.xs },
  row: { flexDirection: 'row', justifyContent: 'space-between' },
  rowText: { ...typography.bodySmall },
  totalRow: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'baseline', marginTop: spacing.xs },
  totalLabel: { ...typography.headline },
  totalValue: { ...typography.display, ...typography.tabular, flexShrink: 1, marginLeft: spacing.md },
  submit: { marginTop: spacing.md },

  lastSale: {
    marginTop: spacing.lg,
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.sm,
    borderWidth: 1,
    borderRadius: radius.md,
    padding: spacing.md,
    minHeight: 56,
  },
  lastSaleTitle: { ...typography.callout },
  lastSaleSub: { ...typography.caption, marginTop: 2 },
});
