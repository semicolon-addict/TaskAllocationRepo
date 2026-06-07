import type { TokenResponse } from './types';

const API_BASE = import.meta.env.VITE_API_BASE ?? '';

const TOKEN_KEYS = {
  access: 'uti_access_token',
  refresh: 'uti_refresh_token',
  role: 'uti_role'
} as const;

type AuthListener = () => void;
const authListeners = new Set<AuthListener>();
let refreshPromise: Promise<TokenResponse> | null = null;
let refreshTimer: ReturnType<typeof setTimeout> | null = null;

function setCookie(name: string, value: string, maxAgeDays: number) {
  const maxAge = maxAgeDays * 24 * 60 * 60;
  document.cookie = `${name}=${encodeURIComponent(value)}; path=/; max-age=${maxAge}; SameSite=Lax`;
}

function getCookie(name: string): string | null {
  const match = document.cookie.match(new RegExp(`(?:^|; )${name.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}=([^;]*)`));
  return match ? decodeURIComponent(match[1]) : null;
}

function deleteCookie(name: string) {
  document.cookie = `${name}=; path=/; max-age=0`;
}

function readToken(key: keyof typeof TOKEN_KEYS) {
  return localStorage.getItem(TOKEN_KEYS[key]) ?? getCookie(TOKEN_KEYS[key]);
}

export function getStoredAuth() {
  const token = readToken('access');
  const refreshToken = readToken('refresh');
  const role = readToken('role');

  if (token && refreshToken && role && !localStorage.getItem(TOKEN_KEYS.access)) {
    localStorage.setItem(TOKEN_KEYS.access, token);
    localStorage.setItem(TOKEN_KEYS.refresh, refreshToken);
    localStorage.setItem(TOKEN_KEYS.role, role);
  }

  return { token, refreshToken, role };
}

export function storeAuth(tokens: TokenResponse) {
  localStorage.setItem(TOKEN_KEYS.access, tokens.accessToken);
  localStorage.setItem(TOKEN_KEYS.refresh, tokens.refreshToken);
  localStorage.setItem(TOKEN_KEYS.role, tokens.role);
  setCookie(TOKEN_KEYS.access, tokens.accessToken, 1);
  setCookie(TOKEN_KEYS.refresh, tokens.refreshToken, 7);
  setCookie(TOKEN_KEYS.role, tokens.role, 7);
  scheduleProactiveRefresh();
}

function clearStoredAuth() {
  for (const key of Object.values(TOKEN_KEYS)) {
    localStorage.removeItem(key);
    deleteCookie(key);
  }
  if (refreshTimer) {
    clearTimeout(refreshTimer);
    refreshTimer = null;
  }
}

function notifyAuthExpired() {
  clearStoredAuth();
  authListeners.forEach((listener) => listener());
}

export function clearAuth() {
  notifyAuthExpired();
}

export function onAuthExpired(listener: AuthListener) {
  authListeners.add(listener);
  return () => {
    authListeners.delete(listener);
  };
}

function decodeTokenExpiry(token: string): number | null {
  try {
    const payload = JSON.parse(atob(token.split('.')[1]));
    return typeof payload.exp === 'number' ? payload.exp * 1000 : null;
  } catch {
    return null;
  }
}

async function refreshAccessToken(): Promise<TokenResponse> {
  if (refreshPromise) {
    return refreshPromise;
  }

  refreshPromise = (async () => {
    const refreshToken = readToken('refresh');
    if (!refreshToken) {
      throw new Error('No refresh token');
    }

    const response = await fetch(`${API_BASE}/api/auth/refresh`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ refreshToken })
    });

    if (!response.ok) {
      throw new Error('Refresh failed');
    }

    const tokens = (await response.json()) as TokenResponse;
    storeAuth(tokens);
    return tokens;
  })().finally(() => {
    refreshPromise = null;
  });

  return refreshPromise;
}

export function scheduleProactiveRefresh() {
  if (refreshTimer) {
    clearTimeout(refreshTimer);
    refreshTimer = null;
  }

  const token = readToken('access');
  if (!token) {
    return;
  }

  const expiry = decodeTokenExpiry(token);
  if (!expiry) {
    return;
  }

  const refreshAt = expiry - 5 * 60 * 1000;
  const delay = Math.max(refreshAt - Date.now(), 0);

  refreshTimer = setTimeout(() => {
    refreshAccessToken().catch(() => notifyAuthExpired());
  }, delay);
}

export async function logout(): Promise<void> {
  const refreshToken = readToken('refresh');
  clearStoredAuth();

  if (refreshToken) {
    try {
      await fetch(`${API_BASE}/api/auth/logout`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ refreshToken })
      });
    } catch {
      // Best-effort server-side revocation.
    }
  }
}

export async function api<T>(path: string, options: RequestInit = {}, didRefresh = false): Promise<T> {
  const isPublicRequest = path === '/api/articles' || path.startsWith('/api/articles?') || path.startsWith('/api/articles/');
  const token = isPublicRequest ? null : readToken('access');
  const response = await fetch(`${API_BASE}${path}`, {
    ...options,
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...(options.headers ?? {})
    }
  });

  if (!response.ok) {
    if (!isPublicRequest && (response.status === 401 || response.status === 403) && !didRefresh && path !== '/api/auth/refresh') {
      try {
        await refreshAccessToken();
        return api<T>(path, options, true);
      } catch {
        notifyAuthExpired();
      }
    }

    const body = await response.json().catch(() => ({
      error: !isPublicRequest && (response.status === 401 || response.status === 403)
        ? 'Your session could not be verified. Please log in again.'
        : response.status >= 500
          ? 'The server is temporarily unavailable. Please try again shortly.'
          : response.statusText
    }));
    throw new Error(body.error ?? 'Request failed');
  }

  if (response.status === 204) {
    return undefined as T;
  }

  return response.json() as Promise<T>;
}
