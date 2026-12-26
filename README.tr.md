**Dil:** [English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Русский](README.ru.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Indonesia](README.id.md) | [Türkçe](README.tr.md) | [Tiếng Việt](README.vi.md) | [ไทย](README.th.md)

# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

Eski bir telefonu veya tableti, BLE üzerinden Bluetooth HID (Human Interface Device) destekleyen herhangi bir cihazı kontrol etmek için bir **Bluetooth klavye + dokunmatik yüzey**e dönüştürün — bilgisayarlar, TV'ler, tabletler, oyun konsolları. **Hedef cihazda hiçbir uygulama veya sürücü gerekmez.**

- Tek bir Flutter kod tabanı → Android (APK) + iOS (IPA)
- Telefon düzeni (sol/sağ bölünmüş tuşlar + ortada dokunmatik yüzey şeridi) ve tablet düzeni (tam boy klavye + üstte dokunmatik yüzey)
- Çok dilli düzenler: QWERTY (en/fr/de/es), **Zhuyin (Dachen dizilimi)**, **Cangjie (24 radical)**
- Temalar: iOS stili, Material You stili ve özel tema düzenleyici
- Her tuş vuruşunda dokunsal geri bildirim
- BLE üzerinde Bluetooth HID (HOGP) — hedefte sıfır yazılım

## Nasıl çalışır

Cihazınız BLE üzerinden standart bir Bluetooth HID klavye + fare olarak reklam yapar (HOGP profili). **Hedef cihazın işletim sistemi/IME'si** bunu sıradan bir Bluetooth klavye gibi ele alır — bu yüzden Çinçe giriş "bedava" çalışır: KeyLink, konumsal HID tuş kodları gönderir (örneğin ABD klavyesindeki Q tuşu konumundaki tuş) ve karakterleri hedef cihazın Zhuyin/Cangjie IME'si oluşturur.

## Gereksinimler

| | Kontrol cihazı (KeyLink çalıştırır) | Hedef cihaz |
|---|---|---|
| İşletim sistemi | Android 9+ (Bluetooth HID Device API) veya iOS 13+ | Bluetooth HID destekleyen herhangi bir işletim sistemi |
| Notlar | Bazı ROM'lar HID Device profilini kaldırır → [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) | Windows / macOS / Linux / iOS / iPadOS / Android / Akıllı TV |

## Derleme

```bash
flutter pub get
flutter run            # bağlı bir cihazda
flutter test           # birim + widget testleri
flutter analyze        # sıfır sorun politikası, CI'da zorunlu
```

APK/IPA derlemeleri GitHub Actions ile yapılır ([.github/workflows/ci.yml](.github/workflows/ci.yml), manuel tetikleme). Tam hat [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) içinde.

## Proje yapısı

```
lib/
  core/hid/            HID kodlayıcıları + tek kaynaklı rapor tanımlayıcısı
  core/haptics/        HapticsCoordinator (platform titreşimi)
  core/settings/        Ayar deposu, tema token/preset/mağaza
  input/                Düzen motoru, yerleşik düzenler (qwerty/注音/倉頡…)
  transport/            HidTransport arayüzü + channel/fake uygulamaları
  ui/                  Klavye görünümü, dokunmatik yüzey, ana ekran, desteklenmeyen ekran
  l10n/                zh-TW / en dizeleri (eşitlik test ile zorunlu)
tool/
  gen_native_descriptors.dart  Kotlin + Swift HID tanımlayıcılarını yeniden üretir
test/                  Birim, widget ve native senkronizasyon testleri
```

## Belgeler

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — tasarım ve veri akışı
- [docs/SECURITY.md](docs/SECURITY.md) — tehdit modeli ve kabul edilen riskler
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — cihaz/ROM uyumluluk notları
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) — geliştirme iş akışı, CI, codegen kuralları

## Lisans

MIT — [LICENSE](LICENSE) bakın.