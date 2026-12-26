import 'package:flutter_test/flutter_test.dart';
import 'package:keylink/core/haptics/haptics_coordinator.dart';
import 'package:keylink/core/hid/hid_usage.dart';
import 'package:keylink/core/settings/theme_presets.dart';
import 'package:keylink/transport/hid_transport.dart';
import 'package:keylink/ui/keyboard/keyboard_modifier_state.dart';
import 'package:keylink/ui/keyboard/keyboard_view.dart';
import 'package:keylink/ui/keyboard/touch_bar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

TouchBar _bar(
        {KeyboardMode mode = KeyboardMode.tablet,
        ConnState conn = ConnState.connected,
        bool canReconnect = false,
        required KeyboardModifierState mods,
        void Function(int, bool)? onConsumer,
        VoidCallback? onCycleLayout,
        VoidCallback? onReconnect}) =>
    TouchBar(
      tokens: ThemePresets.iosStyle(),
      mode: mode,
      connState: conn,
      canReconnect: canReconnect,
      modifierState: mods,
      haptics: const HapticsCoordinator(enabled: false),
      layoutLabel: '注音',
      reconnectLabel: 'Reconnect',
      onCycleLayout: onCycleLayout ?? () {},
      onReconnect: onReconnect ?? () {},
      onConsumer: onConsumer ?? (_, __) {},
    );

void main() {
  testWidgets('tablet shows media keys; phone mode does not', (tester) async {
    await tester.pumpWidget(_host(
        SizedBox(width: 800, child: _bar(mods: KeyboardModifierState()))));
    expect(find.byKey(const ValueKey<String>('touchbar.playPause')),
        findsOneWidget);
    await tester.pumpWidget(_host(SizedBox(
        width: 360,
        child: _bar(mode: KeyboardMode.phone, mods: KeyboardModifierState()))));
    expect(
        find.byKey(const ValueKey<String>('touchbar.playPause')), findsNothing);
    expect(tester.takeException(), isNull); // Review Focus #1：窄銀幕不溢出
  });

  testWidgets('drag-off a media key fires down then up (cancel)',
      (tester) async {
    final calls = <(int, bool)>[];
    await tester.pumpWidget(_host(SizedBox(
        width: 800,
        child: _bar(
            mods: KeyboardModifierState(),
            onConsumer: (u, d) => calls.add((u, d))))));
    final g = await tester.startGesture(tester
        .getCenter(find.byKey(const ValueKey<String>('touchbar.playPause'))));
    await g.moveBy(const Offset(300, 0));
    await g.up();
    expect(calls, <(int, bool)>[
      (HidUsage.consumerPlayPause, true),
      (HidUsage.consumerPlayPause, false)
    ]);
  });

  testWidgets('modifier badges appear from state', (tester) async {
    final mods = KeyboardModifierState();
    await tester
        .pumpWidget(_host(SizedBox(width: 800, child: _bar(mods: mods))));
    expect(find.byKey(const ValueKey<String>('touchbar.shift')), findsNothing);
    mods.modifierDown(HidUsage.leftShift);
    await tester.pump();
    expect(
        find.byKey(const ValueKey<String>('touchbar.shift')), findsOneWidget);
    mods.modifierUp(HidUsage.leftShift);
    await tester.pump();
    expect(find.byKey(const ValueKey<String>('touchbar.shift')), findsNothing);
  });

  testWidgets('disconnected: media disabled, reconnect per canReconnect',
      (tester) async {
    await tester.pumpWidget(_host(SizedBox(
        width: 800,
        child: _bar(
            conn: ConnState.disconnected,
            canReconnect: false,
            mods: KeyboardModifierState()))));
    expect(
        find.byKey(const ValueKey<String>('touchbar.reconnect')), findsNothing);
    // 媒體鍵存在但禁用（點擊不產生回調）
    await tester.tap(find.byKey(const ValueKey<String>('touchbar.playPause')));
    await tester.pump(); // 無 exception、無回調（由呼叫計數斷言）
    await tester.pumpWidget(_host(SizedBox(
        width: 800,
        child: _bar(
            conn: ConnState.disconnected,
            canReconnect: true,
            mods: KeyboardModifierState()))));
    expect(find.byKey(const ValueKey<String>('touchbar.reconnect')),
        findsOneWidget);
  });

  testWidgets('layout key cycles layouts, even while disconnected',
      (tester) async {
    int cycles = 0;
    await tester.pumpWidget(_host(SizedBox(
        width: 800,
        child: _bar(
            conn: ConnState.disconnected,
            mods: KeyboardModifierState(),
            onCycleLayout: () => cycles++))));
    await tester.tap(find.byKey(const ValueKey<String>('touchbar.layout')));
    await tester.pump();
    expect(cycles, 1);
  });

  testWidgets('reconnect key fires onReconnect when offered', (tester) async {
    int reconnects = 0;
    await tester.pumpWidget(_host(SizedBox(
        width: 800,
        child: _bar(
            conn: ConnState.disconnected,
            canReconnect: true,
            mods: KeyboardModifierState(),
            onReconnect: () => reconnects++))));
    await tester.tap(find.byKey(const ValueKey<String>('touchbar.reconnect')));
    await tester.pump();
    expect(reconnects, 1);
  });

  testWidgets('disconnected media keys produce no consumer callbacks',
      (tester) async {
    final calls = <(int, bool)>[];
    await tester.pumpWidget(_host(SizedBox(
        width: 800,
        child: _bar(
            conn: ConnState.disconnected,
            mods: KeyboardModifierState(),
            onConsumer: (u, d) => calls.add((u, d))))));
    await tester.tap(find.byKey(const ValueKey<String>('touchbar.playPause')));
    await tester.tap(find.byKey(const ValueKey<String>('touchbar.volUp')));
    await tester.pump();
    expect(calls, isEmpty);
  });

  testWidgets('play/pause icon flips with press (optimistic)', (tester) async {
    await tester.pumpWidget(_host(
        SizedBox(width: 800, child: _bar(mods: KeyboardModifierState()))));
    IconData? currentIcon() => tester
        .widget<Icon>(find
            .descendant(
              of: find.byKey(const ValueKey<String>('touchbar.playPause')),
              matching: find.byType(Icon),
            )
            .first)
        .icon;
    expect(currentIcon(), LucideIcons.play);
    await tester.tap(find.byKey(const ValueKey<String>('touchbar.playPause')));
    await tester.pump();
    expect(currentIcon(), LucideIcons.pause);
    await tester.tap(find.byKey(const ValueKey<String>('touchbar.playPause')));
    await tester.pump();
    expect(currentIcon(), LucideIcons.play);
  });
}
