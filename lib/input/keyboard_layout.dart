import '../core/hid/hid_usage.dart';

/// A single physical key position on the virtual keyboard.
///
/// [hidUsage] is the USB HID keyboard usage code for the **physical position**
/// (US keyboard position semantics). The target device's OS keyboard layout and
/// IME decide which character that position produces — that is what makes
/// Zhuyin/Changjie/行列 support "free": we send position keycodes and the
/// target's IME composes.
class KeyCap {
  const KeyCap({
    required this.id,
    required this.label,
    required this.hidUsage,
    this.shiftedLabel,
    this.isModifier = false,
  });

  /// Unique key id within a layout (e.g. 'q', 'shiftLeft', 'space').
  final String id;

  /// Display label for the unshifted state.
  final String label;

  /// Display label for the shifted state (decorative — the target OS applies
  /// its own layout to produce the actual character).
  final String? shiftedLabel;

  /// USB HID keyboard usage code sent when this key is pressed.
  final int hidUsage;

  /// True for modifier keys (shift/ctrl/alt/gui); the UI tracks their held
  /// state and ORs the modifier byte into subsequent key reports.
  final bool isModifier;
}

/// A keyboard layout: rows of [KeyCap]s.
class KeyboardLayout {
  const KeyboardLayout({
    required this.id,
    required this.labelKey,
    required this.rows,
  });

  /// Stable machine id, e.g. 'qwerty_en', 'zhuyin'.
  final String id;

  /// i18n key for the human-readable layout name.
  final String labelKey;

  /// Rows of key caps, top to bottom.
  final List<List<KeyCap>> rows;

  /// Flat lookup by key id.
  KeyCap? cap(String keyId) {
    for (final row in rows) {
      for (final cap in row) {
        if (cap.id == keyId) return cap;
      }
    }
    return null;
  }

  /// All modifier key ids in this layout.
  Iterable<String> get modifierKeyIds =>
      rows.expand((row) => row).where((c) => c.isModifier).map((c) => c.id);
}