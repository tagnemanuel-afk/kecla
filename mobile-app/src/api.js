// Utilise EXPO_PUBLIC_API_URL si défini (ex: Railway en production),
// sinon repli sur https://kecla-production.up.railway.app.
let baseUrl = (process.env.EXPO_PUBLIC_API_URL || 'https://kecla-production.up.railway.app')
  .trim()
  .replace(/\/+$/, '');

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

  const rawText = await res.text();
  let data = null;
  if (rawText) {
    try {
      data = JSON.parse(rawText);
    } catch {
      data = null;
    }
  }

  if (!data) {
    if (res.status === 404) {
      throw new Error(
        `Endpoint introuvable (${path} — HTTP 404). Vérifiez que le backend Railway est à jour.`
      );
    }
    throw new Error(
      `Réponse serveur non-JSON (HTTP ${res.status}). Vérifiez l'URL du serveur.`
    );
  }

  if (!res.ok || data.success === false) {
    throw new Error(data.message || `Erreur HTTP ${res.status}`);
  }
  return data;
}
