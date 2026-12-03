let baseUrl = 'https://kecla-production.up.railway.app';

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
