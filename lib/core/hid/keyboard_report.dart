import 'dart:typed_data';

import 'hid_usage.dart';

/// Encodes the standard 8-byte boot-protocol keyboard report:
///
/// ```
/// byte 0: modifier bitfield (bit0 LCtrl … bit7 RGUI)
/// bytes 1-6: up to 6 simultaneous keycodes (6KRO)
/// byte 7: reserved (0)
/// ```
///
/// When more than 6 keycodes are pressed, the first keycode slot is replaced
/// by [HidUsage.errorRollOver] (0x01), matching the 6KRO convention used by
/// host OSes.
class KeyboardReportEncoder {
  const KeyboardReportEncoder._();

  static const int reportLength = 8;
  static const int maxKeys = 6;

  /// Builds the modifier bitfield from a set of modifier HID usages.
  static int modifierByte(Iterable<int> modifiers) {
    var byte = 0;
    for (final usage in modifiers) {
      final bit = HidUsage.modifierBits[usage];
      if (bit == null) {
        throw ArgumentError.value(usage, 'modifiers', 'not a modifier usage');
      }
      byte |= bit;
    }
    return byte;
  }

  /// Encodes a keyboard report. [keycodes] are USB HID keyboard usage codes
  /// (Keyboard/Keypad page), order-insensitive; duplicates are collapsed.
  ///
  /// 6KRO overflow: when more than [maxKeys] unique keycodes are pressed, the
  /// first keycode slot is replaced by [HidUsage.errorRollOver] and the
  /// remaining keycodes pack into slots 2..6.
  static Uint8List encode(
      {required Set<int> modifiers, required List<int> keycodes}) {
    final report = Uint8List(reportLength);
    report[0] = modifierByte(modifiers);

    final unique = keycodes.toSet().toList();
    if (unique.length > maxKeys) {
      report[1] = HidUsage.errorRollOver;
      final rest = unique.skip(1).take(maxKeys - 1);
      var i = 0;
      for (final code in rest) {
        report[2 + i] = code;
        i++;
      }
    } else {
      for (var i = 0; i < unique.length; i++) {
        report[1 + i] = unique[i];
      }
    }
    return report;
  }
}
