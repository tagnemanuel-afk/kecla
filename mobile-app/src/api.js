import { Platform } from 'react-native';

// Sur Web: http://localhost:3001
// Sur Emulateur Android: http://10.0.2.2:3001
// Sur Téléphone Android physique (même Wi-Fi): remplacez par l'IP de votre PC, ex: http://192.168.1.25:3001
let baseUrl = Platform.OS === 'android' ? 'http://10.0.2.2:3001' : 'http://localhost:3001';

export function getApiUrl() {
  return baseUrl;
}

export function setApiUrl(url) {
  if (url && url.trim()) {
    baseUrl = url.trim().replace(/\/+$/, '');
  }
}

export async function apiRequest(path, { method = 'GET', body, token } = {}) {
  const headers = { 'Content-Type': 'application/json' };
  if (token) headers.Authorization = `Bearer ${token}`;

  const res = await fetch(`${baseUrl}${path}`, {
    method,
    headers,
    body: body ? JSON.stringify(body) : undefined,
  });

  const data = await res.json().catch(() => ({ success: false, message: 'Réponse serveur invalide.' }));
  if (!res.ok || data.success === false) {
    throw new Error(data.message || `Erreur HTTP ${res.status}`);
  }
  return data;
}
