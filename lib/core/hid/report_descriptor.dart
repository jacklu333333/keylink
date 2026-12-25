import 'dart:typed_data';

/// HID report descriptor for KeyLink's BLE HID device.
///
/// Declares three input collections with distinct report IDs so hosts can
/// demultiplex them:
///
/// | Report ID | Collection        | Payload                                  |
/// |-----------|-------------------|-------------------------------------------|
/// | 1         | Keyboard (6KRO)   | 8 bytes: modifier + 6 keycodes + reserved |
/// | 2         | Mouse             | 4 bytes: buttons + dx + dy + wheel        |
/// | 3         | Consumer (media)  | 2 bytes: 16-bit consumer usage field      |
/// | 4         | Keyboard LED output| 1 byte: num/caps/scroll/compose/kana     |
///
/// The Kotlin (Android) and Swift (iOS) modules must embed the exact same
/// bytes; `test/hid/report_descriptor_sync_test.dart` enforces this by
/// parsing the native sources.
class ReportDescriptor {
  const ReportDescriptor._();

  static const int keyboardReportId = 1;
  static const int mouseReportId = 2;
  static const int consumerReportId = 3;
  static const int keyboardLedReportId = 4;

  /// Full descriptor: keyboard + mouse + consumer collections.
  static Uint8List keyboardMouseConsumer() => Uint8List.fromList(_descriptor);

  // Item encoding reminder: byte = (tag << 4) | (type << 2) | size.
  // type: 00 = main, 01 = global, 10 = local (per HID spec 6.2.2).
  // size: 00 = 0 bytes, 01 = 1, 10 = 2, 11 = 4.
  static const List<int> _descriptor = <int>[
    // ===== Keyboard collection (Report ID 1) =====
    0x05, 0x01, // Usage Page (Generic Desktop)
    0x09, 0x06, // Usage (Keyboard)
    0xA1, 0x01, // Collection (Application)
    0x85, keyboardReportId, //   Report ID (1)
    // Modifier keys: 8 x 1-bit fields, usages 0xE0-0xE7.
    0x05, 0x07, //   Usage Page (Keyboard/Keypad)
    0x19, 0xE0, //   Usage Minimum (LeftControl)
    0x29, 0xE7, //   Usage Maximum (Right GUI)
    0x15, 0x00, //   Logical Minimum (0)
    0x25, 0x01, //   Logical Maximum (1)
    0x75, 0x01, //   Report Size (1)
    0x95, 0x08, //   Report Count (8)
    0x81, 0x02, //   Input (Data,Var,Abs)
    // Keycodes: 6 x 8-bit fields, usages 0x00-0xFF.
    0x19, 0x00, //   Usage Minimum (0)
    0x2A, 0xFF, 0x00, 0x00, 0x00, //   Usage Maximum (0xFF, 32-bit item)
    0x15, 0x00, //   Logical Minimum (0)
    0x26, 0xFF, 0x00, //   Logical Maximum (0xFF, 16-bit item)
    0x75, 0x08, //   Report Size (8)
    0x95, 0x06, //   Report Count (6)
    0x81, 0x02, //   Input (Data,Var,Abs)
    // Reserved byte (boot-protocol compatibility).
    0x75, 0x08, //   Report Size (8)
    0x95, 0x01, //   Report Count (1)
    0x81, 0x03, //   Input (Cnst,Var,Abs)
    // LED output report (Report ID 4): NumLock/CapsLock/ScrollLock/Compose/Kana.
    0x05, 0x08, //   Usage Page (LED)
    0x85, keyboardLedReportId, //   Report ID (4)
    0x19, 0x01, //   Usage Minimum (Num Lock)
    0x29, 0x05, //   Usage Maximum (Kana)
    0x15, 0x00, //   Logical Minimum (0)
    0x25, 0x01, //   Logical Maximum (1)
    0x75, 0x01, //   Report Size (1)
    0x95, 0x05, //   Report Count (5)
    0x91, 0x02, //   Output (Data,Var,Abs)
    0x75, 0x03, //   Report Size (3)
    0x95, 0x01, //   Report Count (1)
    0x91, 0x03, //   Output (Cnst,Var,Abs)
    0xC0, // End Collection

    // ===== Mouse collection (Report ID 2) =====
    0x05, 0x01, // Usage Page (Generic Desktop)
    0x09, 0x02, // Usage (Mouse)
    0xA1, 0x01, // Collection (Application)
    0x85, mouseReportId, //   Report ID (2)
    0x09, 0x01, //   Usage (Pointer)
    0xA1, 0x00, //   Collection (Physical)
    // Buttons: 3 x 1-bit (left/right/middle) + 5-bit padding.
    0x05, 0x09, //     Usage Page (Button)
    0x19, 0x01, //     Usage Minimum (Button 1)
    0x29, 0x03, //     Usage Maximum (Button 3)
    0x15, 0x00, //     Logical Minimum (0)
    0x25, 0x01, //     Logical Maximum (1)
    0x75, 0x01, //     Report Size (1)
    0x95, 0x03, //     Report Count (3)
    0x81, 0x02, //     Input (Data,Var,Abs)
    0x75, 0x05, //     Report Size (5)
    0x95, 0x01, //     Report Count (1)
    0x81, 0x03, //     Input (Cnst,Var,Abs)
    // X, Y, Wheel: relative, logical -127..127, 8-bit each.
    0x05, 0x01, //     Usage Page (Generic Desktop)
    0x09, 0x30, //     Usage (X)
    0x09, 0x31, //     Usage (Y)
    0x09, 0x38, //     Usage (Wheel)
    0x15, 0x81, //     Logical Minimum (-127)
    0x25, 0x7F, //     Logical Maximum (127)
    0x75, 0x08, //     Report Size (8)
    0x95, 0x03, //     Report Count (3)
    0x81, 0x06, //     Input (Data,Var,Rel)
    0xC0, //   End Collection (Physical)
    0xC0, // End Collection

    // ===== Consumer collection (Report ID 3) =====
    // Bitfield: each declared Usage occupies one bit, in declaration order
    // (bit 0 = first Usage item). Verified against USB HID Usage Tables 1.22
    // §15 (Consumer Page 0x0C).
    0x05, 0x0C, // Usage Page (Consumer)
    0x09, 0x01, // Usage (Consumer Control)
    0xA1, 0x01, // Collection (Application)
    0x85, consumerReportId, //   Report ID (3)
    0x15, 0x00, //   Logical Minimum (0)
    0x25, 0x01, //   Logical Maximum (1)
    0x75, 0x01, //   Report Size (1)
    0x95, 0x08, //   Report Count (8)
    0x09, 0xB5, //   Usage (Scan Next Track)       → bit 0
    0x09, 0xB6, //   Usage (Scan Previous Track)   → bit 1
    0x09, 0xCD, //   Usage (Play/Pause)            → bit 2
    0x09, 0xE2, //   Usage (Mute)                  → bit 3
    0x09, 0xE9, //   Usage (Volume Increment)       → bit 4
    0x09, 0xEA, //   Usage (Volume Decrement)       → bit 5
    0x09, 0x6F, //   Usage (Brightness Increment)   → bit 6
    0x09, 0x70, //   Usage (Brightness Decrement)   → bit 7
    0x81, 0x02, //   Input (Data,Var,Abs)
    0xC0, // End Collection
  ];
}
