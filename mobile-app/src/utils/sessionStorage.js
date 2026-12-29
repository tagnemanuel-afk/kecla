import { Platform } from 'react-native';
import * as SecureStore from 'expo-secure-store';

// Stockage de la session : SecureStore (chiffré) sur mobile, localStorage sur le web.
const KEY = 'keclasarl_session';

export async function saveSession(session) {
  const value = JSON.stringify(session);
  if (Platform.OS === 'web') {
    window.localStorage.setItem(KEY, value);
  } else {
    await SecureStore.setItemAsync(KEY, value);
  }
}

export async function loadSession() {
  try {
    const raw =
      Platform.OS === 'web' ? window.localStorage.getItem(KEY) : await SecureStore.getItemAsync(KEY);
    return raw ? JSON.parse(raw) : null;
  } catch {
    return null;
  }
}

export async function clearSession() {
  try {
    if (Platform.OS === 'web') window.localStorage.removeItem(KEY);
    else await SecureStore.deleteItemAsync(KEY);
  } catch {
    // rien à faire
  }
}
