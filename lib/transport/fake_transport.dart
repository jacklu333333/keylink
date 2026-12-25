import 'dart:async';
import 'dart:typed_data';

import 'hid_transport.dart';

/// In-memory [HidTransport] for widget/unit tests.
///
/// Records every sent report and lets tests drive [probe] results and
/// connection state.
class FakeTransport implements HidTransport {
  FakeTransport({this.probeResult = CapabilityStatus.supported});

  CapabilityStatus probeResult;

  /// All reports sent through this transport, in order, tagged by kind.
  final List<(String kind, Uint8List data)> sent = <(String, Uint8List)>[];

  final StreamController<ConnState> _states =
      StreamController<ConnState>.broadcast();
  final StreamController<List<int>> _led =
      StreamController<List<int>>.broadcast();

  /// Connected host id, or null when disconnected.
  String? connectedDeviceId;
  bool failSends = false;

  @override
  Stream<ConnState> get states => _states.stream;

  @override
  Stream<List<int>> get ledReports => _led.stream;

  @override
  Future<CapabilityStatus> probe() async => probeResult;

  @override
  Future<void> connect(String deviceId) async {
    connectedDeviceId = deviceId;
    _states.add(ConnState.connecting);
    _states.add(ConnState.connected);
  }

  @override
  Future<void> disconnect() async {
    connectedDeviceId = null;
    _states.add(ConnState.disconnected);
  }

  @override
  Future<bool> sendKeyboard(Uint8List report) =>
      _record('keyboard', report);

  @override
  Future<bool> sendMouse(Uint8List report) => _record('mouse', report);

  @override
  Future<bool> sendConsumer(Uint8List report) => _record('consumer', report);

  Future<bool> _record(String kind, Uint8List data) async {
    if (failSends) return false;
    sent.add((kind, Uint8List.fromList(data)));
    return true;
  }

  /// Pushes a synthetic LED output report (tests only).
  void emitLed(List<int> data) => _led.add(data);

  @override
  Future<void> dispose() async {
    await _states.close();
    await _led.close();
  }
}