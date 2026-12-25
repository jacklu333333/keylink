import 'dart:typed_data';

/// Encodes the mouse report used by the trackpad surface:
///
/// ```
/// byte 0: buttons bitmask (bit0 left, bit1 right, bit2 middle)
/// byte 1: dx (relative, clamped to [-127, 127])
/// byte 2: dy (relative, clamped to [-127, 127])
/// byte 3: wheel (signed, clamped to [-127, 127])
/// ```
///
/// Values are transmitted as unsigned bytes; negative values use two's-complement
/// encoding (e.g. -127 → 0x81), which is what HID hosts expect for relative
/// reports.
class MouseReportEncoder {
  const MouseReportEncoder._();

  static const int reportLength = 4;
  static const int _clampMax = 127;
  static const int _clampMin = -127;

  /// Clamps [value] into the signed range the report can carry, then encodes
  /// it as an unsigned byte (two's complement).
  static int _toByte(int value) {
    final clamped = value.clamp(_clampMin, _clampMax);
    return clamped & 0xFF;
  }

  static Uint8List encode({
    required int buttons,
    required int dx,
    required int dy,
    required int wheel,
  }) {
    return Uint8List.fromList(<int>[
      buttons & 0xFF,
      _toByte(dx),
      _toByte(dy),
      _toByte(wheel),
    ]);
  }
}
