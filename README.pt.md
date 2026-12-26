**Idioma:** [English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Русский](README.ru.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Indonesia](README.id.md) | [Türkçe](README.tr.md) | [Tiếng Việt](README.vi.md) | [ไทย](README.th.md)

# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

Transforme um celular ou tablet velho em um **teclado + trackpad Bluetooth** para qualquer dispositivo com suporte a Bluetooth HID (Human Interface Device) via BLE — computadores, TVs, tablets, consoles. **Nenhum aplicativo ou driver é necessário no dispositivo alvo.**

- Uma única base de código Flutter → Android (APK) + iOS (IPA)
- Layout de celular (teclas divididas esq./dir. + faixa central de trackpad) e de tablet (teclado em tamanho real + trackpad acima)
- Layouts multilíngues: QWERTY (en/fr/de/es), **Zhuyin (arranjo Dachen)**, **Cangjie (24 radicais)**
- Temas: estilo iOS, estilo Material You e editor de temas personalizado
- Retorno háptico a cada tecla
- Bluetooth HID sobre BLE (HOGP) — zero software no alvo

## Como funciona

Seu dispositivo se anuncia como um teclado + mouse Bluetooth HID padrão via BLE (perfil HOGP). O **SO/IME do dispositivo alvo** o trata como qualquer teclado Bluetooth — é por isso que a entrada chinesa funciona "de graça": o KeyLink envia códigos de tecla HID posicionais (por exemplo, a tecla na posição Q do teclado US), e o IME 注音/倉頡 do dispositivo alvo compõe os caracteres.

## Requisitos

| | Dispositivo controlador (executa o KeyLink) | Dispositivo alvo |
|---|---|---|
| SO | Android 9+ (API Bluetooth HID Device) ou iOS 13+ | Qualquer SO com Bluetooth HID |
| Notas | Algumas ROM removem o perfil HID Device → ver [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) | Windows / macOS / Linux / iOS / iPadOS / Android / Smart TV |

## Compilação

```bash
flutter pub get
flutter run            # em um dispositivo conectado
flutter test           # testes unitários + de widget
flutter analyze        # política de zero issues, exigida no CI
```

Os builds de APK/IPA rodam no GitHub Actions ([.github/workflows/ci.yml](.github/workflows/ci.yml), disparo manual). O pipeline completo em [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md).

## Estrutura do projeto

```
lib/
  core/hid/            Codificadores HID + descritor de report (fonte única)
  core/haptics/        HapticsCoordinator (vibração da plataforma)
  core/settings/        Repositório de configurações, theme tokens/presets/store
  input/                Motor de layouts, layouts integrados (qwerty/zhuyin/cangjie…)
  transport/            Interface HidTransport + implementações channel/fake
  ui/                  Visão de teclado, trackpad, home, tela não suportada
  l10n/                Cadeias zh-TW / en (paridade exigida por teste)
tool/
  gen_native_descriptors.dart  regenera os descritores HID de Kotlin + Swift
test/                  Testes unitários, de widget e de sincronização nativa
```

## Documentação

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — design e fluxo de dados
- [docs/SECURITY.md](docs/SECURITY.md) — modelo de ameaças e riscos aceitos
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — notas de compatibilidade de dispositivo/ROM
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) — fluxo de desenvolvimento, CI, regras de codegen

## Licença

MIT — ver [LICENSE](LICENSE).