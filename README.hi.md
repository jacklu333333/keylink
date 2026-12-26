**भाषा:** [English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Русский](README.ru.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Indonesia](README.id.md) | [Türkçe](README.tr.md) | [Tiếng Việt](README.vi.md) | [ไทย](README.th.md)

# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

पुराने फ़ोन या टैबलेट को **Bluetooth कीबोर्ड + ट्रैकपैड** में बदलें और किसी भी Bluetooth HID (Human Interface Device) का समर्थन करने वाले डिवाइस को कंट्रोल करें — कंप्यूटर, टीवी, टैबलेट, गेम कंसोल। **टारगेट डिवाइस पर किसी सॉफ़्टवेयर या ड्राइवर की ज़रूरत नहीं।**

- एक ही Flutter codebase → Android (APK) + iOS (IPA)
- फ़ोन लेआउट (बाएँ/दाएँ बँटे कीज़ + बीच में ट्रैकपैड स्ट्रिप) और टैबलेट लेआउट (फुल-साइज़ कीबोर्ड + ऊपर ट्रैकपैड)
- बहुभाषी लेआउट: QWERTY (अंग्रेज़ी/फ़्रेंच/जर्मन/स्पेनिश), **जुयिन (दाचेन व्यवस्था)**, **कांगजी (24 रैडिकल)**
- थीम: iOS स्टाइल, Material You स्टाइल, कस्टम थीम एडिटर
- हर की दबाने पर हैप्टिक फ़ीडबैक
- BLE के ऊपर Bluetooth HID (HOGP) — टारगेट पर शून्य सॉफ़्टवेयर

## यह कैसे काम करता है

आपका डिवाइस BLE के माध्यम से एक मानक Bluetooth HID कीबोर्ड + माउस (HOGP प्रोफ़ाइल) के रूप में विज्ञापित होता है। **टारगेट डिवाइस का OS/IME** इसे एक सामान्य Bluetooth कीबोर्ड की तरह देखता है — इसीलिए चीनी इनपुट "मुफ़्त" में काम करता है: KeyLink पोज़िशनल HID कीकोड भेजता है (जैसे US कीबोर्ड की Q position वाली key), और अक्षरों का संयोजन टारगेट डिवाइस का जुयिन/कांगजी IME करता है।

## आवश्यकताएँ

| | कंट्रोलर डिवाइस (KeyLink चलाता है) | टारगेट डिवाइस |
|---|---|---|
| OS | Android 9+ (Bluetooth HID Device API) या iOS 13+ | कोई भी OS जिसमें Bluetooth HID हो |
| नोट्स | कुछ ROMs HID Device profile हटा देती हैं → [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) देखें | Windows / macOS / Linux / iOS / iPadOS / Android / स्मार्ट टीवी |

## बिल्ड

```bash
flutter pub get
flutter run            # जुड़े डिवाइस पर
flutter test           # यूनिट + widget टेस्ट
flutter analyze        # ज़ीरो-इश्यू पॉलिसी, CI में लागू
```

APK/IPA बिल्ड GitHub Actions पर चलते हैं ([.github/workflows/ci.yml](.github/workflows/ci.yml), मैन्युअल ट्रिगर)। पूरी पाइपलाइन [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) में है।

## प्रोजेक्ट संरचना

```
lib/
  core/hid/            HID एन्कोडर + सिंगल-सोर्स रिपोर्ट डेस्क्रिप्टर
  core/haptics/        HapticsCoordinator (प्लेटफ़ॉर्म वाइब्रेशन)
  core/settings/        सेटिंग्स रिपॉज़िटरी, थीम tokens/presets/store
  input/                लेआउट इंजन, बिल्ट-इन लेआउट (qwerty/जुयिन/कांगजी…)
  transport/            HidTransport इंटरफ़ेस + channel/fake implementations
  ui/                  कीबोर्ड व्यू, ट्रैकपैड, होम, unsupported स्क्रीन
  l10n/                zh-TW / en स्ट्रिंग्स (टेस्ट से समरूपता लागू)
tool/
  gen_native_descriptors.dart  Kotlin + Swift HID डेस्क्रिप्टर रीजनरेट करता है
test/                  यूनिट, widget और नेटिव-सिंक टेस्ट
```

## दस्तावेज़

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — डिज़ाइन और डेटा फ़्लो
- [docs/SECURITY.md](docs/SECURITY.md) — थ्रेट मॉडल और स्वीकृत जोखिम
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — डिवाइस/ROM संगत्यता नोट्स
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) — डेवलपमेंट वर्कफ़्लो, CI, codegen नियम

## लाइसेंस

MIT — [LICENSE](LICENSE) देखें।