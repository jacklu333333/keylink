import 'package:flutter/services.dart';

/// Central haptic feedback policy (spec G4: keypress, trackpad edges, and
/// connection state are independently tunable; v1 exposes the global enable +
/// intensity from [ThemeTokens], with per-event styling here).
class HapticsCoordinator {
  const HapticsCoordinator({this.enabled = true});

  final bool enabled;

  Future<void> keyPress() => _fire(HapticFeedback.lightImpact);

  Future<void> trackpadTap() => _fire(HapticFeedback.selectionClick);

  Future<void> connectionChange() => _fire(HapticFeedback.mediumImpact);

  Future<void> _fire(Future<void> Function() action) async {
    if (!enabled) return;
    try {
      await action();
    } catch (_) {
      // Haptics are best-effort: platforms without support (or test
      // environments without the system channel) must never break input.
    }
  }
}
