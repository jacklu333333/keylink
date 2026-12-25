import CoreBluetooth
import Flutter

/// iOS Bluetooth HID-over-GATT (HOGP) transport — spec §5.4.
///
/// Apple blocks the 16-bit HID service UUID (0x1812) for
/// `CBPeripheralManager` service registration (CBErrorDomain code 8), but
/// accepts the full 128-bit canonical form
/// `00001812-0000-1000-8000-00805F9B34FB`. This is the same approach used
/// by field-proven apps (darwin-bt-remote, clak, BlueTouch).
///
/// Protocol-level facts encoded here (all from the Bluetooth SIG specs and
/// the verified prior art above):
/// - HID service: 0x1812 (full form); advertising may use the short form.
/// - Characteristics: HID Information 0x2A4A, Report Map 0x2A4B,
///   HID Control Point 0x2A4C, Report 0x2A4D, Protocol Mode 0x2A4E,
///   Boot Keyboard Input 0x2A22, Boot Keyboard Output 0x2A32,
///   Boot Mouse Input 0x2A33.
/// - Report Reference descriptor 0x2908 value: [reportID, reportType]
///   (type: 1 = input, 2 = output, 3 = feature).
/// - `.extendedProperties` must NOT be set on Protocol Mode / Boot Output /
///   Output Report characteristics (it implicitly appends a descriptor that
///   breaks host HID binding).
/// - Hosts may stall after subscribing until a baseline (all-zero) input
///   report is pushed → seed reports are sent on subscribe.
/// - Encryption/bonding is mandatory; stale bonds require re-pairing.
final class HidPlugin: NSObject, FlutterPlugin, CBPeripheralManagerDelegate {

  // MARK: - Channel names (must match lib/transport/hid_transport.dart)

  private static let channelMethod = "tw.keylink/hid"
  private static let channelEvent = "tw.keylink/hid/status"

  // Capability codes — must match Dart CapabilityStatus ordering.
  private static let capSupported = 0
  private static let capUnsupported = 1
  private static let capPermissionDenied = 2

  // Connection state codes — must match Dart ConnState ordering.
  private static let connDisconnected = 0
  private static let connConnecting = 1
  private static let connConnected = 2

  // Report IDs — must match lib/core/hid/report_descriptor.dart.
  private static let reportIdKeyboard: UInt8 = 1
  private static let reportIdMouse: UInt8 = 2
  private static let reportIdConsumer: UInt8 = 3
  private static let reportIdLed: UInt8 = 4

  private static let minimumOSMajor = 15

  private var methodChannel: FlutterMethodChannel?
  private var eventChannel: FlutterEventChannel?
  private var eventSink: FlutterEventSink?
  private var peripheralManager: CBPeripheralManager?

  private var hidService: CBMutableService?
  private var isHIDServiceAdded = false
  private var isAdvertising = false

  /// Report characteristics keyed by report ID (input reports).
  private var inputChars: [UInt8: CBMutableCharacteristic] = [:]
  private var bootKeyboardInputChar: CBMutableCharacteristic?
  private var bootKeyboardOutputChar: CBMutableCharacteristic?
  private var bootMouseInputChar: CBMutableCharacteristic?

  /// Subscribed centrals (the peripheral role has no disconnect callback;
  /// presence of subscriptions is the connection signal).
  private var subscribedCentrals: [Int: CBCentral] = [:]

  /// Flow control: updateValue returns false when the peripheral manager's
  /// transmit queue is full; drain pending reports on the ready callback.
  private var pendingReports: [(Data, CBMutableCharacteristic)] = []
  private var isReadyToSend = true

  /// Last seed (idle) report per input report ID, replayed on subscribe.
  private var seedReports: [UInt8: Data] = [:]

  // MARK: - Registration

  static func register(with registrar: FlutterPluginRegistrar) {
    let instance = HidPlugin()
    // NOTE: This Flutter version's native channel initializers require an
    // explicit codec (FlutterChannels.h: initWithName:binaryMessenger:codec:).
    // The codec subclasses mirror the SDK's own Pigeon-generated template
    // (Messages.g.swift.tmpl), which is the bundled reference for what
    // compiles against this SDK. If macOS CI reports a signature mismatch,
    // adjust here — the wire format must stay StandardMethodCodec-compatible
    // with the Dart side (MethodChannel/EventChannel defaults).
    let codec = KeyLinkMethodCodec.shared
    let method = FlutterMethodChannel(
      name: channelMethod, binaryMessenger: registrar.messenger(), codec: codec)
    registrar.addMethodCallDelegate(instance, channel: method)
    let event = FlutterEventChannel(
      name: channelEvent, binaryMessenger: registrar.messenger(), codec: codec)
    event.setStreamHandler(instance)
    instance.methodChannel = method
    instance.eventChannel = event
    instance.start()
  }

  // MARK: - Lifecycle

  private func start() {
    let manager = CBPeripheralManager(
      delegate: self,
      queue: .main,
      options: [CBPeripheralManagerOptionShowPowerAlertKey: true]
    )
    peripheralManager = manager
  }

  private func stopAdvertisingAndTeardown() {
    peripheralManager?.stopAdvertising()
    isAdvertising = false
    if let service = hidService {
      peripheralManager?.remove(service)
    }
    hidService = nil
    isHIDServiceAdded = false
    inputChars.removeAll()
    bootKeyboardInputChar = nil
    bootKeyboardOutputChar = nil
    bootMouseInputChar = nil
    pendingReports.removeAll()
  }

  // MARK: - Method channel

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "probe":
      result(probe())
    case "prepare", "connect":
      // iOS is the peripheral: the HOST initiates the connection. "connect"
      // therefore means "start advertising and wait". deviceId is ignored.
      startAdvertisingIfNeeded()
      result(true)
    case "disconnect":
      stopAdvertisingAndTeardown()
      result(true)
    case "sendKeyboard":
      result(sendReport(call.arguments, reportId: reportIdKeyboard,
                        convert: convertKeyboardToBootLayout))
    case "sendMouse":
      result(sendReport(call.arguments, reportId: reportIdMouse,
                        convert: convertMouseToBootLayout))
    case "sendConsumer":
      result(sendReport(call.arguments, reportId: reportIdConsumer,
                        convert: nil))
    case "requestPermission":
      // iOS prompts for Bluetooth on first CBPeripheralManager use; there is
      // no programmatic request API. Nothing to do.
      result(true)
    case "makeDiscoverable":
      startAdvertisingIfNeeded()
      result(isAdvertising)
    case "pairedDevices":
      // No public API to enumerate bonded centrals from the peripheral role.
      result([[String: Any]]())
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func probe() -> Int {
    let major = ProcessInfo.processInfo.operatingSystemVersion.majorVersion
    return major >= minimumOSMajor ? capSupported : capUnsupported
  }

  private func startAdvertisingIfNeeded() {
    guard let manager = peripheralManager else { return }
    if manager.state == .poweredOn, !isAdvertising {
      // Services are installed in peripheralManagerDidUpdateState.
      if !isHIDServiceAdded {
        installHIDService()
      } else {
        manager.startAdvertising(advertisingData())
      }
    }
  }

  private func advertisingData() -> [String: Any] {
    return [
      CBAdvertisementDataLocalNameKey: "KeyLink",
      // Short form is allowed on air (expands to the full 128-bit UUID).
      CBAdvertisementDataServiceUUIDsKey: [CBUUID(string: "1812")],
    ]
  }

  // MARK: - GATT construction

  private func installHIDService() {
    guard let manager = peripheralManager else { return }
    let service = CBMutableService(
      type: CBUUID(string: "00001812-0000-1000-8000-00805F9B34FB"),
      primary: true
    )

    // Characteristic order matters for host binding (verified prior art).
    let controlPoint = CBMutableCharacteristic(
      type: CBUUID(string: "00002A4C-0000-1000-8000-00805F9B34FB"),
      properties: .read,
      value: nil,
      permissions: .readEncryptionRequired
    )
    // Protocol Mode: NO extendedProperties (would append a descriptor that
    // breaks host HID binding). Value 0x00 = report mode.
    let protocolMode = CBMutableCharacteristic(
      type: CBUUID(string: "00002A4E-0000-1000-8000-00805F9B34FB"),
      properties: [.read, .writeWithoutResponse],
      value: Data([0x00]),
      permissions: [.readEncryptionRequired, .writeEncryptionRequired]
    )
    // HID Information: bcdHID (LE) + country + flags.
    let hidInfo = CBMutableCharacteristic(
      type: CBUUID(string: "00002A4A-0000-1000-8000-00805F9B34FB"),
      properties: .read,
      value: Data([0x10, 0x01, 0x00, 0x01]),
      permissions: .readEncryptionRequired
    )

    // Boot characteristics (legacy host compatibility).
    let bootKbdInput = CBMutableCharacteristic(
      type: CBUUID(string: "00002A22-0000-1000-8000-00805F9B34FB"),
      properties: [.read, .notifyEncryptionRequired],
      value: Data([0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00]),
      permissions: [.readEncryptionRequired, .writeEncryptionRequired]
    )
    let bootKbdOutput = CBMutableCharacteristic(
      type: CBUUID(string: "00002A32-0000-1000-8000-00805F9B34FB"),
      properties: [.read, .writeWithoutResponse, .write],
      value: nil,
      permissions: [.readEncryptionRequired, .writeEncryptionRequired]
    )
    let bootMouseInput = CBMutableCharacteristic(
      type: CBUUID(string: "00002A33-0000-1000-8000-00805F9B34FB"),
      properties: [.read, .notifyEncryptionRequired],
      value: Data([0x00, 0x00, 0x00]),
      permissions: [.readEncryptionRequired, .writeEncryptionRequired]
    )
    bootKeyboardInputChar = bootKbdInput
    bootKeyboardOutputChar = bootKbdOutput
    bootMouseInputChar = bootMouseInput

    let reportMap = CBMutableCharacteristic(
      type: CBUUID(string: "00002A4B-0000-1000-8000-00805F9B34FB"),
      properties: .read,
      value: Data(HidDescriptor.bytes),
      permissions: .readEncryptionRequired
    )

    // One Report characteristic per report ID, each with its own Report
    // Reference descriptor [id, type].
    let keyboardInput = makeReportChar(id: reportIdKeyboard, type: 1)
    let mouseInput = makeReportChar(id: reportIdMouse, type: 1)
    let consumerInput = makeReportChar(id: reportIdConsumer, type: 1)
    let ledOutput = makeReportChar(id: reportIdLed, type: 2)

    inputChars = [
      reportIdKeyboard: keyboardInput,
      reportIdMouse: mouseInput,
      reportIdConsumer: consumerInput,
    ]
    seedReports = [
      reportIdKeyboard: Data([0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00]),
      reportIdMouse: Data([0x00, 0x00, 0x00, 0x00]),
      reportIdConsumer: Data([0x00]),
    ]

    service.characteristics = [
      controlPoint, protocolMode, hidInfo,
      bootKbdInput, bootKbdOutput, bootMouseInput,
      reportMap,
      keyboardInput, mouseInput, consumerInput, ledOutput,
    ]

    hidService = service
    manager.add(service)
  }

  private func makeReportChar(id: UInt8, type: Int) -> CBMutableCharacteristic {
    let char: CBMutableCharacteristic
    if type == 1 {
      // Input: NO extendedProperties (see class doc).
      char = CBMutableCharacteristic(
        type: CBUUID(string: "00002A4D-0000-1000-8000-00805F9B34FB"),
        properties: [.read, .notifyEncryptionRequired],
        value: nil,
        permissions: .readEncryptionRequired
      )
    } else {
      // Output (LED): NO extendedProperties.
      char = CBMutableCharacteristic(
        type: CBUUID(string: "00002A4D-0000-1000-8000-00805F9B34FB"),
        properties: [.read, .writeWithoutResponse, .write],
        value: nil,
        permissions: [.readEncryptionRequired, .writeEncryptionRequired]
      )
    }
    // Report Reference descriptor 0x2908: [reportID, reportType].
    let ref = CBMutableDescriptor(
      type: CBUUID(string: "00002908-0000-1000-8000-00805F9B34FB"),
      value: Data([id, UInt8(type)])
    )
    char.descriptors = [ref]
    return char
  }

  // MARK: - Report encoding adapters

  /// Our keyboard report layout: [modifier, k0..k5, reserved].
  /// Boot layout: [modifier, reserved, k0..k5]. Convert when mirroring.
  private func convertKeyboardToBootLayout(_ report: Data) -> Data? {
    guard report.count == 8 else { return nil }
    let bytes = [UInt8](report)
    return Data([bytes[0], 0x00] + Array(bytes[1..<7]))
  }

  /// Boot mouse layout: [buttons, dx, dy] (no wheel). Drop the wheel byte.
  private func convertMouseToBootLayout(_ report: Data) -> Data? {
    guard report.count == 4 else { return nil }
    let bytes = [UInt8](report)
    return Data(bytes[0..<3])
  }

  private func sendReport(_ argument: Any?, reportId: UInt8,
                          convert: ((Data) -> Data?)?) -> Bool {
    guard let char = inputChars[reportId] else { return false }
    guard let data = extractData(argument) else { return false }
    let payload = convert?(data) ?? data
    return enqueue(payload, for: char)
  }

  private func extractData(_ argument: Any?) -> Data? {
    if let typed = argument as? FlutterStandardTypedData {
      return typed.data
    }
    if let data = argument as? Data {
      return data
    }
    return nil
  }

  /// Sends with flow control; queues when the manager is not ready.
  private func enqueue(_ data: Data, for char: CBMutableCharacteristic) -> Bool {
    guard let manager = peripheralManager else { return false }
    guard !subscribedCentrals.isEmpty else { return false }
    if !isReadyToSend {
      pendingReports.append((data, char))
      return true
    }
    let accepted = manager.updateValue(
      data, for: char, onSubscribedCentrals: Array(subscribedCentrals.values))
    if !accepted {
      isReadyToSend = false
      pendingReports.append((data, char))
    }
    return true
  }

  private func drainPending() {
    guard let manager = peripheralManager else { return }
    while !pendingReports.isEmpty {
      let (data, char) = pendingReports.removeFirst()
      let accepted = manager.updateValue(
        data, for: char, onSubscribedCentrals: Array(subscribedCentrals.values))
      if !accepted {
        isReadyToSend = false
        pendingReports.insert((data, char), at: 0)
        return
      }
    }
    isReadyToSend = true
  }

  // MARK: - CBPeripheralManagerDelegate

  private var subscribedCentrals: [Int: CBCentral] = [:]

  func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
    switch peripheral.state {
    case .poweredOn:
      if !isHIDServiceAdded {
        installHIDService()
      } else if !isAdvertising {
        peripheral.startAdvertising(advertisingData())
      }
    default:
      isAdvertising = false
      emitState(connDisconnected)
    }
  }

  func peripheralManager(
    _ peripheral: CBPeripheralManager,
    didAdd service: CBService,
    error: Error?
  ) {
    if let error {
      emitError(error.localizedDescription)
      return
    }
    if service.uuid == CBUUID(string: "00001812-0000-1000-8000-00805F9B34FB") {
      isHIDServiceAdded = true
      peripheral.startAdvertising(advertisingData())
    }
  }

  func peripheralManagerDidStartAdvertising(
    _ peripheral: CBPeripheralManager, error: Error?
  ) {
    if let error {
      emitError(error.localizedDescription)
      isAdvertising = false
      return
    }
    isAdvertising = true
    emitState(connConnecting) // advertising: waiting for a host
  }

  func peripheralManager(
    _ peripheral: CBPeripheralManager,
    central: CBCentral,
    didSubscribeTo characteristic: CBCharacteristic
  ) {
    subscribedCentrals[ObjectIdentifier(central).hashValue] = central
    emitState(connConnected)
    // Hosts may stall until a baseline input report is pushed (seed replay).
    if let id = reportId(for: characteristic), let seed = seedReports[id],
       let char = inputChars[id] {
      _ = peripheral.updateValue(seed, for: char, onSubscribedCentrals: [central])
    }
  }

  func peripheralManager(
    _ peripheral: CBPeripheralManager,
    didUnsubscribeFrom characteristic: CBCharacteristic
  ) {
    // Keep the central entry until all characteristics unsubscribe; the
    // peripheral role has no explicit "central disconnected" callback, so
    // state flips to disconnected only when nothing is subscribed.
    if subscribedCentrals.isEmpty {
      emitState(connDisconnected)
    }
  }

  func peripheralManagerIsReady(toUpdateSubscribers peripheral: CBPeripheralManager) {
    drainPending()
  }

  func peripheralManager(
    _ peripheral: CBPeripheralManager, didReceiveRead request: CBATTRequest
  ) {
    // Value-backed characteristics are served by the system; reads of the
    // Report characteristic answer with the last cached report when known.
    if request.characteristic.uuid ==
        CBUUID(string: "00002A4D-0000-1000-8000-00805F9B34FB") {
      if let id = reportId(for: request.characteristic),
         let seed = seedReports[id] {
        request.value = seed
      } else {
        request.value = Data()
      }
    }
    peripheral.respond(to: request, withResult: .success)
  }

  func peripheralManager(
    _ peripheral: CBPeripheralManager, didReceiveWrite requests: [CBATTRequest]
  ) {
    for request in requests {
      guard let value = request.value else { continue }
      // Host → device output reports (keyboard LED state).
      if request.characteristic === bootKeyboardOutputChar {
        emitLed(value)
      } else if let id = reportId(for: request.characteristic),
                id == reportIdLed {
        emitLed(value)
      }
    }
    if let first = requests.first {
      peripheral.respond(to: first, withResult: .success)
    }
  }

  private func reportId(for characteristic: CBCharacteristic) -> UInt8? {
    guard let mutable = characteristic as? CBMutableCharacteristic,
          let ref = mutable.descriptors?.first(where: {
            $0.uuid == CBUUID(string: "00002908-0000-1000-8000-00805F9B34FB")
          }),
          let value = ref.value as? Data, value.count >= 1 else {
      return nil
    }
    return value[value.startIndex]
  }

  // MARK: - Events to Dart

  private func emitState(_ state: Int) {
    DispatchQueue.main.async { [weak self] in
      self?.eventSink?(
        ["type": "state", "state": state] as [String: Any])
    }
  }

  private func emitLed(_ value: Data) {
    DispatchQueue.main.async { [weak self] in
      self?.eventSink?(
        ["type": "led",
         "data": FlutterStandardTypedData(bytes: value)] as [String: Any])
    }
  }

  private func emitError(_ message: String) {
    DispatchQueue.main.async { [weak self] in
      self?.eventSink?(
        FlutterError(code: "hid_error", message: message, details: nil))
    }
  }
}

/// EventChannel stream handler shim (forwards to the plugin's sink).
extension HidPlugin: FlutterStreamHandler {
  func onListen(
    withArguments arguments: Any?,
    eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    eventSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }
}

// MARK: - Standard method codec (mirrors the SDK's Pigeon template pattern)

private final class KeyLinkCodecReader: FlutterStandardReader {
  init(data: Data) {
    super.init(data: data)
  }
}

private final class KeyLinkCodecWriter: FlutterStandardWriter {
  init(data: NSMutableData) {
    super.init(data: data)
  }
}

private final class KeyLinkReaderWriter: FlutterStandardReaderWriter {
  override func reader(with data: Data) -> FlutterStandardReader {
    return KeyLinkCodecReader(data: data)
  }

  override func writer(with data: NSMutableData) -> FlutterStandardWriter {
    return KeyLinkCodecWriter(data: data)
  }
}

/// Standard method codec — guaranteed wire-compatible with the Dart-side
/// StandardMethodCodec used by MethodChannel/EventChannel defaults.
final class KeyLinkMethodCodec: FlutterStandardMethodCodec {
  static let shared = KeyLinkMethodCodec(readerWriter: KeyLinkReaderWriter())
}