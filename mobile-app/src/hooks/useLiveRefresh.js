import { useEffect, useRef } from 'react';
import { AppState, Platform } from 'react-native';

/**
 * Actualisation automatique : appelle `refresh` toutes les `intervalMs` tant que l'app est visible,
 * et tout de suite quand on revient sur l'app (onglet, fenêtre, retour du réseau).
 * Ainsi une vente faite sur un autre appareil apparaît sans recharger la page.
 */
export function useLiveRefresh(refresh, { enabled = true, intervalMs = 10000 } = {}) {
  const fn = useRef(refresh);
  fn.current = refresh;

  useEffect(() => {
    if (!enabled) return undefined;
    let busy = false;
    const run = async () => {
      if (busy) return;
      if (Platform.OS === 'web' && typeof document !== 'undefined' && document.visibilityState === 'hidden') return;
      busy = true;
      try {
        await fn.current();
      } catch {
        // silencieux : la prochaine actualisation réessaiera
      } finally {
        busy = false;
      }
    };

    const timer = setInterval(run, intervalMs);
    const cleanups = [() => clearInterval(timer)];

    if (Platform.OS === 'web' && typeof window !== 'undefined') {
      const onVisible = () => document.visibilityState === 'visible' && run();
      document.addEventListener('visibilitychange', onVisible);
      window.addEventListener('focus', run);
      window.addEventListener('online', run);
      cleanups.push(() => {
        document.removeEventListener('visibilitychange', onVisible);
        window.removeEventListener('focus', run);
        window.removeEventListener('online', run);
      });
    } else {
      const sub = AppState.addEventListener('change', (s) => s === 'active' && run());
      cleanups.push(() => sub.remove());
    }
    return () => cleanups.forEach((c) => c());
  }, [enabled, intervalMs]);
}
