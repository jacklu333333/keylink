import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:keylink/transport/fake_transport.dart';
import 'package:keylink/transport/hid_transport.dart';

void main() {
  group('FakeTransport', () {
    test('records sent reports in order with kind tags', () async {
      final t = FakeTransport();
      await t.sendKeyboard(Uint8List.fromList(<int>[1, 2, 3]));
      await t.sendMouse(Uint8List.fromList(<int>[4, 5]));
      await t.sendConsumer(Uint8List.fromList(<int>[6]));
      expect(t.sent.map((e) => e.$1).toList(),
          <String>['keyboard', 'mouse', 'consumer']);
      expect(t.sent.map((e) => e.$2.length).toList(), <int>[3, 2, 1]);
    });

    test('probe returns the configured capability result', () async {
      expect(await FakeTransport().probe(), CapabilityStatus.supported);
      expect(
        await FakeTransport(probeResult: CapabilityStatus.unsupportedHardware)
            .probe(),
        CapabilityStatus.unsupportedHardware,
      );
      expect(
        await FakeTransport(probeResult: CapabilityStatus.permissionDenied)
            .probe(),
        CapabilityStatus.permissionDenied,
      );
    });

    test('connect/disconnect drive the states stream and track device id',
        () async {
      final t = FakeTransport();
      final seen = <ConnState>[];
      final sub = t.states.listen(seen.add);
      await t.connect('AA:BB:CC:DD:EE:FF');
      expect(t.connectedDeviceId, 'AA:BB:CC:DD:EE:FF');
      await t.disconnect();
      expect(t.connectedDeviceId, isNull);
      // Stream events are delivered asynchronously; flush the microtask queue.
      await pumpEventQueue();
      await sub.cancel();
      expect(seen, <ConnState>[
        ConnState.connecting,
        ConnState.connected,
        ConnState.disconnected
      ]);
    });

    test('failSends makes sends return false and records nothing', () async {
      final t = FakeTransport()..failSends = true;
      final ok = await t.sendKeyboard(Uint8List.fromList(<int>[0]));
      expect(ok, isFalse);
      expect(t.sent, isEmpty);
    });

    test('LED output reports flow through the stream', () async {
      final t = FakeTransport();
      final received = <List<int>>[];
      final sub = t.ledReports.listen(received.add);
      t.emitLed(<int>[0x01]);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(received, <List<int>>[
        <int>[0x01],
      ]);
    });
  });

  group('HidChannels', () {
    test('channel names match the contract with native modules', () {
      expect(HidChannels.method, 'tw.keylink/hid');
      expect(HidChannels.event, 'tw.keylink/hid/status');
      expect(HidChannels.mProbe, 'probe');
      expect(HidChannels.mConnect, 'connect');
      expect(HidChannels.mDisconnect, 'disconnect');
      expect(HidChannels.mSendKeyboard, 'sendKeyboard');
      expect(HidChannels.mSendMouse, 'sendMouse');
      expect(HidChannels.mSendConsumer, 'sendConsumer');
    });
  });
}
