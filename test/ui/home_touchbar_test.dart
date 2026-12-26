import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keylink/app.dart';
import 'package:keylink/core/settings/settings_repository.dart';
import 'package:keylink/transport/fake_transport.dart';
import 'package:keylink/transport/hid_transport.dart';

void main() {
  testWidgets('touch bar present on home; play/pause sends press then release',
      (tester) async {
    final transport = FakeTransport(probeResult: CapabilityStatus.supported);
    await tester.pumpWidget(KeyLinkApp(transport: transport));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey<String>('touchbar.layout')), findsOneWidget);
    // Media keys are inert while disconnected (Task 3 behavior) — connect first.
    await transport.connect('AA:BB:CC');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('touchbar.playPause')));
    await tester.pump();
    final consumer = transport.sent
        .where((e) => e.$1 == 'consumer')
        .map((e) => e.$2)
        .toList();
    expect(consumer, <Uint8List>[
      Uint8List.fromList(<int>[1 << 2]), // play/pause bit
      Uint8List.fromList(<int>[0]), // release
    ]);
  });

  testWidgets('rapid taps keep press/release parity (Review Focus #4)',
      (tester) async {
    final transport = FakeTransport(probeResult: CapabilityStatus.supported);
    await tester.pumpWidget(KeyLinkApp(transport: transport));
    await tester.pumpAndSettle();
    // Media keys are inert while disconnected (Task 3 behavior) — connect first.
    await transport.connect('AA:BB:CC');
    await tester.pumpAndSettle();
    final playPause = find.byKey(const ValueKey<String>('touchbar.playPause'));
    for (var i = 0; i < 3; i++) {
      await tester.tap(playPause);
      await tester.pump();
    }
    final consumer = transport.sent
        .where((e) => e.$1 == 'consumer')
        .map((e) => e.$2)
        .toList();
    final expected = <Uint8List>[];
    for (var i = 0; i < 3; i++) {
      expected.add(Uint8List.fromList(<int>[1 << 2])); // press
      expected.add(Uint8List.fromList(<int>[0])); // release
    }
    expect(consumer, expected);
  });

  testWidgets('paired host connect persists lastDeviceId (android default)',
      (tester) async {
    final transport = FakeTransport(probeResult: CapabilityStatus.supported);
    transport.bondedHosts = <PairedHost>[
      const PairedHost(address: 'AA:BB:CC', name: 'MyTV')
    ];
    final settings = InMemorySettingsRepository();
    await tester
        .pumpWidget(KeyLinkApp(transport: transport, settings: settings));
    await tester.pumpAndSettle();
    await tester.tap(find.text('MyTV'));
    await tester.pumpAndSettle();
    expect(settings.lastDeviceId, 'AA:BB:CC');
    expect(transport.connects, <String>['AA:BB:CC']);
  });

  testWidgets(
      'reconnect button: hidden on android w/o memory, shown w/ memory; '
      'iOS always', (tester) async {
    // One transport + one settings repo for the whole test: KeyLinkApp state
    // survives pumpWidget, and its transport/settings fields are initialized
    // once (late final), so every scenario must share them.
    final transport = FakeTransport(probeResult: CapabilityStatus.supported);
    final settings = InMemorySettingsRepository();

    // android（測試預設平台）：初始 disconnected、無記憶 → 隐藏（Review Focus #3）
    await tester
        .pumpWidget(KeyLinkApp(transport: transport, settings: settings));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey<String>('touchbar.reconnect')), findsNothing);

    // 有記憶＋disconnected → 顯示；tap → transport.connect(lastDeviceId)
    await settings.setLastDeviceId('AA:BB:CC');
    await tester
        .pumpWidget(KeyLinkApp(transport: transport, settings: settings));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('touchbar.reconnect')),
        findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('touchbar.reconnect')));
    await tester.pumpAndSettle();
    expect(transport.connects, <String>['AA:BB:CC']);

    // iOS：無記憶也顯示；tap → makeDiscoverable（transport.discoverable == true）
    await transport.disconnect();
    await settings.clear();
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await tester
        .pumpWidget(KeyLinkApp(transport: transport, settings: settings));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('touchbar.reconnect')),
        findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('touchbar.reconnect')));
    await tester.pumpAndSettle();
    expect(transport.discoverable, isTrue);
  });
}
