package tw.keylink.app

import android.Manifest
import android.app.Activity
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothHidDevice
import android.bluetooth.BluetoothHidDeviceAppSdpSettings
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Android Bluetooth HID Device transport (spec §5.4).
 *
 * Requires Android 9 (API 28)+ AND a ROM that keeps the HID_DEVICE profile —
 * some manufacturers (OnePlus, Nokia, Sony among others) strip it. [probe]
 * detects this and reports [CAP_UNSUPPORTED] so the Dart layer can show the
 * "not supported" screen instead of failing silently.
 *
 * Channel contract (must match lib/transport/hid_transport.dart):
 *  - MethodChannel "tw.keylink/hid": probe, connect, disconnect,
 *    sendKeyboard, sendMouse, sendConsumer, requestPermission,
 *    makeDiscoverable, pairedDevices
 *  - EventChannel "tw.keylink/hid/status": {"type":"state","state":<0..3>}
 */
class HidPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {

  private var applicationContext: Context? = null
  private var activity: Activity? = null
  private var methodChannel: MethodChannel? = null
  private var eventChannel: EventChannel? = null
  private var eventSink: EventChannel.EventSink? = null
  private var adapter: BluetoothAdapter? = null
  private var hidDevice: BluetoothHidDevice? = null
  private var connectedDevice: BluetoothDevice? = null
  private val appRegistered = AtomicBoolean(false)
  private val mainHandler = Handler(Looper.getMainLooper())
  private val callbackExecutor = Executors.newSingleThreadExecutor()
  private var probeTimeout: Runnable? = null
  private var pendingPermissionResult: MethodChannel.Result? = null

  override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    applicationContext = binding.applicationContext
    methodChannel = MethodChannel(binding.binaryMessenger, CHANNEL_METHOD)
    methodChannel?.setMethodCallHandler(this)
    eventChannel = EventChannel(binding.binaryMessenger, CHANNEL_EVENT)
    eventChannel?.setStreamHandler(object : EventChannel.StreamHandler {
      override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
        eventSink = sink
      }

      override fun onCancel(arguments: Any?) {
        eventSink = null
      }
    })
    val manager =
        binding.applicationContext.getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager?
    adapter = manager?.adapter
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    probeTimeout?.let { mainHandler.removeCallbacks(it) }
    probeTimeout = null
    methodChannel?.setMethodCallHandler(null)
    methodChannel = null
    eventChannel = null
    eventSink = null
    releaseHid()
    callbackExecutor.shutdown()
  }

  override fun onAttachedToActivity(binding: ActivityPluginBinding) {
    activity = binding.activity
    // Review M-1: BLUETOOTH_CONNECT (API 31+) is runtime-granted; report the
    // real outcome so the Dart layer can re-probe after the user answers.
    // NOTE: this embedding's listener takes (requestCode, permissions,
    // grantResults) — three parameters.
    binding.addRequestPermissionsResultListener(
        PluginRegistry.RequestPermissionsResultListener { requestCode, _, grantResults ->
          if (requestCode == PERMISSION_REQUEST_CODE) {
            val granted =
                grantResults?.all { it == PackageManager.PERMISSION_GRANTED } == true
            pendingPermissionResult?.success(granted)
            pendingPermissionResult = null
            true
          } else {
            false
          }
        })
  }

  override fun onDetachedFromActivityForConfigChanges() {
    activity = null
  }

  override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
    activity = binding.activity
  }

  override fun onDetachedFromActivity() {
    activity = null
    pendingPermissionResult = null
  }

  // ---------------------------------------------------------------- methods

  override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
    when (call.method) {
      "probe" -> probe(result)
      "prepare" -> prepare(result)
      "connect" -> connect(call.argument<String>("deviceId"), result)
      "disconnect" -> disconnect(result)
      "sendKeyboard" -> sendReport(REPORT_ID_KEYBOARD, call, result)
      "sendMouse" -> sendReport(REPORT_ID_MOUSE, call, result)
      "sendConsumer" -> sendReport(REPORT_ID_CONSUMER, call, result)
      "requestPermission" -> requestPermission(result)
      "makeDiscoverable" -> makeDiscoverable(result)
      "pairedDevices" -> pairedDevices(result)
      else -> result.notImplemented()
    }
  }

  private fun probe(result: MethodChannel.Result) {
    val ctx = applicationContext
    if (ctx == null) {
      result.success(CAP_UNSUPPORTED)
      return
    }
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) {
      // BluetoothHidDevice API exists only on API 28+.
      result.success(CAP_UNSUPPORTED)
      return
    }
    if (!hasBluetoothPermission(ctx)) {
      result.success(CAP_PERMISSION_DENIED)
      return
    }
    val bt = adapter
    if (bt == null || !bt.isEnabled) {
      result.success(CAP_UNSUPPORTED)
      return
    }
    // Acquiring the HID_DEVICE profile proxy is the definitive capability
    // check: some ROMs silently drop the profile, in which case the listener
    // never fires → timeout → unsupported.
    val once = OnceResult(result)
    try {
      bt.getProfileProxy(
          ctx,
          object : BluetoothProfile.ServiceListener {
            override fun onServiceConnected(profile: Int, proxy: BluetoothProfile) {
              if (profile == BluetoothProfile.HID_DEVICE && proxy is BluetoothHidDevice) {
                hidDevice = proxy
                once.success(CAP_SUPPORTED)
              } else {
                once.success(CAP_UNSUPPORTED)
              }
            }

            override fun onServiceDisconnected(profile: Int) {
              hidDevice = null
            }
          },
          BluetoothProfile.HID_DEVICE
      )
    } catch (e: SecurityException) {
      once.success(CAP_PERMISSION_DENIED)
      return
    } catch (e: Exception) {
      once.success(CAP_UNSUPPORTED)
      return
    }
    probeTimeout = Runnable { once.success(CAP_UNSUPPORTED) }
    mainHandler.postDelayed(probeTimeout!!, PROBE_TIMEOUT_MS)
  }

  /**
   * Registers the HID app so the phone becomes visible to hosts, and optionally
   * starts Bluetooth discoverability. Platform note: Android auto-unregisters
   * the app when it leaves the foreground — the UI must keep the app resumed
   * while acting as a keyboard (v1 limitation, documented).
   */
  private fun prepare(result: MethodChannel.Result) {
    if (hidDevice == null) {
      result.error("not_probed", "Call probe() first", null)
      return
    }
    val ok = registerApp()
    appRegistered.set(ok)
    result.success(ok)
  }

  private fun connect(deviceId: String?, result: MethodChannel.Result) {
    val hid = hidDevice
    val bt = adapter
    if (hid == null || bt == null || deviceId.isNullOrBlank()) {
      result.error("not_ready", "HID device profile unavailable or deviceId missing", null)
      return
    }
    val device: BluetoothDevice = try {
      bt.getRemoteDevice(deviceId)
    } catch (e: IllegalArgumentException) {
      result.error("bad_address", "Invalid device address: $deviceId", null)
      return
    }
    if (!appRegistered.get() && !registerApp()) {
      result.error("register_failed", "Could not register HID device app", null)
      return
    }
    appRegistered.set(true)
    connectedDevice = device
    val ok = hid.connect(device)
    result.success(ok)
  }

  private fun disconnect(result: MethodChannel.Result) {
    val hid = hidDevice
    val device = connectedDevice
    if (hid == null || device == null) {
      result.success(false)
      return
    }
    result.success(hid.disconnect(device))
    connectedDevice = null
  }

  private fun sendReport(reportId: Int, call: MethodCall, result: MethodChannel.Result) {
    val hid = hidDevice
    val device = connectedDevice
    val data = call.arguments
    if (hid == null || device == null || data !is ByteArray) {
      result.success(false)
      return
    }
    result.success(hid.sendReport(device, reportId, data))
  }

  private fun requestPermission(result: MethodChannel.Result) {
    val act = activity
    if (act == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
      // Below API 31 the legacy BLUETOOTH permission is install-time granted,
      // so a denied probe here means the ROM lacks the profile, not a
      // revocable runtime permission.
      result.success(false)
      return
    }
    pendingPermissionResult = result
    act.requestPermissions(
        arrayOf(Manifest.permission.BLUETOOTH_CONNECT), PERMISSION_REQUEST_CODE)
  }

  private fun makeDiscoverable(result: MethodChannel.Result) {
    val act = activity ?: run {
      result.success(false)
      return
    }
    val intent = Intent(BluetoothAdapter.ACTION_REQUEST_DISCOVERABLE).apply {
      putExtra(BluetoothAdapter.EXTRA_DISCOVERABLE_DURATION, 300)
    }
    act.startActivity(intent)
    result.success(true)
  }

  private fun pairedDevices(result: MethodChannel.Result) {
    val bt = adapter
    @Suppress("DEPRECATION")
    val bonded = try {
      bt?.bondedDevices
    } catch (e: SecurityException) {
      null
    }
    result.success(
        bonded?.map { mapOf("address" to it.address, "name" to (it.name ?: "")) } ?: emptyList<Any>()
    )
  }

  // ------------------------------------------------------------------ helpers

  private fun hasBluetoothPermission(ctx: Context): Boolean {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return true // manifest perms
    return try {
      ctx.checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) ==
          PackageManager.PERMISSION_GRANTED
    } catch (e: Exception) {
      false
    }
  }

  /** Registers the HID app with the SDP record + report descriptor. */
  private fun registerApp(): Boolean {
    val hid = hidDevice ?: return false
    val sdp = BluetoothHidDeviceAppSdpSettings(
        DEVICE_NAME, DEVICE_DESCRIPTION, DEVICE_PROVIDER, 0, HidDescriptor.BYTES
    )
    return try {
      hid.registerApp(sdp, null, null, callbackExecutor, hidCallback)
    } catch (e: Exception) {
      false
    }
  }

  private fun releaseHid() {
    try {
      hidDevice?.unregisterApp()
    } catch (_: Exception) {
    }
    appRegistered.set(false)
    hidDevice = null
    connectedDevice = null
  }

  private val hidCallback = object : BluetoothHidDevice.Callback() {
    override fun onAppStatusChanged(device: BluetoothDevice?, registered: Boolean) {
      // Registration state is NOT connection state (review H-3): the app can
      // be registered with zero hosts attached. The status bar must be driven
      // by onConnectionStateChanged only; registration loss (app backgrounded)
      // is surfaced as disconnected because keystrokes cannot be delivered.
      if (!registered) {
        emitState(CONN_DISCONNECTED)
      }
    }

    override fun onConnectionStateChanged(device: BluetoothDevice, state: Int) {
      // Raw values match BluetoothProfile.CONNECTION_STATE_* (0=disconnected,
      // 1=connecting, 2=connected). Using literals avoids depending on
      // constants whose public API level varies across Android versions.
      emitState(
          when (state) {
            0 -> CONN_DISCONNECTED
            1 -> CONN_CONNECTING
            2 -> CONN_CONNECTED
            else -> CONN_DISCONNECTED
          }
      )
      if (state == 0) {
        connectedDevice = null
      }
    }

    override fun onGetReport(device: BluetoothDevice, type: Byte, id: Byte, bufferSize: Int) {
      // Host polling an input report: answer with the idle (all-zero) state.
      // The platform signature uses Byte for type/id (API 28+); clamp the
      // host-supplied size so a malicious bonded host cannot force a huge
      // allocation (our reports are <= 8 bytes; 64 is generous headroom).
      val safeSize = bufferSize.coerceIn(0, MAX_REPLY_BYTES)
      try {
        hidDevice?.replyReport(device, type, id, ByteArray(safeSize))
      } catch (_: Exception) {
      }
    }
  }

  /** Posts a connection state to Dart; indices match the ConnState enum order. */
  private fun emitState(state: Int) {
    val sink = eventSink ?: return
    mainHandler.post {
      // EventSink is not thread-safe; post keeps it on the main thread.
      sink.success(mapOf("type" to "state", "state" to state))
    }
  }

  /** Guarantees a MethodChannel.Result is answered exactly once. */
  private class OnceResult(private val result: MethodChannel.Result) {
    private val done = java.util.concurrent.atomic.AtomicBoolean(false)

    fun success(value: Any?) {
      if (done.compareAndSet(false, true)) {
        val handler = Handler(Looper.getMainLooper())
        handler.post { result.success(value) }
      }
    }
  }

  companion object {
    private const val CHANNEL_METHOD = "tw.keylink/hid"
    private const val CHANNEL_EVENT = "tw.keylink/hid/status"
    private const val CAP_SUPPORTED = 0
    private const val CAP_UNSUPPORTED = 1
    private const val CAP_PERMISSION_DENIED = 2
    private const val CONN_DISCONNECTED = 0
    private const val CONN_CONNECTING = 1
    private const val CONN_CONNECTED = 2
    private const val REPORT_ID_KEYBOARD = 1
    private const val REPORT_ID_MOUSE = 2
    private const val REPORT_ID_CONSUMER = 3
    private const val PROBE_TIMEOUT_MS = 3000L
    private const val PERMISSION_REQUEST_CODE = 1001
    private const val MAX_REPLY_BYTES = 64
    private const val DEVICE_NAME = "KeyLink"
    private const val DEVICE_DESCRIPTION = "Bluetooth keyboard and trackpad"
    private const val DEVICE_PROVIDER = "KeyLink"
  }
}