import { useCallback, useMemo, useState } from 'react';

/**
 * Panier de la caisse. La quantité est limitée au stock disponible
 * (le serveur refuse de toute façon une vente supérieure au stock).
 * `onLimit(message)` est appelé quand on essaie de dépasser le stock.
 */
export function useCart(items, onLimit) {
  const [cart, setCart] = useState([]);

  const stockOf = useCallback(
    (itemID) => {
      const it = items.find((i) => i.itemID === itemID);
      return it ? Number(it.currentStock || 0) : 0;
    },
    [items]
  );

  const addToCart = useCallback(
    (item) => {
      const available = stockOf(item.itemID);
      const inCart = cart.find((c) => c.itemID === item.itemID)?.quantity || 0;
      if (inCart + 1 > available) {
        onLimit?.(
          available <= 0
            ? `${item.itemName} est en rupture de stock.`
            : `Stock disponible pour ${item.itemName} : ${available}.`
        );
        return;
      }
      setCart((prev) => {
        const existing = prev.find((c) => c.itemID === item.itemID);
        if (existing) {
          return prev.map((c) => (c.itemID === item.itemID ? { ...c, quantity: c.quantity + 1 } : c));
        }
        return [
          ...prev,
          { itemID: item.itemID, itemName: item.itemName, unitPrice: Number(item.unitPrice), quantity: 1 },
        ];
      });
    },
    [cart, stockOf, onLimit]
  );

  const updateCartQty = useCallback(
    (itemID, delta) => {
      const line = cart.find((c) => c.itemID === itemID);
      if (line && delta > 0 && line.quantity + delta > stockOf(itemID)) {
        onLimit?.(`Stock disponible pour ${line.itemName} : ${stockOf(itemID)}.`);
        return;
      }
      setCart((prev) =>
        prev
          .map((c) => (c.itemID === itemID ? { ...c, quantity: c.quantity + delta } : c))
          .filter((c) => c.quantity > 0)
      );
    },
    [cart, stockOf, onLimit]
  );

  const clearCart = useCallback(() => setCart([]), []);

  const cartTotal = useMemo(() => cart.reduce((s, c) => s + c.quantity * c.unitPrice, 0), [cart]);

  return { cart, cartTotal, addToCart, updateCartQty, clearCart };
}
