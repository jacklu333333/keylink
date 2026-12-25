import 'dart:typed_data';

import '../core/hid/keyboard_report.dart';
import 'keyboard_layout.dart';

const Set<int> _noModifiers = <int>{};

/// Translates key presses in a [KeyboardLayout] into HID keyboard reports.
///
/// Statelessness: the engine does not track held keys; the UI layer owns
/// modifier state and passes it via [press]'s `modifiers` argument. This keeps
/// the engine trivially testable and avoids drift between UI and reports.
class LayoutEngine {
  const LayoutEngine(this.layout);

  final KeyboardLayout layout;

  /// Encodes the report for pressing [keyId].
  ///
  /// For modifier keys, the report carries the modifier bit (and no keycode),
  /// matching how hosts expect modifiers to be signalled. For ordinary keys,
  /// [modifiers] (HID modifier usages) are OR-ed into the modifier byte.
  Uint8List press(String keyId, {Set<int> modifiers = _noModifiers}) {
    final cap = layout.cap(keyId);
    if (cap == null) {
      throw ArgumentError.value(
          keyId, 'keyId', 'unknown key in layout ${layout.id}');
    }
    if (cap.isModifier) {
      final mods = <int>{...modifiers, cap.hidUsage};
      return KeyboardReportEncoder.encode(
          modifiers: mods, keycodes: const <int>[]);
    }
    return KeyboardReportEncoder.encode(
        modifiers: modifiers, keycodes: <int>[cap.hidUsage]);
  }

  /// Encodes the all-zero "everything released" report.
  Uint8List releaseAll() => KeyboardReportEncoder.encode(
      modifiers: const <int>{}, keycodes: const <int>[]);
}
