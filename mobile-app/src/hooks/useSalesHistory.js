import { useCallback, useEffect, useRef, useState } from 'react';
import { apiRequest } from '../api';

const PAGE_SIZE = 30;

/**
 * Historique des factures : recherche (client, téléphone, numéro), pagination, actualisation.
 */
export function useSalesHistory(token, onError, locationID = null) {
  const [orders, setOrders] = useState([]);
  const [query, setQuery] = useState('');
  // Période : 'all' | 'today' | '7d' | '30d'. Le total de la période vient du serveur.
  const [period, setPeriod] = useState('all');
  const [summary, setSummary] = useState(null);
  const [hasMore, setHasMore] = useState(false);
  const [loading, setLoading] = useState(false);
  const [loadingMore, setLoadingMore] = useState(false);
  const requestId = useRef(0);

  const fetchPage = useCallback(
    async (q, offset) => {
      const params =
        `limit=${PAGE_SIZE}&offset=${offset}` +
        (q ? `&q=${encodeURIComponent(q)}` : '') +
        (period !== 'all' ? `&period=${period}` : '') +
        (locationID ? `&locationID=${locationID}` : '');
      return apiRequest(`/api/sales?${params}`, { token });
    },
    [token, locationID, period]
  );

  const reload = useCallback(
    async (q = query) => {
      if (!token) return;
      const id = ++requestId.current;
      setLoading(true);
      try {
        const data = await fetchPage(q.trim(), 0);
        if (id !== requestId.current) return; // une recherche plus récente a été lancée
        setOrders(Array.isArray(data.orders) ? data.orders : []);
        setHasMore(Boolean(data.hasMore));
        setSummary(data.summary || null);
      } catch (err) {
        if (id === requestId.current && err.status !== 401) onError?.(err);
      } finally {
        if (id === requestId.current) setLoading(false);
      }
    },
    [token, query, fetchPage, onError]
  );

  const loadMore = useCallback(async () => {
    if (!token || !hasMore || loadingMore || loading) return;
    const id = requestId.current;
    setLoadingMore(true);
    try {
      const data = await fetchPage(query.trim(), orders.length);
      if (id !== requestId.current) return;
      setOrders((prev) => [...prev, ...(Array.isArray(data.orders) ? data.orders : [])]);
      setHasMore(Boolean(data.hasMore));
    } catch (err) {
      if (err.status !== 401) onError?.(err);
    } finally {
      setLoadingMore(false);
    }
  }, [token, hasMore, loadingMore, loading, fetchPage, query, orders.length, onError]);

  // Recherche avec un court délai pour ne pas appeler le serveur à chaque lettre.
  useEffect(() => {
    if (!token) return undefined;
    const t = setTimeout(() => reload(query), query ? 350 : 0);
    return () => clearTimeout(t);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [query, token, locationID, period]);

  // Actualisation discrète : seulement la 1re page, et pas si l'utilisateur a chargé plus de factures.
  const refreshSilently = useCallback(async () => {
    if (!token || loading || loadingMore || orders.length > PAGE_SIZE) return;
    const id = requestId.current;
    try {
      const data = await fetchPage(query.trim(), 0);
      if (id !== requestId.current) return;
      setOrders(Array.isArray(data.orders) ? data.orders : []);
      setHasMore(Boolean(data.hasMore));
      setSummary(data.summary || null);
    } catch {
      // silencieux
    }
  }, [token, loading, loadingMore, orders.length, fetchPage, query]);

  const reset = useCallback(() => {
    requestId.current += 1;
    setOrders([]);
    setQuery('');
    setPeriod('all');
    setSummary(null);
    setHasMore(false);
  }, []);

  return { orders, query, setQuery, period, setPeriod, summary, hasMore, loading, loadingMore, reload, loadMore, reset, refreshSilently };
}
