**Sprache:** [English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Русский](README.ru.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Indonesia](README.id.md) | [Türkçe](README.tr.md) | [Tiếng Việt](README.vi.md) | [ไทย](README.th.md)

# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

Verwandelt ein altes Smartphone oder Tablet in eine **Bluetooth-Tastatur + -Trackpad** für jedes Gerät mit Bluetooth-HID-Unterstützung (Human Interface Device) über BLE — Computer, TVs, Tablets, Konsolen. **Auf dem Zielgerät sind keine App oder kein Treiber nötig.**

- Eine Flutter-Codebasis → Android (APK) + iOS (IPA)
- Telefon-Layout (geteilte Tasten links/rechts + Trackpad-Streifen in der Mitte) und Tablet-Layout (Volltastatur + Trackpad oben)
- Mehrsprachige Layouts: QWERTY (en/fr/de/es), **Zhuyin (Dachen-Anordnung)**, **Cangjie (24 Radikale)**
- Themes: iOS-Stil, Material-You-Stil, benutzerdefinierter Theme-Editor
- Haptisches Feedback bei jedem Tastendruck
- Bluetooth HID über BLE (HOGP) — keine Software auf dem Zielgerät

## Funktionsweise

Ihr Gerät meldet sich als Standard-Bluetooth-HID-Tastatur + Maus über BLE an (HOGP-Profil). Das **BS/IME des Zielgeräts** behandelt es wie eine ganz normale Bluetooth-Tastatur — deshalb funktioniert die chinesische Eingabe „gratis": KeyLink sendet positionsbasierte HID-Tastencodes (z. B. die Taste an der US-Q-Position), und das 注音-/倉頡-IME des Zielgeräts setzt die Zeichen zusammen.

## Voraussetzungen

| | Steuergerät (führt KeyLink aus) | Zielgerät |
|---|---|---|
| BS | Android 9+ (Bluetooth-HID-Device-API) oder iOS 13+ | Jedes BS mit Bluetooth HID |
| Hinweise | Manche ROMs entfernen das HID-Device-Profil → siehe [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) | Windows / macOS / Linux / iOS / iPadOS / Android / Smart-TV |

## Bauen

```bash
flutter pub get
flutter run            # auf einem verbundenen Gerät
flutter test           # Unit- + Widget-Tests
flutter analyze        # Null-Issue-Politik, erzwungen in CI
```

APK/IPA-Builds laufen über GitHub Actions ([.github/workflows/ci.yml](.github/workflows/ci.yml), manuelle Auslösung). Die komplette Pipeline in [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md).

## Projektstruktur

```
lib/
  core/hid/            HID-Encoder + Report-Deskriptor (einzige Quelle)
  core/haptics/        HapticsCoordinator (Plattform-Vibration)
  core/settings/        Einstellungs-Repository, Theme-Tokens/Presets/Store
  input/                Layout-Engine, eingebaute Layouts (QWERTY/Zhuyin/Cangjie…)
  transport/            HidTransport-Schnittstelle + Channel-/Fake-Implementierungen
  ui/                  Tastaturansicht, Trackpad, Home, Unsupported-Screen
  l10n/                zh-TW-/en-Zeichenketten (Parität durch Test erzwungen)
tool/
  gen_native_descriptors.dart  erzeugt Kotlin- + Swift-HID-Deskriptoren neu
test/                  Unit-, Widget- und Native-Sync-Tests
```

## Dokumentation

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — Design und Datenfluss
- [docs/SECURITY.md](docs/SECURITY.md) — Bedrohungsmodell und akzeptierte Risiken
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — Geräte-/ROM-Kompatibilitätshinweise
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) — Entwicklungs-Workflow, CI, Codegen-Regeln

## Lizenz

MIT — siehe [LICENSE](LICENSE).