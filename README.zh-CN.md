**语言：** [English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Русский](README.ru.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Indonesia](README.id.md) | [Türkçe](README.tr.md) | [Tiếng Việt](README.vi.md) | [ไทย](README.th.md)

# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

把旧手机或平板变成**蓝牙键盘＋触控板**，控制任何支持蓝牙 HID（Human Interface
Device）的设备——电脑、电视、平板、游戏主机。**目标设备无需安装任何软件或驱动。**

- 单一 Flutter 代码库，同时输出 Android（APK）与 iOS（IPA）
- 手机版面：左右分割键盘＋中央触控条；平板版面：全尺寸键盘＋上方触控板
- 多语键盘布局：QWERTY（英／法／德／西）、**注音（大千式排列）**、**仓颉（24 字根）**
- 主题：iOS 风格、Material You 风格、自定义主题编辑器
- 按键震动反馈
- 连接方式为 BLE 蓝牙 HID（HOGP），目标端零软件

## 工作原理

你的设备通过 BLE 公告为标准蓝牙 HID 键盘＋鼠标（HOGP profile）。**目标设备的操作系统与输入法**会把它当作普通蓝牙键盘——这正是中文输入“免费”的原因：KeyLink 发送的是位置型 HID 键码（例如美式键盘 Q 键位置的键码），由目标设备的注音／仓颉输入法完成选字。

## 需求

| | 控制设备（运行 KeyLink） | 目标设备 |
|---|---|---|
| 系统 | Android 9+（BLE HID Device API）或 iOS 13+ | 任何支持蓝牙 HID 的操作系统 |
| 备注 | 部分 ROM 移除 HID Device profile → 见 [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) | Windows / macOS / Linux / iOS / iPadOS / Android / 智能电视 |

## 构建

```bash
flutter pub get
flutter run            # 在连接的设备上运行
flutter test           # 单元＋widget 测试
flutter analyze        # 零问题政策，CI 强制执行
```

APK/IPA 构建通过 GitHub Actions（[.github/workflows/ci.yml](.github/workflows/ci.yml)，手动触发）。构建流程详见 [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md)。

## 项目结构

```
lib/
  core/hid/            HID 编码器＋单一来源报告描述符
  core/haptics/        HapticsCoordinator（平台震动）
  core/settings/        设置存储、主题 tokens/presets/store
  input/                布局引擎、内置布局（qwerty/注音/仓颉…）
  transport/            HidTransport 接口＋channel/fake 实现
  ui/                  键盘视图、触控板、主屏幕、不支持屏幕
  l10n/                zh-TW / en 字符串（由测试强制对称）
tool/
  gen_native_descriptors.dart  重新生成 Kotlin＋Swift HID 描述符
test/                  单元、widget 与原生同步测试
```

## 文档

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — 设计与数据流
- [docs/SECURITY.md](docs/SECURITY.md) — 威胁模型与已接受风险
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — 设备/ROM 兼容性备注
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) — 开发流程、CI、代码生成规则

## 许可证

MIT — 见 [LICENSE](LICENSE)。