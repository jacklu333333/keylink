**Язык:** [English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Русский](README.ru.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Indonesia](README.id.md) | [Türkçe](README.tr.md) | [Tiếng Việt](README.vi.md) | [ไทย](README.th.md)

# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

Превратите старый телефон или планшет в **Bluetooth-клавиатуру + трекпад** для любого устройства с поддержкой Bluetooth HID (Human Interface Device) через BLE — компьютеров, ТВ, планшетов, консолей. **На целевом устройстве не нужны ни приложение, ни драйвер.**

- Одна кодовая база Flutter → Android (APK) + iOS (IPA)
- Раскладка телефона (разделённые клавиши лево/право + центральная полоса трекпада) и планшета (полноразмерная клавиатура + трекпад сверху)
- Многоязычные раскладки: QWERTY (en/fr/de/es), **Чжунинь (раскладка Дачэнь)**, **Цанцзе (24 Radicala)**
- Темы: стиль iOS, стиль Material You, редактор пользовательской темы
- Тактильная отдача при каждом нажатии
- Bluetooth HID поверх BLE (HOGP) — ноль программного обеспечения на целевом устройстве

## Как это работает

Ваше устройство анонсируется как стандартная Bluetooth HID-клавиатура + мышь через BLE (профиль HOGP). **ОС/IME целевого устройства** обрабатывает его как обычную Bluetooth-клавиатуру: поэтому китайский ввод работает «бесплатно»: KeyLink отправляет позиционные HID-коды клавиш (например, клавишу на позиции Q американской раскладки), а IME 注音/倉頡 целевого устройства собирает символы.

## Требования

| | Управляющее устройство (запускает KeyLink) | Целевое устройство |
|---|---|---|
| ОС | Android 9+ (API Bluetooth HID Device) или iOS 13+ | Любая ОС с Bluetooth HID |
| Примечания | Некоторые прошивки удаляют профиль HID Device → см. [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) | Windows / macOS / Linux / iOS / iPadOS / Android / Smart TV |

## Сборка

```bash
flutter pub get
flutter run            # на подключённом устройстве
flutter test           # юнит- + widget-тесты
flutter analyze        # политика «ноль замечаний», обязательна в CI
```

Сборки APK/IPA выполняются в GitHub Actions ([.github/workflows/ci.yml](.github/workflows/ci.yml), ручной запуск). Полный конвейер — [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md).

## Структура проекта

```
lib/
  core/hid/            HID-кодеры + единый источник описания отчётов
  core/haptics/        HapticsCoordinator (вибрация платформы)
  core/settings/        Хранилище настроек, тема tokens/presets/store
  input/                Движок раскладок, встроенные раскладки (qwerty/чжунинь/цанцзе…)
  transport/            Интерфейс HidTransport + реализации channel/fake
  ui/                  Вид клавиатуры, трекпад, главный экран, экран «не поддерживается»
  l10n/                Строки zh-TW / en (симметрия проверяется тестом)
tool/
  gen_native_descriptors.dart  перегенерирует HID-описания Kotlin + Swift
test/                  Юнит-, widget- и native-sync тесты
```

## Документация

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — архитектура и поток данных
- [docs/SECURITY.md](docs/SECURITY.md) — модель угроз и принятые риски
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — заметки о совместимости устройств/прошивок
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) — рабочий процесс разработки, CI, правила кодогенерации

## Лицензия

MIT — см. [LICENSE](LICENSE).