**Idioma:** [English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Русский](README.ru.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Indonesia](README.id.md) | [Türkçe](README.tr.md) | [Tiếng Việt](README.vi.md) | [ไทย](README.th.md)

# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

Convierte un teléfono o tablet viejo en un **teclado + trackpad Bluetooth** para cualquier dispositivo con Bluetooth HID (Human Interface Device) por BLE — computadoras, TV, tablets, consolas. **El dispositivo objetivo no necesita ninguna aplicación ni controlador.**

- Un solo código Flutter → Android (APK) + iOS (IPA)
- Layout de teléfono (teclas divididas izq./der. + franja central de trackpad) y de tablet (teclado completo + trackpad arriba)
- Layouts multilingües: QWERTY (en/fr/de/es), **Zhuyin (disposición Dachen)**, **Cangjie (24 radicales)**
- Temas: estilo iOS, estilo Material You y editor de temas personalizado
- Retroalimentación háptica en cada pulsación
- Bluetooth HID sobre BLE (HOGP) — cero software en el objetivo

## Cómo funciona

Tu dispositivo se anuncia como un teclado + ratón Bluetooth HID estándar por BLE (perfil HOGP). El **SO/IME del dispositivo objetivo** lo trata como cualquier teclado Bluetooth — por eso la entrada china funciona "gratis": KeyLink envía códigos de tecla HID posicionales (por ejemplo, la tecla en la posición Q del teclado US) y el IME 注音/倉頡 del dispositivo objetivo compone los caracteres.

## Requisitos

| | Dispositivo controlador (ejecuta KeyLink) | Dispositivo objetivo |
|---|---|---|
| SO | Android 9+ (API Bluetooth HID Device) o iOS 13+ | Cualquier SO con Bluetooth HID |
| Notas | Algunas ROM eliminan el perfil HID Device → ver [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) | Windows / macOS / Linux / iOS / iPadOS / Android / Smart TV |

## Compilación

```bash
flutter pub get
flutter run            # en un dispositivo conectado
flutter test           # pruebas unitarias + de widget
flutter analyze        # política de cero issues, exigida en CI
```

Las compilaciones APK/IPA se realizan con GitHub Actions ([.github/workflows/ci.yml](.github/workflows/ci.yml), disparo manual). El pipeline completo está en [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md).

## Estructura del proyecto

```
lib/
  core/hid/            Codificadores HID + descriptor de reportes (fuente única)
  core/haptics/        HapticsCoordinator (vibración de plataforma)
  core/settings/        Repositorio de ajustes, theme tokens/presets/store
  input/                Motor de layouts, layouts integrados (qwerty/zhuyin/cangjie…)
  transport/            Interfaz HidTransport + implementaciones channel/fake
  ui/                  Vista de teclado, trackpad, inicio, pantalla no soportada
  l10n/                Cadenas zh-TW / en (paridad exigida por prueba)
tool/
  gen_native_descriptors.dart  regenera los descriptores HID de Kotlin + Swift
test/                  Pruebas unitarias, de widget y de sincronización nativa
```

## Documentación

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — diseño y flujo de datos
- [docs/SECURITY.md](docs/SECURITY.md) — modelo de amenazas y riesgos aceptados
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — notas de compatibilidad de dispositivos/ROM
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) — flujo de desarrollo, CI, reglas de codegen

## Licencia

MIT — ver [LICENSE](LICENSE).