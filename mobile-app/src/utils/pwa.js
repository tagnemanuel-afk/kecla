import { useEffect, useState } from 'react';
import { Platform } from 'react-native';

// Installation de l'app web (PWA) : enregistrement du service worker et invite « Installer ».
const isWeb = Platform.OS === 'web' && typeof window !== 'undefined';
let deferredPrompt = null;
const listeners = new Set();
const notify = () => listeners.forEach((fn) => fn());

if (isWeb) {
  // Chrome / Edge / Android : l'événement arrive tôt, on le garde pour le bouton.
  window.addEventListener('beforeinstallprompt', (e) => {
    e.preventDefault();
    deferredPrompt = e;
    notify();
  });
  window.addEventListener('appinstalled', () => {
    deferredPrompt = null;
    notify();
  });
}

export function registerServiceWorker() {
  if (!isWeb || !('serviceWorker' in navigator) || (typeof __DEV__ !== 'undefined' && __DEV__)) return;
  window.addEventListener('load', () => {
    navigator.serviceWorker.register('/sw.js').catch(() => {});
  });
}

function isStandalone() {
  if (!isWeb) return true;
  return window.matchMedia?.('(display-mode: standalone)').matches || window.navigator.standalone === true;
}

function isIOS() {
  if (!isWeb) return false;
  const ua = window.navigator.userAgent || '';
  return /iPad|iPhone|iPod/.test(ua) || (ua.includes('Macintosh') && 'ontouchend' in document);
}

/** État d'installation : can = bouton disponible, ios = expliquer « Sur l'écran d'accueil », installed = déjà installée. */
export function useInstallPrompt() {
  const [, force] = useState(0);
  useEffect(() => {
    const fn = () => force((n) => n + 1);
    listeners.add(fn);
    return () => listeners.delete(fn);
  }, []);
  const installed = isStandalone();
  return {
    installed,
    can: !installed && Boolean(deferredPrompt),
    ios: !installed && isIOS(),
    async install() {
      if (!deferredPrompt) return false;
      deferredPrompt.prompt();
      const choice = await deferredPrompt.userChoice.catch(() => null);
      deferredPrompt = null;
      notify();
      return choice?.outcome === 'accepted';
    },
  };
}
