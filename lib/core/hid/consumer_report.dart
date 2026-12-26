import 'dart:typed_data';

import 'hid_usage.dart';

/// Encoder for the Consumer (media) report: an 8-bit bitfield where each bit
/// maps to a declared consumer usage, in descriptor declaration order:
///
/// | bit | usage            |
/// |-----|------------------|
/// | 0   | Scan Next Track  (0xB5) |
/// | 1   | Scan Previous Track (0xB6) |
/// | 2   | Play/Pause       (0xCD) |
/// | 3   | Mute             (0xE2) |
/// | 4   | Volume Increment  (0xE9) |
/// | 5   | Volume Decrement  (0xEA) |
/// | 6   | Brightness Inc    (0x6F) |
/// | 7   | Brightness Dec    (0x70) |
///
/// Keys are momentary: send the bit set, then send an all-zero report to
/// release (matching how hosts treat consumer keys).
class ConsumerReportEncoder {
  const ConsumerReportEncoder._();

  /// Maps a consumer usage ID to its bit position; throws [ArgumentError] for
  /// usages the descriptor does not declare.
  static int bitForUsage(int usage) {
    switch (usage) {
      case HidUsage.consumerScanNext:
        return 0;
      case HidUsage.consumerScanPrevious:
        return 1;
      case HidUsage.consumerPlayPause:
        return 2;
      case HidUsage.consumerMute:
        return 3;
      case HidUsage.consumerVolumeUp:
        return 4;
      case HidUsage.consumerVolumeDown:
        return 5;
      case HidUsage.consumerBrightnessInc:
        return 6;
      case HidUsage.consumerBrightnessDec:
        return 7;
      default:
        throw ArgumentError.value(
            usage, 'usage', 'not declared in report descriptor');
    }
  }

  /// Encodes a single momentary consumer key press as a 1-byte report.
  static Uint8List encodePress(int usage) {
    return Uint8List.fromList(<int>[1 << bitForUsage(usage)]);
  }

  /// Encodes the all-zero "key released" report.
  static Uint8List encodeRelease() => Uint8List.fromList(<int>[0]);
}
