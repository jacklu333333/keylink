import 'package:flutter/foundation.dart';

/// Tracks the held-modifier state and the optimistic Caps lock state of the
/// on-screen keyboard.
///
/// [KeyboardView] feeds this state; the Touch Bar (and any other listener)
/// listens to it. Modifier keys are press-and-hold ([modifierDown] /
/// [modifierUp]); Caps is an optimistic local toggle ([toggleCaps]) — the
/// target OS owns the real LED state, so the badge mirrors what the user
/// pressed.
class KeyboardModifierState extends ChangeNotifier {
  final Set<int> _held = <int>{};
  bool _capsOn = false;

  /// HID usages (0xE0-0xE7 range) of currently held modifier keys.
  /// Unmodifiable view — mutate via [modifierDown]/[modifierUp].
  Set<int> get heldModifiers => Set.unmodifiable(_held);

  /// Optimistic Caps lock state, flipped by [toggleCaps].
  bool get capsOn => _capsOn;

  /// Records a modifier press. Notifies only when the set actually changes
  /// (duplicate downs are silent no-ops).
  void modifierDown(int usage) {
    if (_held.add(usage)) {
      notifyListeners();
    }
  }

  /// Records a modifier release. Notifies only when the set actually changes
  /// (releasing an unheld modifier is a silent no-op).
  void modifierUp(int usage) {
    if (_held.remove(usage)) {
      notifyListeners();
    }
  }

  /// Flips the optimistic Caps lock state and notifies listeners.
  void toggleCaps() {
    _capsOn = !_capsOn;
    notifyListeners();
  }
}
