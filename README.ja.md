**言語：** [English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Русский](README.ru.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Indonesia](README.id.md) | [Türkçe](README.tr.md) | [Tiếng Việt](README.vi.md) | [ไทย](README.th.md)

# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

古いスマートフォンやタブレットを**Bluetooth キーボード＋トラックパッド**に変えて、Bluetooth HID（Human Interface Device）対応のあらゆるデバイスを操作できます——パソコン、テレビ、タブレット、ゲーム機。**対象デバイスへのソフトウェアやドライバーのインストールは不要です。**

- 単一の Flutter コードベース → Android（APK）＋ iOS（IPA）
- スマホレイアウト（左右分割キー＋中央トラックパッドストリップ）、タブレットレイアウト（フルサイズキーボード＋上部トラックパッド）
- 多言語レイアウト：QWERTY（英／仏／独／西）、**注音（大千式配置）**、**倉頡（24 鍵根）**
- テーマ：iOS スタイル、Material You スタイル、カスタムテーマエディター
- キー押しごとの触覚フィードバック（バイブ）
- BLE Bluetooth HID（HOGP）経由——対象デバイスは软件ゼロ

## 仕組み

このデバイスが BLE 経由で標準の Bluetooth HID キーボード＋マウス（HOGP プロファイル）として公告されます。**対象デバイスの OS／IME** が通常の Bluetooth キーボードとして扱います——だから中国語入力が「タダ」で動きます：KeyLink が送るのは位置ベースの HID キーコード（米配列の Q キー位置など）で、文字の合成は対象デバイスの注音／倉頡 IME が行います。

## 要件

| | 操作側デバイス（KeyLink を実行） | 対象デバイス |
|---|---|---|
| OS | Android 9+（BLE HID Device API）または iOS 13+ | Bluetooth HID 対応のあらゆる OS |
| 備考 | 一部の ROM は HID Device profile を削除 → [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) 参照 | Windows / macOS / Linux / iOS / iPadOS / Android / スマートテレビ |

## ビルド

```bash
flutter pub get
flutter run            # 接続したデバイスで実行
flutter test           # �unit＋widget テスト
flutter analyze        # ゼロ問題方針（CI で強制）
```

APK/IPA ビルドは GitHub Actions で実行（[.github/workflows/ci.yml](.github/workflows/ci.yml)、手動トリガー）。ビルドパイプラインの詳細は [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) を参照。

## プロジェクト構成

```
lib/
  core/hid/            HID エンコーダー＋単一ソースのレポート記述子
  core/haptics/        HapticsCoordinator（振動）
  core/settings/        設定ストア、テーマ tokens/presets/store
  input/                レイアウトエンジン、組み込みレイアウト（qwerty/注音/倉頡…）
  transport/            HidTransport インターフェース＋channel/fake 実装
  ui/                  キーボードビュー、トラックパッド、ホーム、非対応スクリーン
  l10n/                zh-TW / en 文字列（テストで対称性を強制）
tool/
  gen_native_descriptors.dart  Kotlin＋Swift HID 記述子を再生成
test/                  �ユニット、widget、ネイティブ同期テスト
```

## ドキュメント

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — 設計とデータフロー
- [docs/SECURITY.md](docs/SECURITY.md) — 脅威モデルと許容済みリスク
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — デバイス/ROM 互換性メモ
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) — 開発ワークフロー、CI、コード生成規則

## ライセンス

MIT — [LICENSE](LICENSE) 参照。