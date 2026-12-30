// Utilise EXPO_PUBLIC_API_URL si défini (ex: Railway en production),
// sinon repli sur https://kecla-production.up.railway.app.
let baseUrl = (process.env.EXPO_PUBLIC_API_URL || 'https://kecla-production.up.railway.app')
  .trim()
  .replace(/\/+$/, '');

// Le champ « Serveur API » n'est affiché qu'en développement, ou si on le demande explicitement.
export const CAN_EDIT_SERVER_URL =
  (typeof __DEV__ !== 'undefined' && __DEV__) || process.env.EXPO_PUBLIC_SHOW_SERVER_URL === 'true';

let unauthorizedHandler = null;

/** Appelé quand le serveur répond 401 sur une requête authentifiée (session expirée). */
export function setUnauthorizedHandler(fn) {
  unauthorizedHandler = fn;
}

export class ApiError extends Error {
  constructor(message, status) {
    super(message);
    this.status = status;
  }
}

export function getApiUrl() {
  return baseUrl;
}

export function setApiUrl(url) {
  if (CAN_EDIT_SERVER_URL && url && url.trim()) {
    baseUrl = url.trim().replace(/\/+$/, '');
  }
}

export async function apiRequest(path, { method = 'GET', body, token, headers: extraHeaders } = {}) {
  const headers = { 'Content-Type': 'application/json', ...(extraHeaders || {}) };
  if (token) headers.Authorization = `Bearer ${token}`;

  let res;
  try {
    res = await fetch(`${baseUrl}${path}`, {
      method,
      headers,
      body: body ? JSON.stringify(body) : undefined,
    });
  } catch {
    throw new ApiError('Impossible de joindre le serveur. Vérifiez votre connexion internet.', 0);
  }

  const rawText = await res.text();
  let data = null;
  if (rawText) {
    try {
      data = JSON.parse(rawText);
    } catch {
      data = null;
    }
  }

  if (res.status === 401 && token && unauthorizedHandler) {
    unauthorizedHandler();
  }

  if (!data) {
    if (res.status === 404) {
      throw new ApiError(`Endpoint introuvable (${path} — HTTP 404). Vérifiez que le backend est à jour.`, 404);
    }
    throw new ApiError(`Réponse serveur non-JSON (HTTP ${res.status}). Vérifiez l'URL du serveur.`, res.status);
  }

  if (!res.ok || data.success === false) {
    throw new ApiError(data.message || `Erreur HTTP ${res.status}`, res.status);
  }
  return data;
}
