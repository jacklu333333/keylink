**언어:** [English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Português](README.pt.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Русский](README.ru.md) | [العربية](README.ar.md) | [हिन्दी](README.hi.md) | [Indonesia](README.id.md) | [Türkçe](README.tr.md) | [Tiếng Việt](README.vi.md) | [ไทย](README.th.md)

# KeyLink

[![CI](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml/badge.svg)](https://github.com/jacklu333333/keylink/actions/workflows/ci.yml)

낡은 스마트폰이나 태블릿을 **블루투스 키보드＋트랙패드**로 만들어 블루투스 HID(Human Interface Device)를 지원하는 모든 기기를 조작하세요 — 컴퓨터, TV, 태블릿, 게임 콘솔. **대상 기기에 별도의 앱이나 드라이버가 필요 없습니다.**

- 단일 Flutter 코드베이스 → Android(APK) + iOS(IPA)
- 폰 레이아웃(좌우 분할 키 + 중앙 트랙패드 스트립) 및 태블릿 레이아웃(전체 크기 키보드 + 상단 트랙패드)
- 다국어 레이아웃: QWERTY(영/불/독/스), **注音(다천식 배열)**, **倉頡(24 자근)**
- 테마: iOS 스타일, Material You 스타일, 커스텀 테마 에디터
- 모든 키 입력에 햅틱 피드백
- BLE 블루투스 HID(HOGP) — 대상 기기에는 소프트웨어 제로

## 작동 방식

이 기기가 BLE를 통해 표준 블루투스 HID 키보드 + 마우스(HOGP 프로파일)로 광고됩니다. **대상 기기의 OS/IME**가 이를 일반 블루투스 키보드처럼 다루며… — 그래서 중국어 입력이 "공짜"로 작동합니다: KeyLink는 위치 기반 HID 킥코드를 보내고(미국식 자판의 Q 키 위치 등), 문자 조합은 대상 기기의 注音/倉頡 IME가 수행합니다.

## 요구 사항

| | 조작 기기(KeyLink 실행) | 대상 기기 |
|---|---|---|
| OS | Android 9+(BLE HID Device API) 또는 iOS 13+ | 블루투스 HID를 지원하는 모든 OS |
| 참고 | 일부 ROM은 HID Device profile 제거 → [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) 참조 | Windows / macOS / Linux / iOS / iPadOS / Android / 스마트 TV |

## 빌드

```bash
flutter pub get
flutter run            # 연결된 기기에서 실행
flutter test           # 단위 + widget 테스트
flutter analyze        # 제로 이슈 정책, CI에서 강제
```

APK/IPA 빌드는 GitHub Actions에서 실행됩니다([.github/workflows/ci.yml](.github/workflows/ci.yml), 수동 트리거). 빌드 파이프라인 상세는 [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) 참조.

## 프로젝트 구조

```
lib/
  core/hid/            HID 인코더 + 단일 소스 리포트 서술자
  core/haptics/        HapticsCoordinator(.platform 진동)
  core/settings/        설정 저장소, 테마 tokens/presets/store
  input/                레이아웃 엔진, 내장 레이아웃(qwerty/注音/倉頡…)
  transport/            HidTransport 인터페이스 + channel/fake 구현
  ui/                  키보드 뷰, 트랙패드, 홈, 미지원 화면
  l10n/                zh-TW / en 문자열(테스트로 대칭 강제)
tool/
  gen_native_descriptors.dart  Kotlin + Swift HID 서술자 재생성
test/                  단위, widget, 네이티브 동기화 테스트
```

## 문서

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — 설계 및 데이터 흐름
- [docs/SECURITY.md](docs/SECURITY.md) — 위협 모델 및 허용된 리스크
- [docs/COMPATIBILITY.md](docs/COMPATIBILITY.md) — 기기/ROM 호환성 참고
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) — 개발 워크플로, CI, 코드 생성 규칙

## 라이선스

MIT — [LICENSE](LICENSE) 참조.