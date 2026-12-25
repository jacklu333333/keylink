# KeyLink — Compatibility

KeyLink uses the platform's native **Bluetooth HID over GATT (HOGP)** APIs:

- Android: `BluetoothHidDevice` / `BluetoothManager.registerApp()` (API 30+)
  with the legacy `BluetoothAdapter` path on older releases.
- iOS: `CBPeripheralManager` advertising the HID Service (`0x1812`).

## Controlling device (the phone running KeyLink)

| Platform | Status | Notes |
|---|---|---|
| Android 9+ (AOSP-like ROMs: Pixel, Samsung One UI, Xiaomi MIUI/HyperOS) | Expected to work | HID Device profile present in AOSP since API 28 (P), required API 29+ (Q) for stable behavior |
| **OnePlus (OxygenOS/ColorOS)** | ⚠️ Known problematic | Several OnePlus/OPPO ROM versions strip or disable the `BluetoothHidDevice` profile; KeyLink detects this and shows the unsupported screen instead of failing silently |
| **Nokia (HMD)** | ⚠️ Known problematic | Stock Android Go builds have historically omitted the HID Device profile |
| **Sony (Xperia, custom skins)** | ⚠️ Known problematic | Some Xperia firmware versions remove the HID profile; behavior varies by model/year |
| iPhone / iPad (iOS 13+) | Expected to work | `CBPeripheralManager` HOGP is public API; Apple blocks the short-form service UUID in some contexts — KeyLink registers the full 128-bit UUID |

Detection is honest by design: `probe()` classifies the device as
`supported` / `unsupportedHardware` / `permissionDenied`, and the app shows a
dedicated screen with the reason and retry — never a blank screen or crash.

## Target device (what KeyLink controls)

Any device with built-in Bluetooth HID host support:

- Windows 10/11, macOS, Linux (BlueZ) — pair like a normal Bluetooth keyboard
- iOS / iPadOS, Android TVs, smart TVs (Samsung Tizen, LG webOS)
- Game consoles with Bluetooth HID support (varies by model)
- Cars / head units with keyboard support

The target needs **no software installation** — that is the product promise.
Target-side behavior (key mapping, IME for 注音/倉頡) depends on the target OS.

## Language layouts

| Layout | Arrangement | Notes |
|---|---|---|
| `qwerty_en` | US QWERTY | default |
| `azerty_fr` | AZERTY (FR) | |
| `qwertz_de` | QWERTZ (DE) | |
| `qwerty_es` | QWERTY (ES) | |
| `zhuyin` | 注音，大千式 (Dachen) arrangement | target IME composes characters |
| `changjie` | 倉頡，standard 24 radicals (A=日 … Y=卜, X=難, Z=重) | target IME composes characters |

CJK input is **positional**: KeyLink sends the HID usage for the key's physical
position, so the target's own IME does the composition. A 注音 layout works on
any target that has a 注音 IME installed, regardless of platform.

## Verification status (honest)

| Check | Where verified |
|---|---|
| Dart logic: encoders, descriptors, layouts, themes, settings | `flutter test` (71 tests), CI on every push |
| Native Android compile | GitHub Actions (ubuntu runner, `flutter build apk`) |
| Native iOS compile | GitHub Actions (macOS runner) |
| Real-device BLE HID end-to-end | **Manual, pending** — checklist below |

### Manual end-to-end checklist (for testers)

1. Install the debug APK/IPA on the controlling device.
2. Open system Bluetooth settings on the **target**, pair the phone.
3. Launch KeyLink → status dot should turn green ("connected").
4. Verify: typing in a text field, mouse movement on the trackpad, left/right
   click, 注音 composition on a target with a Chinese IME.
5. Record device model + OS version + result in an issue.