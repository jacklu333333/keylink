**Langue :** [English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Русский](README.ru.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Indonesia](README.id.md) | [Türkçe](README.tr.md) | [Tiếng Việt](README.vi.md) | [ไทย](README.th.md)

# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

Transformez un vieux téléphone ou une tablette en **clavier + trackpad Bluetooth** pour tout appareil prenant en charge le Bluetooth HID (Human Interface Device) via BLE — ordinateurs, TV, tablettes, consoles. **Aucune application ni pilote n'est nécessaire sur l'appareil cible.**

- Une seule base de code Flutter → Android (APK) + iOS (IPA)
- Disposition téléphone (touches divisées gauche/droite + bande trackpad centrale) et tablette (clavier pleine taille + trackpad en haut)
- Dispositions multilingues : QWERTY (en/fr/de/es), **Zhuyin (arrangement Dachen)**, **Cangjie (24 radicaux)**
- Thèmes : style iOS, style Material You, éditeur de thème personnalisé
- Retour haptique à chaque frappe
- Bluetooth HID sur BLE (HOGP) — zéro logiciel côté cible

## Fonctionnement

Votre appareil se annonce comme un clavier + souris Bluetooth HID standard via BLE (profil HOGP). Le **SE/IME de l'appareil cible** le traite comme n'importe quel clavier Bluetooth — c'est pourquoi la saisie chinoise fonctionne « gratuitement » : KeyLink envoie des codes de touche HID positionnels (par exemple la touche à la position Q du clavier US), et l'IME 注音/倉頡 de l'appareil cible compose les caractères.

## Prérequis

| | Appareil contrôleur (exécute KeyLink) | Appareil cible |
|---|---|---|
| SE | Android 9+ (API Bluetooth HID Device) ou iOS 13+ | Tout SE avec Bluetooth HID |
| Notes | Certaines ROM suppriment le profil HID Device → voir [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) | Windows / macOS / Linux / iOS / iPadOS / Android / TV connectée |

## Compilation

```bash
flutter pub get
flutter run            # sur un appareil connecté
flutter test           # tests unitaires + de widget
flutter analyze        # politique zéro issue, imposée en CI
```

Les builds APK/IPA passent par GitHub Actions ([.github/workflows/ci.yml](.github/workflows/ci.yml), déclenchement manuel). Le pipeline complet dans [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md).

## Structure du projet

```
lib/
  core/hid/            Encodeurs HID + descripteur de report (source unique)
  core/haptics/        HapticsCoordinator (vibration plateforme)
  core/settings/        Dépôt de réglages, theme tokens/presets/store
  input/                Moteur de dispositions, dispositions intégrées (qwerty/zhuyin/cangjie…)
  transport/            Interface HidTransport + implémentations channel/fake
  ui/                  Vue clavier, trackpad, accueil, écran non supporté
  l10n/                Chaînes zh-TW / en (parité imposée par test)
tool/
  gen_native_descriptors.dart  régénère les descripteurs HID Kotlin + Swift
test/                  Tests unitaires, de widget et de synchronisation native
```

## Documentation

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — conception et flux de données
- [docs/SECURITY.md](docs/SECURITY.md) — modèle de menace et risques acceptés
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — notes de compatibilité appareils/ROM
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) — workflow de développement, CI, règles de codegen

## Licence

MIT — voir [LICENSE](LICENSE).