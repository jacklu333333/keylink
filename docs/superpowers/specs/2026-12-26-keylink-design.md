# KeyLink — Design Document

**Date:** 2026-12-26
**Status:** Approved (design agreed in conversation 2026-12-26)
**Author:** jacklu333333 + AI assistant

---

## 1. Intent & Why

Turn an old Android phone or iPhone/iPad into a Bluetooth keyboard + trackpad that controls
**any other device** (PC, Mac, tablet, smart TV, ChromeOS, Steam Deck) with **zero software
installed on the target**. The target only needs its built-in Bluetooth HID support: it sees
KeyLink as an ordinary Bluetooth keyboard/mouse and pairs through the system settings — no
companion app, no driver, no dongle.

This repurposes hardware people already own (old phones/tablets) into dedicated input
peripherals, which is both economical and reduces e-waste.

## 2. Goals

- G1. One codebase, one app, both platforms (Android first for Google Play; iOS buildable from the same source).
- G2. Two form-factor layouts, auto-detected, user-switchable:
  - **Phone**: split keyboard left/right, vertical trackpad strip in the middle.
  - **Tablet**: full-size keyboard, upper half of the screen is the trackpad.
- G3. Bluetooth BLE HID (HID over GATT / HOGP): keyboard + mouse + consumer (media) controls.
- G4. Haptic feedback on keypress, trackpad edges, and connection state — all independently tunable.
- G5. Multilingual keyboard layouts: QWERTY, Zhuyin (注音), Changjie (倉頡), array (行列),
  French AZERTY, German QWERTZ, Spanish, and any layout the target OS can render.
- G6. Fully customizable appearance: three built-in themes (iOS-style, Material You-style,
  free custom) with user-editable theme tokens (colors, corner radius, spacing, key shape,
  background, animation curves), exportable/importable as theme files.
- G7. Graceful capability detection: on devices/ROMs without the HID device profile, show a
  clear "not supported" screen explaining why — never a crash or blank screen.
- G8. Professional open-source repository: complete documentation, security review, public
  GitHub repo.

## 3. Non-Goals (v1)

- Wi-Fi/TCP connection fallback (planned for a later version; the architecture leaves a seam for it).
- Wired connection. Phones lack USB gadget mode; acting as a USB HID device is not feasible on
  consumer phones. Explicitly out of scope, not "later".
- On-app IME composition for CJK. Key events are sent as standard HID keycodes; the **target
  device's own IME** performs Zhuyin/Changjie composition. This is what makes "all languages"
  essentially free (see §5.2).
- iOS App Store publication in v1 (same source builds for iOS; distribution decided later).
- Gamepad mode, screen mirroring, file transfer.

## 4. Approaches Considered

### 4.1 Transport: Bluetooth HID vs Wi-Fi/TCP vs USB
- **Bluetooth BLE HID (HOGP)** — chosen. Target needs nothing installed; every modern OS has a
  built-in Bluetooth keyboard/mouse stack. Latency is good (BLE connection interval tunable).
- Wi-Fi/TCP — rejected for v1: requires a receiver app or web page on the target, which the user
  explicitly does not want ("接收端零安裝"). Kept as a future fallback seam.
- USB wired — rejected: consumer phones cannot expose USB gadget/HID device mode.

### 4.2 App framework: Flutter vs native dual vs KMP
- **Flutter** — chosen. Single codebase for Android+iOS, fast UI iteration for the customizable
  theme system, platform channels for the two native Bluetooth stacks.
- Native dual (Kotlin + Swift) — best per-platform fidelity but 2× the work and maintenance.
- Kotlin Multiplatform — younger ecosystem; the iOS Bluetooth layer still had to be hand-written
  in Swift regardless.

### 4.3 CJK input: compose-on-phone vs target IME
- **Target IME** — chosen. We send raw keycodes; the target's OS IME (新注音, 倉頡, etc.) does
  composition. Supports every language the target supports, with zero per-language work for us.
- Compose-on-phone — rejected: would require shipping a full IME engine per language.

## 5. Architecture

### 5.1 Layer diagram

```
┌────────────────────────────────────────────────────────────┐
│ UI layer (Flutter)                                        │
│  · Layout engine: phone / tablet / custom                   │
│  · Theme system: token-based, 3 presets + custom            │
│  · Settings & capability screens                            │
├────────────────────────────────────────────────────────────┤
│ Input layer (Flutter/Dart)                                   │
│  · Keyboard layout engine: layout defs → HID usage codes       │
│  · Mouse report encoder: dx/dy/wheel/buttons                    │
│  · Haptic coordinator                                          │
├────────────────────────────────────────────────────────────┤
│ Transport layer (platform channels)                          │
│  · Interface: HidTransport (send keyboard/mouse/consumer reports) │
│  · Android: Kotlin BluetoothHidDevice (API 28+)                  │
│  · iOS: Swift CBPeripheralManager (full 128-bit UUID form)        │
│  · Unsupported: detection → explanatory screen                    │
├────────────────────────────────────────────────────────────┤
│ System: Bluetooth permissions, bonding, foreground service      │
└────────────────────────────────────────────────────────────┘
```

The transport layer is an interface with three implementations selected at runtime after a
capability probe. This is the seam where a future Wi-Fi transport plugs in without UI changes.

### 5.2 Keyboard layout engine

A layout is data: a list of rows, each row a list of keys; each key carries
`{ label, labelShift, hidUsage, text? }`. Built-in layouts:

- QWERTY (en), QWERTZ (de), AZERTY (fr), ES
- Zhuyin (注音, standard laid-out like a Chinese keyboard), Changjie (倉頡), array (行列)

HID usage codes come from the USB HID Usage Tables (Keyboard/Keypad page 0x07). Modifiers
(Ctrl/Alt/Super) are sent as HID modifier bits in the 8-byte keyboard report
`{modifier, reserved, keycode[6]}`.

Because composition happens on the target, a Zhuyin layout only needs to emit the right
keycodes for the physical positions — the target's 新注音/倉頡 IME turns them into characters.

### 5.3 Mouse / trackpad

The trackpad area is a GestureDetector surface producing relative motion deltas. Two report
types are encoded:

- **Mouse**: absolute-less relative report `{buttons, dx, dy, wheel}` — universal.
- Optional future: digitizer/pointer reports for precise absolute positioning.

Multi-finger gestures (2-finger scroll, 3-finger switch, pinch) are interpreted in the input
layer and mapped to wheel events / key combinations (e.g. Ctrl+Alt+Right for workspace switch
on the target OS) — mapping table is user-customizable.

### 5.4 Bluetooth implementations

**Android (API 28+):** Kotlin module using `BluetoothAdapter.getProfileProxy(HID_DEVICE)` →
`BluetoothHidDevice.registerApp(sdp, …)` with an HID report descriptor declaring keyboard +
mouse + consumer collections. `sendReport()` for input, `replyReport()` for LED/output reports.
Requires `BLUETOOTH_CONNECT`/`BLUETOOTH_SCAN` on API 31+.

**iOS (15+):** Swift module using `CBPeripheralManager`. Critical undocumented details (validated
by prior art — darwin-bt-remote, clak, BlueTouch):
- The 16-bit UUID `0x1812` is **blocked** by Apple; the full 128-bit form
  `00001812-0000-1000-8000-00805F9B34FB` is accepted.
- Full HOGP GATT tree must be hand-built: HID Information (0x2A4A), Report Map (0x2A4B),
  Report (0x2A4D), Report Reference descriptor (0x2908), Protocol Mode (0x2A4D/0x2A4E),
  Boot Keyboard characteristics.
- `.extendedProperties` must NOT be set on Protocol Mode / Boot Output / Output Report
  characteristics (it implicitly appends a descriptor that breaks host HID binding).
- Hosts may stall after subscribing until a baseline input report is pushed → send an initial
  all-zero report on subscribe.
- Encryption/bonding is mandatory; stale bonds require full re-pairing.

**Capability detection:** Android — probe `BluetoothProfile.HID_DEVICE` proxy availability;
iOS — attempt service registration and surface the CBError. Unsupported → dedicated screen with
reason + guidance (which ROMs are known to strip the profile), never a crash.

### 5.5 Theme system

Theme = a set of tokens: color roles (background, key, key-pressed, accent, text), corner
radius, key spacing/scale, background style (solid/gradient/blur), animation curve & duration,
haptic profiles. Three presets (iOS-style, Material You-style, free custom) are token sets;
custom themes are user-editable token sets serialized to JSON, exportable/importable/shareable.

### 5.6 Connectivity UX

- Scan list (target devices must be in pairing mode), bond through system settings where
  required, remembered devices list with quick-reconnect.
- Connection state visible in UI + distinct haptic pattern on connect/disconnect.
- Auto-reconnect on bond re-entry range.

## 6. Feature Set (v1)

Core: BLE HID transport; phone & tablet layouts; trackpad with 2-finger scroll; QWERTY/注音/
倉頡/行列/AZERTY/QWERTZ/ES layouts; haptics; 3 themes + custom theme editor; capability
detection screen; multi-device memory; media key row; macro keys (user-defined key combos);
clipboard sync (type-out via HID); landscape lock & accidental-touch shielding; layout & theme
export/import; battery-saver mode (dim + haptics off).

## 7. Security & Privacy

- No data leaves the device; no analytics in v1; no network permission requested at all
  (Bluetooth only) — this is a selling point and simplifies the Play listing.
- HID reports contain whatever the user types; nothing is logged to disk. Optional in-memory
  "type test" only.
- Bonding uses standard OS Bluetooth security (LE encryption). The app never stores keys itself.
- Threat model & review checklist in `docs/SECURITY.md`; independent subagent review before
  first public release (per project owner instruction).

## 8. Distribution

- Google Play first (Android). Open-source repo with reproducible build instructions.
- iOS build target exists from day one (same Dart code + Swift channel) even if store
  publication is deferred.

## 9. Risks

| Risk | Mitigation |
|---|---|
| Some Android ROMs strip the HID device profile | Capability detection screen with per-device guidance; BLE-peripheral fallback path documented for later |
| Apple may block the full-UUID HOGP trick in future iOS | Isolated behind the transport interface; Wi-Fi fallback seam already designed; watch OS releases |
| BLE latency on old phones | Tunable connection interval; "performance mode" toggle |
| Unverifiable builds in this environment | Full source + CI-ready Gradle/Xcode project; documented build steps; community testing matrix |

## 10. Open Questions (deferred, do not block v1)

- Final app name & package id (working title: KeyLink).
- iOS distribution path.
- Wi-Fi transport design (future).