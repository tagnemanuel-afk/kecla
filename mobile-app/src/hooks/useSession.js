import { useCallback, useEffect, useState } from 'react';
import { apiRequest, setApiUrl, setUnauthorizedHandler } from '../api';
import { clearSession, loadSession, saveSession } from '../utils/sessionStorage';

/**
 * Session utilisateur : connexion, inscription, restauration au démarrage,
 * déconnexion automatique si le serveur répond 401.
 */
export function useSession() {
  const [token, setToken] = useState(null);
  const [user, setUser] = useState(null);
  const [restoring, setRestoring] = useState(true);
  const [sessionMessage, setSessionMessage] = useState('');

  const logout = useCallback(async (message = '') => {
    setToken(null);
    setUser(null);
    setSessionMessage(message);
    await clearSession();
  }, []);

  useEffect(() => {
    setUnauthorizedHandler(() => logout('Session expirée. Reconnectez-vous.'));
    return () => setUnauthorizedHandler(null);
  }, [logout]);

  // Restauration de la session enregistrée, vérifiée auprès du serveur.
  useEffect(() => {
    let cancelled = false;
    (async () => {
      const saved = await loadSession();
      if (saved?.token) {
        try {
          const data = await apiRequest('/api/auth/me', { token: saved.token });
          if (!cancelled) {
            setToken(saved.token);
            setUser(data.user);
          }
        } catch (err) {
          // Hors ligne : on garde la session, le serveur la revalidera à la prochaine requête.
          if (!cancelled && err.status === 0) {
            setToken(saved.token);
            setUser(saved.user);
          } else {
            await clearSession();
          }
        }
      }
      if (!cancelled) setRestoring(false);
    })();
    return () => {
      cancelled = true;
    };
  }, []);

  const authenticate = useCallback(async (mode, { userID, name, email, password, serverUrl, setupCode }) => {
    setApiUrl(serverUrl);
    const endpoint = mode === 'register' ? '/api/auth/register' : '/api/auth/login';
    const body =
      mode === 'register' ? { userID, name, email, password, setupCode: setupCode?.trim() || undefined } : { userID, password };
    const data = await apiRequest(endpoint, { method: 'POST', body });
    setToken(data.token);
    setUser(data.user);
    setSessionMessage('');
    await saveSession({ token: data.token, user: data.user });
  }, []);

  // Relire le compte (ex. : un administrateur vient de créer son dépôt).
  const refreshUser = useCallback(async () => {
    if (!token) return;
    const data = await apiRequest('/api/auth/me', { token });
    setUser(data.user);
    await saveSession({ token, user: data.user });
  }, [token]);

  return { token, user, restoring, sessionMessage, authenticate, logout, refreshUser };
}
