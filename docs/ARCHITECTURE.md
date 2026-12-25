# KeyLink — Architecture

## Goals

1. One Flutter codebase, Android + iOS.
2. Old phone/tablet becomes a Bluetooth HID keyboard + trackpad for **any**
   target with built-in Bluetooth HID support — **zero software on target**.
3. Positional keycodes for CJK: the target device's IME composes 注音/倉頡.
4. Two form factors: phone (split keys + center trackpad strip), tablet
   (full-size keyboard + top trackpad area).
5. Themable UI (iOS-style / Material You-style presets + custom editor).
6. Honest capability detection: unsupported devices get a clear screen, not a
   crash (goal G7).

## Layer diagram

```
┌────────────────────────────────────────────────────────────┐
│ UI (Flutter)                                             │
│  home_screen · keyboard_view · trackpad_surface            │
│  unsupported_screen · ThemeScope/AppStrings scopes         │
├────────────────────────────────────────────────────────────┤
│ Core                                                       │
│  input/     layout engine, builtin layouts                 │
│  core/hid   report encoders, report_descriptor (SSOT)      │
│  core/settings  SettingsRepository, ThemeStore/Presets      │
│  core/haptics   HapticsCoordinator                        │
├────────────────────────────────────────────────────────────┤
│ Transport                                                    │
│  HidTransport (interface) → ChannelTransport (platform)     │
│                              → FakeTransport (tests)          │
├────────────────────────────────────────────────────────────┤
│ Native                                                        │
│  Android: Kotlin HidPlugin (BluetoothHidDevice API, A9+)     │
│  iOS:     Swift HidPlugin (CBPeripheralManager, HOGP)        │
└────────────────────────────────────────────────────────────┘
```

## Key decisions

### Transport: BLE HID (HOGP) only

- **Android** uses the platform `BluetoothHidDevice` API (Android 9+). Some ROMs
  strip this profile entirely → `probe()` reports `unsupportedHardware` and the
  app shows the guidance screen.
- **iOS** uses `CBPeripheralManager` to advertise the HID Service
  (UUID `0x1812`). Apple blocks the short-form service UUID in some contexts;
  the full 128-bit form `00001812-0000-1000-8000-00805F9B34FB` works and is
  what the Swift side registers.
- Wired/USB connection is a non-goal: phones lack USB gadget mode. Wi-Fi
  fallback is explicitly deferred (future work).

### Report layout

Keyboard report: `[modifier, k0..k5, reserved]`; boot-protocol layout
`[modifier, reserved, k0..k5]` (the Swift side converts when mirroring to boot
chars). Every keyboard report is a **full snapshot** of keyboard state, so
modifier keys are press-and-hold (Ctrl+Alt+Del works) and ordinary keys are
momentary.

The HID report descriptor lives in **one place**:
`lib/core/hid/report_descriptor.dart` (162 bytes). `tool/gen_native_descriptors.dart`
generates the Kotlin and Swift copies; `test/native/native_sync_test.dart` fails
the build if the generated natives drift from the Dart source. **Never edit the
native descriptor files by hand.**

### Capability detection

`probe()` returns a `CapabilityStatus`:
`supported` / `unsupportedHardware` / `permissionDenied` / `unknown`.
`unknown` (desktop/test platform without the native module) is treated as
`unsupportedHardware` in the UI, which shows reason + guidance + retry.

### CJK input is positional

Keycodes are positional (the key at the US-Q position sends usage `q`, etc.).
The target device's IME composes 注音/倉頡. This makes "all languages free":
any layout works on any target with the matching IME installed. The 注音 layout
uses the 大千式 (Dachen) arrangement; 倉頡 uses the standard 24 radicals
(A=日 … Y=卜, X=難, Z=重).

### Themes

`ThemeTokens` is an immutable value type; `ThemeStore` validates JSON on import
(throws `ThemeValidationFailure`, never crashes). Presets: iOS, Material You,
Custom. Settings persistence is behind the `SettingsRepository` interface
(`PrefsSettingsRepository` in production, `InMemorySettingsRepository` in
tests) so the UI never touches `SharedPreferences` directly.

## Testing strategy

- **Unit**: HID encoders, report descriptor, layout engine, theme validation.
- **Widget**: keyboard view taps → correct HID reports via FakeTransport;
  trackpad gestures → mouse reports; boot flow renders the right screen per
  capability.
- **Native sync**: generated Kotlin/Swift descriptors must match Dart SSOT.
- **CI**: `flutter analyze` (zero issues), `dart format` check, `flutter test`,
  debug APK build.

## What is verified where (honest status)

| Surface | Verified by |
|---|---|
| Dart logic, encoders, layouts, themes | `flutter test` (71 tests), CI |
| Android native compile | GitHub Actions CI only (no SDK locally) |
| iOS native compile | GitHub Actions macOS runner (added in release workflow) |
| Real-device Bluetooth HID | Manual — see docs/COMPATIBILITY.md checklist |