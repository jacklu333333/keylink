import 'dart:typed_data';

/// Result of probing whether this device can act as a Bluetooth HID device.
enum CapabilityStatus {
  /// The platform exposes the HID device role (Android 9+ with a ROM that
  /// keeps `BluetoothProfile.HID_DEVICE`; iOS 15+ via CBPeripheralManager).
  supported,

  /// Hardware/ROM lacks the HID device role. The UI must show the
  /// "not supported" screen with guidance — never crash or hang.
  unsupportedHardware,

  /// The capability exists but the user has not granted Bluetooth
  /// permissions (Android 12+ `BLUETOOTH_CONNECT`/`BLUETOOTH_SCAN`).
  permissionDenied,

  /// Probe has not run yet, or the platform is unknown (e.g. desktop tests).
  unknown,
}

/// Connection lifecycle states reported by a [HidTransport].
enum ConnState { disconnected, connecting, connected, error }

/// Transport abstraction for sending HID reports to a paired host.
///
/// Implementations: [ChannelTransport] (real Bluetooth via platform channels)
/// and `FakeTransport` (tests). A future Wi-Fi transport plugs in here
/// without UI changes (spec §5.1).
abstract class HidTransport {
  /// Probes whether this device can act as a Bluetooth HID device.
  Future<CapabilityStatus> probe();

  /// Connects to an already-paired host [deviceId] (Android MAC address or
  /// iOS UUID as reported by the platform's pairing UI).
  Future<void> connect(String deviceId);

  /// Disconnects from the current host.
  Future<void> disconnect();

  /// Connection lifecycle stream.
  Stream<ConnState> get states;

  /// Sends an 8-byte keyboard report (see `KeyboardReportEncoder`).
  Future<bool> sendKeyboard(Uint8List report);

  /// Sends a 4-byte mouse report (see `MouseReportEncoder`).
  Future<bool> sendMouse(Uint8List report);

  /// Sends a 1-byte consumer/media report (see `ConsumerReportEncoder`).
  Future<bool> sendConsumer(Uint8List report);

  /// Output reports from the host (keyboard LED state: num/caps/scroll).
  Stream<List<int>> get ledReports;

  /// Releases platform resources.
  Future<void> dispose();
}

/// Channel names shared with the native modules (Android Kotlin / iOS Swift).
class HidChannels {
  const HidChannels._();

  static const String method = 'tw.keylink/hid';
  static const String event = 'tw.keylink/hid/status';

  // MethodChannel method names.
  static const String mProbe = 'probe';
  static const String mConnect = 'connect';
  static const String mDisconnect = 'disconnect';
  static const String mSendKeyboard = 'sendKeyboard';
  static const String mSendMouse = 'sendMouse';
  static const String mSendConsumer = 'sendConsumer';
}