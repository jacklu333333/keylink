import 'dart:async';

import 'package:flutter/services.dart';

import 'hid_transport.dart';

/// Real Bluetooth transport backed by platform channels.
///
/// - Android: `HidPlugin.kt` using `BluetoothHidDevice` (API 28+).
/// - iOS: `HidPeripheral.swift` using `CBPeripheralManager` with the full
///   128-bit HID-over-GATT UUID form (the 16-bit short form is blocked by
///   Apple; see spec §5.4).
class ChannelTransport implements HidTransport {
  ChannelTransport({
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
  })  : _method = methodChannel ?? const MethodChannel(HidChannels.method),
        _event = eventChannel ?? const EventChannel(HidChannels.event);

  final MethodChannel _method;
  final EventChannel _event;

  StreamSubscription<dynamic>? _stateSub;
  final StreamController<ConnState> _states =
      StreamController<ConnState>.broadcast();
  final StreamController<List<int>> _led =
      StreamController<List<int>>.broadcast();

  @override
  Stream<ConnState> get states => _states.stream;

  @override
  Stream<List<int>> get ledReports => _led.stream;

  @override
  Future<CapabilityStatus> probe() async {
    try {
      final result = await _method.invokeMethod<int>(HidChannels.mProbe);
      switch (result) {
        case 0:
          return CapabilityStatus.supported;
        case 1:
          return CapabilityStatus.unsupportedHardware;
        case 2:
          return CapabilityStatus.permissionDenied;
        default:
          return CapabilityStatus.unknown;
      }
    } on MissingPluginException {
      // Desktop/test platform without the native module.
      return CapabilityStatus.unknown;
    } on PlatformException catch (e) {
      if (e.code == 'permission_denied') {
        return CapabilityStatus.permissionDenied;
      }
      if (e.code == 'unsupported') return CapabilityStatus.unsupportedHardware;
      return CapabilityStatus.unknown;
    }
  }

  @override
  Future<void> connect(String deviceId) async {
    _stateSub ??= _event.receiveBroadcastStream().listen(
          _onEvent,
          onError: _onError,
        );
    await _method.invokeMethod<void>(
        HidChannels.mConnect, <String, Object>{'deviceId': deviceId});
  }

  @override
  Future<void> disconnect() async {
    await _method.invokeMethod<void>(HidChannels.mDisconnect);
  }

  @override
  Future<bool> sendKeyboard(Uint8List report) =>
      _send(HidChannels.mSendKeyboard, report);

  @override
  Future<bool> sendMouse(Uint8List report) =>
      _send(HidChannels.mSendMouse, report);

  @override
  Future<bool> sendConsumer(Uint8List report) =>
      _send(HidChannels.mSendConsumer, report);

  @override
  Future<List<PairedHost>> pairedHosts() async {
    try {
      final result =
          await _method.invokeMethod<List<Object?>>(HidChannels.mPairedDevices);
      if (result == null) return const <PairedHost>[];
      return result
          .whereType<Map<dynamic, dynamic>>()
          .map((m) => PairedHost(
                address: (m['address'] as String?) ?? '',
                name: (m['name'] as String?) ?? '',
              ))
          .toList();
    } on PlatformException {
      return const <PairedHost>[];
    }
  }

  @override
  Future<bool> makeDiscoverable() async {
    try {
      return await _method.invokeMethod<bool>(HidChannels.mMakeDiscoverable) ??
          false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      return await _method.invokeMethod<bool>(HidChannels.mRequestPermission) ??
          false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> _send(String method, Uint8List report) async {
    try {
      final ok = await _method.invokeMethod<bool>(method, report);
      return ok ?? false;
    } on PlatformException {
      return false;
    }
  }

  void _onEvent(dynamic event) {
    // Review M-3: platform events can arrive after dispose(); adding to a
    // closed controller throws StateError.
    if (_states.isClosed || _led.isClosed) return;
    if (event is Map) {
      final type = event['type'];
      if (type == 'state' && event['state'] is int) {
        const values = ConnState.values;
        final index = event['state'] as int;
        if (index >= 0 && index < values.length) {
          _states.add(values[index]);
        }
      } else if (type == 'led' && event['data'] is Uint8List) {
        _led.add(event['data'] as Uint8List);
      }
    }
  }

  void _onError(Object error) {
    if (!_states.isClosed) {
      _states.add(ConnState.error);
    }
  }

  @override
  Future<void> dispose() async {
    await _stateSub?.cancel();
    _stateSub = null;
    await _states.close();
    await _led.close();
  }
}
