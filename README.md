**Language:** [English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Русский](README.ru.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Indonesia](README.id.md) | [Türkçe](README.tr.md) | [Tiếng Việt](README.vi.md) | [ไทย](README.th.md)

# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

Turn an old phone or tablet into a **Bluetooth keyboard + trackpad** for any
device that speaks Bluetooth HID (Human Interface Device) over BLE — computers,
TVs, tablets, consoles. **No app or driver needed on the target device.**

- One Flutter codebase → Android + iOS
- Phone layout (split keys, center trackpad strip) and tablet layout (full-size
  keyboard, trackpad on top)
- Multilingual layouts: QWERTY (en/fr/de/es), **注音（大千式）**, **倉頡**
- Themes: iOS-style, Material You-style, and a custom theme editor
- Haptics on every key press
- Bluetooth HID over BLE (HOGP) — zero software on the target

## How it works

Your device advertises as a standard Bluetooth HID keyboard + mouse over BLE
(HOGP profile). The **target device's own OS/IME** treats it like any ordinary
Bluetooth keyboard — that is why Chinese input works for free: KeyLink sends
positional HID keycodes (e.g. the key at the US "Q" position), and the target's
注音/倉頡 input method composes the characters.

## Requirements

| | Controlling device (runs KeyLink) | Target device |
|---|---|---|
| OS | Android 9+ (BLE HID Device API) or iOS 13+ | Any OS with Bluetooth HID support |
| Notes | Some ROMs strip the HID Device profile → see [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) | Windows / macOS / Linux / iOS / iPadOS / Android / smart TVs |

## Building

```bash
flutter pub get
flutter run            # on a connected device
flutter test           # unit + widget tests
flutter analyze        # zero-issue policy, enforced in CI
```

APK/IPA builds run through GitHub Actions
([.github/workflows/ci.yml](.github/workflows/ci.yml), manual trigger). See
[docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) for the build pipeline.

## Project layout

```
lib/
  core/hid/            HID encoders + the single-source report descriptor
  core/haptics/        HapticsCoordinator (platform vibration)
  core/settings/        Settings repository, theme tokens/presets/store
  input/                Layout engine, builtin layouts (qwerty/zhuyin/changjie…)
  transport/            HidTransport interface + channel/fake implementations
  ui/                  Keyboard view, trackpad surface, home, unsupported screen
  l10n/                zh-TW / en strings (parity-enforced by a test)
tool/
  gen_native_descriptors.dart  regenerates Kotlin + Swift HID descriptors
test/                  Unit, widget and native-sync tests
```

## Documentation

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — design and data flow
- [docs/SECURITY.md](docs/SECURITY.md) — threat model and accepted risks
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — device/ROM compatibility notes
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) — dev workflow, CI, codegen rules

## License

MIT — see [LICENSE](LICENSE).