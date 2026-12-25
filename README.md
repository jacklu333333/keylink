# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

Turn an old phone or tablet into a **Bluetooth keyboard + trackpad** for any
device that speaks Bluetooth HID (Human Interface Device) over BLE — computers,
TVs, tablets, consoles. **No app or driver needed on the target device.**

把舊手機或平板變成**藍牙鍵盤＋觸控板**，控制任何內建藍牙 HID 的裝置
（電腦、電視、平板、遊戲機）。**目標裝置不需要安裝任何軟體。**

- One Flutter codebase → Android + iOS
- Phone layout (split keys, center trackpad strip) and tablet layout (full-size
  keyboard, trackpad on top)
- Multilingual layouts: QWERTY (en/fr/de/es), **注音（大千式）**, **倉頡**
- Themes: iOS-style, Material You-style, and a custom theme editor
- Haptics on every key press
- Bluetooth HID over BLE (HOGP) — zero software on the target

## 中文簡介（繁體中文）

KeyLink 是一套 Flutter 跨平台應用，將舊 Android 手機或 iPhone 變成藍牙 HID
鍵盤與觸控板，可用來控制任何支援藍牙 HID（BLE HOGP）的裝置——電腦、智慧電視、
平板、遊戲主機。**目標裝置完全不需要安裝軟體或驅動程式。**

- 單一程式碼基地，同時輸出 Android（APK）與 iOS（IPA）
- 手機版面：左右分割鍵盤＋中央觸控長條；平板版面：全尺寸鍵盤＋上方觸控板
- 多語版面配置：QWERTY（英／法／德／西）、**注音（大千式排列）**、**倉頡（24 鍵根）**
- 主題：iOS 風格、Material You 風格、自訂主題編輯器
- 按鍵震動回饋
- 連線方式為 BLE 藍牙 HID（HOGP），目標端零軟體

## How it works / 運作原理

Your device advertises as a standard Bluetooth HID keyboard + mouse over BLE
(HOGP profile). The **target device's own OS/IME** treats it like any ordinary
Bluetooth keyboard — that is why Chinese input works for free: KeyLink sends
positional HID keycodes (e.g. the key at the US "Q" position), and the target's
注音/倉頡 input method composes the characters.

裝置透過 BLE 公告為標準藍牙 HID 鍵盤＋滑鼠（HOGP profile）。**目標裝置的作業系統
與輸入法**會把它當成一般藍牙鍵盤——這正是中文輸入「免費」的原因：KeyLink 傳送的是
位置型 HID 鍵碼（例如美規鍵盤 Q 鍵位置的鍵碼），由目標裝置的注音/倉頡輸入法完成選字。

## Requirements / 需求

| | Android (controlling side) | Target device |
|---|---|---|
| OS | Android 9+ (BLE HID Device API) | Any OS with Bluetooth HID support |
| Notes | Some ROMs strip the HID Device profile → see [COMPATIBILITY.md](docs/COMPATIBILITY.md) | Windows / macOS / Linux / iOS / iPadOS / Android / smart TVs |

iOS 13+ on the controlling side. The target must support Bluetooth HID over BLE
(most 2016+ devices do). See [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) for
known-incompatible ROMs.

## Building / 建置

```bash
flutter pub get
flutter run            # on a connected device
flutter test           # 71 unit + widget tests
flutter analyze        # zero-issue policy, enforced in CI
```

Release APKs and iOS builds are produced by GitHub Actions
([.github/workflows/ci.yml](.github/workflows/ci.yml)). See
[docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) for the full build pipeline.

## Project layout / 專案結構

```
lib/
  core/hid/            HID encoders + the single-source report descriptor
  core/haptics/        HapticsCoordinator (platform vibration)
  core/settings/       Settings repository, theme tokens/presets/store
  input/               Layout engine, builtin layouts (qwerty/zhuyin/changjie…)
  transport/            HidTransport interface + channel/fake implementations
  ui/                  Keyboard view, trackpad surface, home, unsupported screen
  l10n/                zh-TW / en strings (parity-enforced by a test)
tool/
  gen_native_descriptors.dart  regenerates Kotlin + Swift HID descriptors
test/                  Unit, widget and native-sync tests
```

## Documentation / 文件

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — design and data flow
- [docs/SECURITY.md](docs/SECURITY.md) — threat model and accepted risks
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — device/ROM compatibility notes
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) — dev workflow, CI, codegen rules

## License

MIT — see [LICENSE](LICENSE).