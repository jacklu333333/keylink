import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:keylink/core/haptics/haptics_coordinator.dart';
import 'package:keylink/core/hid/hid_usage.dart';
import 'package:keylink/core/settings/theme_presets.dart';
import 'package:keylink/input/layouts/builtin_layouts.dart';
import 'package:keylink/transport/fake_transport.dart';
import 'package:keylink/ui/keyboard/keyboard_modifier_state.dart';
import 'package:keylink/ui/keyboard/keyboard_view.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  const haptics = HapticsCoordinator(enabled: false);

  Future<FakeTransport> pumpKeyboard(
    WidgetTester tester, {
    KeyboardMode mode = KeyboardMode.tablet,
  }) async {
    final fake = FakeTransport();
    await tester.pumpWidget(_host(
      KeyboardView(
        layout: BuiltinLayouts.qwertyEn(),
        tokens: ThemePresets.iosStyle(),
        haptics: haptics,
        transport: fake,
        mode: mode,
      ),
    ));
    await tester.pump();
    return fake;
  }

  List<Uint8List> keyboardReports(FakeTransport fake) => <Uint8List>[
        for (final entry in fake.sent)
          if (entry.$1 == 'keyboard') entry.$2,
      ];

  testWidgets('tapping a key sends its positional usage then a release',
      (tester) async {
    final fake = await pumpKeyboard(tester);
    await tester.tap(find.byKey(const ValueKey<String>('q')));
    await tester.pump();
    final reports = keyboardReports(fake);
    expect(reports, isNotEmpty);
    // Press report: modifier 0, keycode byte 1 == q (0x14).
    expect(reports.first[0], 0x00);
    expect(reports.first[1], HidUsage.q);
    // Release report: no keycodes.
    expect(reports.last.sublist(1).every((b) => b == 0), isTrue);
  });

  testWidgets('caps lock is a momentary toggle, not a modifier bit (C-2)',
      (tester) async {
    final fake = await pumpKeyboard(tester);
    await tester.tap(find.byKey(const ValueKey<String>('capsLock')));
    await tester.pump();
    final reports = keyboardReports(fake);
    expect(reports, isNotEmpty);
    // Press report: modifier byte stays 0 (0x39 is NOT a modifier bit) and
    // the keycode carries the caps-lock usage.
    expect(reports.first[0], 0x00);
    expect(reports.first[1], HidUsage.capsLock);
    // The keyboard still works afterwards (held-modifier set not poisoned).
    await tester.tap(find.byKey(const ValueKey<String>('q')));
    await tester.pump();
    final after = keyboardReports(fake);
    expect(after.last[0], 0x00);
  });

  testWidgets('Caps key toggles the shared modifier state', (tester) async {
    final modifiers = KeyboardModifierState();
    await tester.pumpWidget(_host(KeyboardView(
      layout: BuiltinLayouts.qwertyEn(),
      tokens: ThemePresets.iosStyle(),
      haptics: haptics,
      transport: FakeTransport(),
      mode: KeyboardMode.tablet,
      modifierState: modifiers,
    )));
    await tester.tap(find.byKey(const ValueKey<String>('capsLock')));
    await tester.pump();
    expect(modifiers.capsOn, isTrue);
    await tester.tap(find.byKey(const ValueKey<String>('capsLock')));
    await tester.pump();
    expect(modifiers.capsOn, isFalse);
  });

  testWidgets('holding a modifier sets its bit on subsequent key reports',
      (tester) async {
    final fake = await pumpKeyboard(tester);
    // Press and hold left shift.
    final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const ValueKey<String>('lShift'))));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('a')));
    await tester.pump();
    await gesture.up();
    await tester.pump();
    final reports = keyboardReports(fake);
    // While shift is held, the 'a' press report carries the LShift bit (0x02).
    expect(
      reports.any((r) =>
          r[0] == HidUsage.modifierBits[HidUsage.leftShift]! &&
          r[1] == HidUsage.a),
      isTrue,
    );
    // After release, reports carry no modifier bit again.
    expect(reports.last[0] & HidUsage.modifierBits[HidUsage.leftShift]!, 0x00);
  });

  testWidgets('phone mode splits rows around the trackpad strip',
      (tester) async {
    final fake = FakeTransport();
    await tester.pumpWidget(_host(
      KeyboardView(
        layout: BuiltinLayouts.zhuyin(),
        tokens: ThemePresets.iosStyle(),
        haptics: haptics,
        transport: fake,
        mode: KeyboardMode.phone,
        trackpad: const SizedBox.shrink(),
      ),
    ));
    await tester.pump();
    // Phone-mode keys are keyed 'L:<id>' / 'R:<id>' — the zhuyin 'q' position
    // shows the ㄆ label but sends the q usage.
    expect(find.byKey(const ValueKey<String>('L:q')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('R:q')),
        findsNothing); // q is in the left half
    await tester.tap(find.byKey(const ValueKey<String>('L:q')));
    await tester.pump();
    final reports = keyboardReports(fake);
    expect(reports.first[1], HidUsage.q);
  });

  testWidgets('zhuyin layout sends positional usages (target IME composes)',
      (tester) async {
    final fake = FakeTransport();
    await tester.pumpWidget(_host(
      KeyboardView(
        layout: BuiltinLayouts.zhuyin(),
        tokens: ThemePresets.iosStyle(),
        haptics: haptics,
        transport: fake,
        mode: KeyboardMode.tablet,
      ),
    ));
    await tester.pump();
    // The key labeled ㄆ sits at the US-q position → usage q (0x14).
    await tester.tap(find.byKey(const ValueKey<String>('q')));
    await tester.pump();
    expect(keyboardReports(fake).first[1], HidUsage.q);
    // The key labeled ㄅ sits at the US-1 position → usage digit1 (0x1E).
    final beforeSecondTap = keyboardReports(fake).length;
    await tester.tap(find.byKey(const ValueKey<String>('digit1')));
    await tester.pump();
    final reports = keyboardReports(fake);
    // Press report carries the positional usage; the trailing release is zero.
    expect(reports[beforeSecondTap][1], HidUsage.digit1);
    expect(reports.last[1], 0x00);
  });
}
