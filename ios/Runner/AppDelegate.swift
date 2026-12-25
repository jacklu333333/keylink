import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // KeyLink's local Bluetooth HID plugin (ios/Runner/HidPlugin.swift).
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "tw.keylink.app.HidPlugin") {
      HidPlugin.register(with: registrar)
    }
  }
}