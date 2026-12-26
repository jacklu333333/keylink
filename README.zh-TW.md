**語言：** [English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Русский](README.ru.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Indonesia](README.id.md) | [Türkçe](README.tr.md) | [Tiếng Việt](README.vi.md) | [ไทย](README.th.md)

# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

把舊手機或平板變成**藍牙鍵盤＋觸控板**，控制任何內建藍牙 HID（Human Interface
Device）的裝置——電腦、電視、平板、遊戲主機。**目標裝置不需要安裝任何軟體或
驅動程式。**

- 單一 Flutter 程式碼基地，同時輸出 Android（APK）與 iOS（IPA）
- 手機版面：左右分割鍵盤＋中央觸控長條；平板版面：全尺寸鍵盤＋上方觸控板
- 多語版面配置：QWERTY（英／法／德／西）、**注音（大千式排列）**、**倉頡（24 鍵根）**
- 主題：iOS 風格、Material You 風格、自訂主題編輯器
- 按鍵震動回饋
- 連線方式為 BLE 藍牙 HID（HOGP），目標端零軟體

## 運作原理

你的裝置透過 BLE 公告為標準藍牙 HID 鍵盤＋滑鼠（HOGP profile）。**目標裝置的
作業系統與輸入法**會把它當成一般藍牙鍵盤——這正是中文輸入「免費」的原因：
KeyLink 傳送的是位置型 HID 鍵碼（例如美規鍵盤 Q 鍵位置的鍵碼），由目標裝置的
注音／倉頡輸入法完成選字。

## 需求

| | 控制裝置（執行 KeyLink） | 目標裝置 |
|---|---|---|
| 系統 | Android 9+（BLE HID Device API）或 iOS 13+ | 任何支援藍牙 HID 的作業系統 |
| 備註 | 部分 ROM 移除 HID Device profile → 見 [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) | Windows / macOS / Linux / iOS / iPadOS / Android / 智慧型電視 |

## 建置

```bash
flutter pub get
flutter run            # 連接裝置上執行
flutter test           # 單元＋widget 測試
flutter analyze        # 零問題政策，CI 強制執行
```

APK/IPA 建置透過 GitHub Actions（[.github/workflows/ci.yml](.github/workflows/ci.yml)，
手動觸發）。建置管線詳見 [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md)。

## 專案結構

```
lib/
  core/hid/            HID 編碼器＋單一來源報告描述子
  core/haptics/        HapticsCoordinator（平台震動）
  core/settings/        設定儲存庫、主題 tokens/presets/store
  input/                版面引擎、內建版面（qwerty/注音/倉頡…）
  transport/            HidTransport 介面＋channel/fake 實作
  ui/                  鍵盤视图、觸控板、主畫面、不支援畫面
  l10n/                zh-TW / en 字串（由測試強制對稱）
tool/
  gen_native_descriptors.dart  重新產生 Kotlin＋Swift HID 描述子
test/                  單元、widget 與原生同步測試
```

## 文件

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — 設計與資料流
- [docs/SECURITY.md](docs/SECURITY.md) — 威脅模型與已接受風險
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — 裝置/ROM 相容性備註
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) — 開發流程、CI、程式碼產生規則

## 授權

MIT — 見 [LICENSE](LICENSE)。