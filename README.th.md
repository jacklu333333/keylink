**ภาษา:** [English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Русский](README.ru.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Indonesia](README.id.md) | [Türkçe](README.tr.md) | [Tiếng Việt](README.vi.md) | [ไทย](README.th.md)

# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

เปลี่ยนโทรศัพท์หรือแท็บเล็ตเก่าให้กลายเป็น **คีย์บอร์ด + ทัชแพด Bluetooth** สำหรับควบคุมอุปกรณ์ใดก็ตามที่รองรับ Bluetooth HID (Human Interface Device) ผ่าน BLE — คอมพิวเตอร์ ทีวี แท็บเล็ต เครื่องเกม **อุปกรณ์ปลายทางไม่ต้องติดตั้งซอฟต์แวร์หรือไดรเวอร์ใด ๆ**

- โค้ดฐาน Flutter เดียว → Android (APK) + iOS (IPA)
- เรียงปุ่มโทรศัพท์ (ปุ่มแบ่งซ้าย/ขวา + แถวทัชแพดกลาง) และแท็บเล็ต (คีย์บอร์ดเต็มขนาด + ทัชแพดด้านบน)
- 레เอาต์หลายภาษา: QWERTY (อังกฤษ/ฝรั่งเศส/เยอรมัน/สเปน), **จูอิน (การจัดเรียง 다เฉิน)**, **倉頡 (24 radicals)**
- ธีม: สไตล์ iOS, สไตล์ Material You และตัวแก้ไขธีมที่กำหนดเอง
- การสั่นตอบกลับทุกครั้งที่กดปุ่ม
- Bluetooth HID บน BLE (HOGP) — ซอฟต์แวร์เป็นศูนย์บนอุปกรณ์ปลายทาง

## วิธีทำงาน

อุปกรณ์ของคุณประกาศตัวเป็นคีย์บอร์ด + เมาส์ Bluetooth HID มาตรฐานผ่าน BLE (โปรไฟล์ HOGP) **OS/IME ของอุปกรณ์ปลายทาง**จะปฏิบัติกับมันเหมือนคีย์บอร์ด Bluetooth ธรรมดา — นี่คือเหตุผลที่การพิมพ์ภาษาจีนทำงานได้ "ฟรี": KeyLink ส่งรหัสปุ่ม HID แบบตามตำแหน่ง (เช่นปุ่มที่ตำแหน่ง Q ของคีย์บอร์ด US) และ IME จูอิน/ฉางjie ของอุปกรณ์ปลายทางจะประกอบตัวอักษร

## ข้อกำหนด

| | อุปกรณ์ควบคุม (รัน KeyLink) | อุปกรณ์ปลายทาง |
|---|---|---|
| OS | Android 9+ (Bluetooth HID Device API) หรือ iOS 13+ | OS ใดก็ตามที่มี Bluetooth HID |
| หมายเหตุ | ROM บางตัวตัดโปรไฟล์ HID Device ออก → ดู [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) | Windows / macOS / Linux / iOS / iPadOS / Android / ทีวีอัจฉริยะ |

## การบิลด์

```bash
flutter pub get
flutter run            # บนอุปกรณ์ที่เชื่อมต่อ
flutter test           # เทสต์หน่วย + widget
flutter analyze        # นโยบายศูนย์ปัญหา บังคับใช้ใน CI
```

การบิลด์ APK/IPA รันบน GitHub Actions ([.github/workflows/ci.yml](.github/workflows/ci.yml), ทริกเกอร์ด้วยตนเอง)

ไปป์ไลน์เต็มใน [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md)

## โครงสร้างโปรเจกต์

```
lib/
  core/hid/            ตัวเข้ารหัส HID + ตัวอธิบายรายงาน (แหล่งเดียว)
  core/haptics/        HapticsCoordinator (การสั่นของแพลตฟอร์ม)
  core/settings/        ที่เก็บการตั้งค่า, ธีม tokens/presets/store
  input/                เครื่องเล่นเลเอาต์, เลเอาต์ในตัว (qwerty/จูอิน/倉頡…)
  transport/            ส่วนติดต่อ HidTransport + การimplement channel/fake
  ui/                  มุมมองคีย์บอร์ด, ทัชแพด, หน้าแรก, หน้าที่ไม่รองรับ
  l10n/                สตริง zh-TW / en (ความสมมาตรบังคับด้วยเทสต์)
tool/
  gen_native_descriptors.dart สร้างตัวอธิบาย HID ของ Kotlin + Swift ใหม่
test/                  เทสต์หน่วย, widget และซิงก์เนทีฟ
```

## เอกสาร

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — การออกแบบและการไหลของข้อมูล
- [docs/SECURITY.md](docs/SECURITY.md) — โมเดลภัยคุกคามและความเสี่ยงที่ยอมรับ
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — หมายเหตุความเข้ากันได้ของอุปกรณ์/ROM
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) —ขั้นตอนการทำงาน, CI, กฎ codegen

## สัญญาอนุญาต

MIT — ดู [LICENSE](LICENSE)