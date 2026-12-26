**اللغة:** [English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Русский](README.ru.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Indonesia](README.id.md) | [Türkçe](README.tr.md) | [Tiếng Việt](README.vi.md) | [ไทย](README.th.md)

# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

يحوّل هاتفك أو جهازك اللوحي القديم إلى **لوحة مفاتيح + لوحة لمس بلوتوث (BLE)** للتحكم في أي جهاز يدعم Bluetooth HID (Human Interface Device) — الحواسيب، وأجهزة التلفاز، والأجهزة اللوحية، وأجهزة الألعاب. **لا حاجة لأي تطبيق أو تعريف على الجهاز الهدف.**

- قاعدة كود Flutter واحدة ← Android (APK) + iOS (IPA)
- تخطيط الهاتف (مفاتيح مقسمة يمين/يسار + شريط لوحة لمس في الوسط) وتخطيط الجهاز اللوحي (لوحة مفاتيح كاملة + لوحة لمس في الأعلى)
- تخطيطات متعددة اللغات: QWERTY (إنجليزي/فرنسي/ألماني/إسباني)، **تشوه-ين (ترتيب داتشن)**، **تسانغ-جيه (24 جذر)**
- السمات: نمط iOS، نمط Material You، ومحرر سمات مخصص
- ردود فعل لمسية (اهتزاز) عند كل ضغطة
- Bluetooth HID عبر BLE (HOGP) — صفر برمجيات على الجهاز الهدف

## كيف يعمل

يُبثّ جهازك عبر BLE كـ لوحة مفاتيح + فأرة Bluetooth HID قياسية (ملف HOGP). يتعامل **نظام تشغيل/محرك إدخال نصي (IME) الجهاز الهدف** معه كلوحة مفاتيح بلوتوث عادية تمامًا — ولهذا يعمل إدخال الصينيات «مجانًا»: يرسل KeyLink رموز مفاتيح HID حسب المواضع (مثلاً المفتاح الواقع في موضع Q على لوحة المفاتيح الأمريكية)، ثم يقوم IME تشوه-ين/تسانغ-جيه في الجهاز الهدف بتأليف الأحرف.

## المتطلبات

| | جهاز التحكم (يشغّل KeyLink) | الجهاز الهدف |
|---|---|---|
| النظام | Android 9+ (Bluetooth HID Device API) أو iOS 13+ | أي نظام يدعم Bluetooth HID |
| ملاحظات | تزيل بعض ROMات ملف HID Device → انظر [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) | Windows / macOS / Linux / iOS / iPadOS / Android / تلفاز ذكي |

## البناء

```bash
flutter pub get
flutter run            # على جهاز متصل
flutter test           # اختبارات وحدة + widget
flutter analyze        # سياسة صفر مشاكل، مفروضة في CI
```

تُبنى حزم APK/IPA عبر GitHub Actions ([.github/workflows/ci.yml](.github/workflows/ci.yml)، تشغيل يدوي). التفاصيل الكاملة في [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md).

## بنية المشروع

```
lib/
  core/hid/            مُرمِّزات HID + واصف التقرير (المصدر الوحيد)
  core/haptics/        HapticsCoordinator (اهتزاز المنصة)
  core/settings/       مستودع الإعدادات، رموز/قوالب/متجر السمات
  input/               محرك التخطيطات، التخطيطات المدمجة (qwerty/注音/倉頡…)
  transport/           واجهة HidTransport + تنفيذات channel/fake
  ui/                  عرض لوحة المفاتيح، لوحة اللمس، الشاشة الرئيسية، شاشة غير مدعومة
  l10n/                نصوص zh-TW / en (التناظر مفروض بالاختبارات)
tool/
  gen_native_descriptors.dart  يعيد توليد واصفات HID لـ Kotlin + Swift
test/                  اختبارات وحدة وwidget ومزامنة أصلية
```

## التوثيق

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — التصميم وتدفق البيانات
- [docs/SECURITY.md](docs/SECURITY.md) — نموذج التهديد والمخاطر المقبولة
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — ملاحظات توافق الأجهزة/ROM
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) — سير العمل، CI، قواعد توليد الشيفرة

## الترخيص

MIT — انظر [LICENSE](LICENSE).