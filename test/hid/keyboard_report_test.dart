import 'package:flutter_test/flutter_test.dart';
import 'package:keylink/core/hid/hid_usage.dart';
import 'package:keylink/core/hid/keyboard_report.dart';
import 'package:keylink/core/hid/mouse_report.dart';
import 'package:keylink/core/hid/report_descriptor.dart';

void main() {
  group('KeyboardReportEncoder', () {
    test('encodes modifier bits for Ctrl+Alt+Del style combos', () {
      // LCtrl = bit0, LAlt = bit2 → modifier byte 0x05
      final report = KeyboardReportEncoder.encode(
        modifiers: {HidUsage.leftControl, HidUsage.leftAlt},
        keycodes: [HidUsage.deleteForward],
      );
      expect(report.length, 8);
      expect(report[0], 0x05); // LCtrl | LAlt
      expect(report.contains(HidUsage.deleteForward), isTrue);
    });

    test('all eight modifier usages map to the eight modifier bits', () {
      final report = KeyboardReportEncoder.encode(
        modifiers: {
          HidUsage.leftControl,
          HidUsage.leftShift,
          HidUsage.leftAlt,
          HidUsage.leftGui,
          HidUsage.rightControl,
          HidUsage.rightShift,
          HidUsage.rightAlt,
          HidUsage.rightGui,
        },
        keycodes: const [],
      );
      expect(report[0], 0xFF);
    });

    test('empty key list produces an all-zero "no key" report', () {
      final report = KeyboardReportEncoder.encode(modifiers: {}, keycodes: []);
      expect(report.every((b) => b == 0), isTrue);
    });

    test('more than 6 keycodes triggers ErrorRollOver 6KRO behavior', () {
      final report = KeyboardReportEncoder.encode(
        modifiers: {},
        keycodes: List.generate(7, (i) => HidUsage.a + i),
      );
      // First keycode slot is replaced by ErrorRollOver (0x01).
      expect(report[1], HidUsage.errorRollOver);
    });

    test('exactly 6 keycodes fit without ErrorRollOver', () {
      final report = KeyboardReportEncoder.encode(
        modifiers: {},
        keycodes: List.generate(6, (i) => HidUsage.a + i),
      );
      expect(report[1], isNot(HidUsage.errorRollOver));
      expect(report[6], HidUsage.a + 5);
    });
  });

  group('MouseReportEncoder', () {
    test('encodes buttons and deltas as 4 bytes', () {
      final report = MouseReportEncoder.encode(
        buttons: HidUsage.mouseLeft,
        dx: 10,
        dy: -20,
        wheel: 1,
      );
      expect(report.length, 4);
      expect(report[0], HidUsage.mouseLeft);
      expect(report[1], 10);
      expect(report[2], -20 & 0xFF);
      expect(report[3], 1);
    });

    test('clamps large positive and negative deltas to +/-127', () {
      expect(MouseReportEncoder.encode(buttons: 0, dx: 999, dy: 0, wheel: 0)[1],
          127);
      expect(
          MouseReportEncoder.encode(buttons: 0, dx: -999, dy: 0, wheel: 0)[1],
          0x81); // -127 as uint8
      expect(
          MouseReportEncoder.encode(buttons: 0, dx: 0, dy: -1000, wheel: 0)[2],
          0x81);
    });

    test('all buttons combine into the buttons byte', () {
      final report = MouseReportEncoder.encode(
        buttons:
            HidUsage.mouseLeft | HidUsage.mouseRight | HidUsage.mouseMiddle,
        dx: 0,
        dy: 0,
        wheel: 0,
      );
      expect(report[0], 0x07);
    });
  });

  group('ReportDescriptor', () {
    test('keyboard+mouse+consumer descriptor is non-empty and well-formed', () {
      final descriptor = ReportDescriptor.keyboardMouseConsumer();
      expect(descriptor.length, greaterThan(64));
      // Contains the Generic Desktop usage page (0x05, 0x01) for keyboard/mouse.
      expect(descriptor.contains(0x05), isTrue);
      // Contains the Keyboard usage page (0x07).
      expect(descriptor.contains(HidUsage.keyboardUsagePage), isTrue);
      // Contains the Consumer usage page (0x0C).
      expect(descriptor.contains(HidUsage.consumerUsagePage), isTrue);
      // Ends with End Collection collections (0xC0 appears).
      expect(descriptor.contains(0xC0), isTrue);
    });
  });
}
