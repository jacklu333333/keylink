**Bahasa:** [English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Русский](README.ru.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Indonesia](README.id.md) | [Türkçe](README.tr.md) | [Tiếng Việt](README.vi.md) | [ไทย](README.th.md)

# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

Ubah ponsel atau tablet lama menjadi **keyboard + trackpad Bluetooth** untuk perangkat apa pun yang mendukung Bluetooth HID (Human Interface Device) melalui BLE — komputer, TV, tablet, konsol game. **Perangkat target tidak perlu aplikasi atau driver apa pun.**

- Satu basis kode Flutter → Android (APK) + iOS (IPA)
- Layout ponsel (tombol terbagi kiri/kanan + strip trackpad di tengah) dan tablet (keyboard ukuran penuh + trackpad di atas)
- Layout multibahasa: QWERTY (inggris/prancis/jerman/sepanyol), **Zhuyin (susunan Dachen)**, **Cangjie (24 radikal)**
- Tema: gaya iOS, gaya Material You, dan editor tema kustom
- Umpan balik haptik di setiap ketukan
- Bluetooth HID di atas BLE (HOGP) — nol perangkat lunak di target

## Cara kerja

Perangkat Anda beriklan sebagai keyboard + mouse Bluetooth HID standar melalui BLE (profil HOGP). **OS/IME perangkat target** memperlakukannya seperti keyboard Bluetooth biasa — karena itu input bahasa Tiongkok bekerja "gratis": KeyLink mengirim kode tombol HID posisional (misalnya tombol di posisi Q pada keyboard AS), dan IME Zhuyin/Cangjie di perangkat target menyusun karakternya.

## Persyaratan

| | Perangkat kontrol (menjalankan KeyLink) | Perangkat target |
|---|---|---|
| OS | Android 9+ (API Bluetooth HID Device) atau iOS 13+ | OS apa pun dengan Bluetooth HID |
| Catatan | Beberapa ROM menghapus profil HID Device → lihat [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) | Windows / macOS / Linux / iOS / iPadOS / Android / Smart TV |

## Build

```bash
flutter pub get
flutter run            # di perangkat terhubung
flutter test           # tes unit + widget
flutter analyze        # kebijakan nol-isu, ditegakkan di CI
```

Build APK/IPA berjalan di GitHub Actions ([.github/workflows/ci.yml](.github/workflows/ci.yml), pemicu manual). Pipeline lengkap di [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md).

## Struktur proyek

```
lib/
  core/hid/            Enkoder HID + deskriptor laporan (satu sumber)
  core/haptics/        HapticsCoordinator (getaran platform)
  core/settings/       Repositori pengaturan, token/preset/toko tema
  input/               Mesin layout, layout bawaan (qwerty/zhuyin/cangjie…)
  transport/           Antarmuka HidTransport + implementasi channel/fake
  ui/                  Tampilan keyboard, trackpad, beranda, layar tak didukung
  l10n/                String zh-TW / en (paritas ditegakkan tes)
tool/
  gen_native_descriptors.dart  meregenerasi deskriptor HID Kotlin + Swift
test/                  Tes unit, widget, dan sinkronisasi native
```

## Dokumentasi

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — desain dan alur data
- [docs/SECURITY.md](docs/SECURITY.md) — model ancaman dan risiko yang diterima
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — catatan kompatibilitas perangkat/ROM
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) — alur kerja pengembangan, CI, aturan codegen

## Lisensi

MIT — lihat [LICENSE](LICENSE).