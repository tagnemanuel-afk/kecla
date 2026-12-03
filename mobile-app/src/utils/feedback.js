import { useEffect, useState } from 'react';
import { AccessibilityInfo, Platform } from 'react-native';
import * as Haptics from 'expo-haptics';

const isNative = Platform.OS === 'ios' || Platform.OS === 'android';

/**
 * Trigger light impact feedback on supported native platforms.
 */
export function triggerImpact() {
  if (!isNative) return;
  Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light).catch(() => {});
}

/**
 * Trigger subtle selection feedback on supported native platforms.
 */
export function triggerSelection() {
  if (!isNative) return;
  Haptics.selectionAsync().catch(() => {});
}

/**
 * Trigger notification feedback after an operation completes.
 * @param {'success' | 'error'} type
 */
export function triggerNotification(type = 'success') {
  if (!isNative) return;
  const feedbackType =
    type === 'error'
      ? Haptics.NotificationFeedbackType.Error
      : Haptics.NotificationFeedbackType.Success;
  Haptics.notificationAsync(feedbackType).catch(() => {});
}

/**
 * React hook that tracks the OS "Reduce Motion" accessibility preference.
 */
export function useReducedMotion() {
  const [reducedMotion, setReducedMotion] = useState(false);

  useEffect(() => {
    let mounted = true;
    AccessibilityInfo.isReduceMotionEnabled()
      .then((enabled) => {
        if (mounted) setReducedMotion(Boolean(enabled));
      })
      .catch(() => {});

    const subscription = AccessibilityInfo.addEventListener(
      'reduceMotionChanged',
      (enabled) => {
        setReducedMotion(Boolean(enabled));
      }
    );

    return () => {
      mounted = false;
      subscription?.remove?.();
    };
  }, []);

  return reducedMotion;
}
