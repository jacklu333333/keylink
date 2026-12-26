# KeyLink — Security & Privacy

## Threat model

KeyLink is a **input-injection device**: it intentionally sends keystrokes and
mouse events to whatever host it is paired with. That is its purpose, not a
vulnerability. The security questions that matter are:

1. Who can pair with the phone and inject input?
2. What data leaves the phone, and where is it stored?
3. Can a malicious target device attack KeyLink?

## 1. Pairing & injection

- Pairing uses the **target host's own Bluetooth pairing UI** (Android
  settings / iOS Bluetooth settings). KeyLink never bypasses or automates
  pairing; the user must initiate bonding on the host.
- BLE HID (HOGP) requires an encrypted, bonded link for reports on modern
  stacks; KeyLink does not disable encryption or request any override.
- **Risk accepted**: anyone who pairs with the phone can type into whatever the
  phone is paired with. This is inherent to the product category (same as a
  Bluetooth keyboard). Mitigation is user education: unpair unused hosts in the
  OS Bluetooth settings.

## 2. Data collection & storage

- **No analytics, no telemetry, no network permission.** The Android manifest
  declares only Bluetooth permissions; the iOS Info.plist declares only
  `NSBluetoothAlwaysUsageDescription`. There is no `INTERNET` permission on
  Android and no App Transport Security exceptions on iOS.
- Stored locally (SharedPreferences): layout id, theme JSON, haptics
  preference, form-factor override. **No credentials, no host keys, no
  personal data.** Theme JSON is validated on import (typed range checks) so a
  hostile theme file degrades to the default preset instead of crashing.
- The app stores **no log of what was typed**. HID reports are streamed to the
  platform HID service and not retained.

## 3. Malicious host

A hostile BLE peripheral could try to feed malformed HID reports or exhaust
resources:

- KeyLink is a **peripheral** (it advertises); hosts initiate connections. The
  Dart side sends fixed-size, validated reports (`KeyboardReportEncoder`,
  `MouseReportEncoder` produce fixed layouts) — it never parses host data as
  trusted input. The only host→app data is connection state events and the
  paired-devices list, both treated as untrusted strings.
- DoS via repeated connect/disconnect is handled by the transport's state
  stream; the UI reflects state but never crashes on unknown values
  (`probe()` maps unexpected codes to `unknown`).

## 4. Permissions minimization

| Platform | Permission | Why |
|---|---|---|
| Android | `BLUETOOTH`, `BLUETOOTH_ADMIN` (capped at API 30) | legacy Bluetooth stack: advertise as an HID device |
| Android | `BLUETOOTH_CONNECT` (API 31+) | runtime-granted; the platform default for controlling/remoting connected Bluetooth devices |
| Android | none else | no location, no storage, no network, **no `BLUETOOTH_SCAN`** — KeyLink never scans; hosts initiate the connection |
| iOS | `NSBluetoothAlwaysUsageDescription` | user-facing purpose string |

KeyLink declares **no scanning permission at all**: it advertises as an HID
peripheral and waits for the host to connect, so the location-adjacent
`BLUETOOTH_SCAN` permission would be unnecessary attack surface.

## 5. Known limitations / accepted risks

- **R1 — Open pairing window**: while the app is on the pairing screen the
  phone is discoverable. Accepted: this is the standard UX for every Bluetooth
  HID device; the window ends when the user leaves the screen.
- **R2 — No host authentication beyond OS bonding**: HID has no application-level
  auth. Accepted: same trust model as any Bluetooth keyboard.
- **R3 — Unsigned release IPA**: sideloading requires the user's own signing
  identity; KeyLink does not distribute enterprise certificates.
- **R4 — ROM-specific HID support**: some Android ROMs remove the HID Device
  profile; the app detects and explains this rather than failing silently.

## Reporting a vulnerability

Open a private security advisory on GitHub, or contact the maintainer via the
profile. Please give 90 days for a fix before public disclosure.