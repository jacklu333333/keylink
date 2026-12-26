**Ngôn ngữ:** [English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Русский](README.ru.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Indonesia](README.id.md) | [Türkçe](README.tr.md) | [Tiếng Việt](README.vi.md) | [ไทย](README.th.md)

# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

Biến điện thoại hoặc máy tính bảng cũ thành **bàn phím + trackpad Bluetooth** để điều khiển mọi thiết bị hỗ trợ Bluetooth HID (Human Interface Device) qua BLE — máy tính, TV, máy tính bảng, máy chơi game. **Thiết bị đích không cần bất kỳ phần mềm hay driver nào.**

- Một cơ sở mã Flutter duy nhất → Android (APK) + iOS (IPA)
- Bố cục điện thoại (phím chia trái/phải + dải trackpad ở giữa) và máy tính bảng (bàn phím đầy đủ + trackpad phía trên)
- Bố cục đa ngôn ngữ: QWERTY (anh/Pháp/Đức/Tây Ban Nha), **Zhuyin (sắp xếp Dachen)**, **Cangjie (24 bộ thủ)**
- Giao diện: phong cách iOS, phong cách Material You và trình chỉnh sửa giao diện tùy chỉnh
- Phản hồi rung (haptic) mỗi lần nhấn phím
- Bluetooth HID trên BLE (HOGP) — không phần mềm trên thiết bị đích

## Cách hoạt động

Thiết bị của bạn phát quảng cáo là một bàn phím + chuột Bluetooth HID tiêu chuẩn qua BLE (profile HOGP). **Hệ điều hành/IME của thiết bị đích** xử lý nó như một bàn phím Bluetooth bình thường — đó là lý do nhập tiếng Trung hoạt động "miễn phí": KeyLink gửi mã phím HID theo vị trí (ví dụ phím ở vị trí Q trên bàn phím Mỹ), và IME Zhuyin/Cangjie trên thiết bị đích sẽ ghép chữ.

## Yêu cầu

| | Thiết bị điều khiển (chạy KeyLink) | Thiết bị đích |
|---|---|---|
| Hệ điều hành | Android 9+ (Bluetooth HID Device API) hoặc iOS 13+ | Bất kỳ hệ điều hành có Bluetooth HID |
| Ghi chú | Một số ROM xóa profile HID Device → xem [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) | Windows / macOS / Linux / iOS / iPadOS / Android / Smart TV |

## Build

```bash
flutter pub get
flutter run            # trên thiết bị đã kết nối
flutter test           # kiểm thử đơn vị + widget
flutter analyze        # chính sách không-lỗi, thực thi trong CI
```

Bản build APK/IPA chạy trên GitHub Actions ([.github/workflows/ci.yml](.github/workflows/ci.yml), kích hoạt thủ công). Quy trình đầy đủ trong [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md).

## Cấu trúc dự án

```
lib/
  core/hid/            Bộ mã hóa HID + mô tả báo cáo (nguồn duy nhất)
  core/haptics/        HapticsCoordinator (rung nền tảng)
  core/settings/       Kho cài đặt, theme tokens/presets/store
  input/               Bộ máy bố cục, bố cục tích hợp (qwerty/zhuyin/cangjie…)
  transport/            Giao diện HidTransport + triển khai channel/fake
  ui/                 View bàn phím, trackpad, trang chủ, màn hình không hỗ trợ
  l10n/                Chuỗi zh-TW / en (đối xứng do kiểm thử ép buộc)
tool/
  gen_native_descriptors.dart  tạo lại mô tả HID Kotlin + Swift
test/                  Kiểm thử đơn vị, widget và đồng bộ native
```

## Tài liệu

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — thiết kế và luồng dữ liệu
- [docs/SECURITY.md](docs/SECURITY.md) — mô hình mối đe dọa và rủi ro đã chấp nhận
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — ghi chú tương thích thiết bị/ROM
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) — quy trình phát triển, CI, quy tắc codegen

## Giấy phép

MIT — xem [LICENSE](LICENSE).