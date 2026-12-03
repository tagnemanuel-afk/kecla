import React, { createContext, useContext, useEffect, useMemo, useState } from 'react';
import { Platform, useColorScheme } from 'react-native';
import * as FileSystem from 'expo-file-system';
import { darkColors, lightColors } from './colors';

const STORAGE_KEY = 'kecla_theme_mode';
const VALID_MODES = new Set(['light', 'dark', 'system']);

function readInitialWebMode() {
  if (Platform.OS !== 'web' || typeof window === 'undefined') return 'system';
  try {
    const saved = window.localStorage.getItem(STORAGE_KEY);
    return VALID_MODES.has(saved) ? saved : 'system';
  } catch {
    return 'system';
  }
}

const ThemeContext = createContext({
  mode: 'system',
  isDark: false,
  colors: lightColors,
  setMode: () => {},
});

/**
 * Provides Light / Dark / System theme state with local persistence.
 */
export function ThemeProvider({ children }) {
  const systemScheme = useColorScheme();
  const [mode, setModeState] = useState(readInitialWebMode);
  const [ready, setReady] = useState(Platform.OS === 'web');

  useEffect(() => {
    if (Platform.OS === 'web') return;
    let mounted = true;
    const path = `${FileSystem.documentDirectory}kecla-theme.json`;
    FileSystem.readAsStringAsync(path)
      .then((raw) => {
        const parsed = JSON.parse(raw);
        if (mounted && VALID_MODES.has(parsed?.mode)) {
          setModeState(parsed.mode);
        }
      })
      .catch(() => {})
      .finally(() => {
        if (mounted) setReady(true);
      });
    return () => {
      mounted = false;
    };
  }, []);

  const setMode = (nextMode) => {
    if (!VALID_MODES.has(nextMode)) return;
    setModeState(nextMode);
    if (Platform.OS === 'web' && typeof window !== 'undefined') {
      try {
        window.localStorage.setItem(STORAGE_KEY, nextMode);
      } catch {}
    } else if (FileSystem.documentDirectory) {
      const path = `${FileSystem.documentDirectory}kecla-theme.json`;
      FileSystem.writeAsStringAsync(path, JSON.stringify({ mode: nextMode })).catch(() => {});
    }
  };

  const resolvedScheme = mode === 'system' ? systemScheme || 'light' : mode;
  const isDark = resolvedScheme === 'dark';

  const value = useMemo(
    () => ({
      mode,
      isDark,
      colors: isDark ? darkColors : lightColors,
      setMode,
    }),
    [mode, isDark]
  );

  if (!ready) return null;

  return <ThemeContext.Provider value={value}>{children}</ThemeContext.Provider>;
}

export function useTheme() {
  return useContext(ThemeContext);
}
