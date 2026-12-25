# Contributing to KeyLink

## Dev environment

- Flutter **stable** (this repo is developed on 3.50.x / Dart 3.14).
- `flutter pub get`
- Run the gate locally before pushing — CI enforces all three:

```bash
dart format lib test tool          # CI fails on unformatted code
flutter analyze                   # zero issues policy
flutter test                      # all tests must pass
```

## Ground rules

1. **Zero-issue analyzer.** `flutter analyze` must stay clean; CI runs it.
2. **Formatting.** `dart format` is enforced by CI.
3. **HID descriptor is single-source.** Edit
   `lib/core/hid/report_descriptor.dart`, then run:

   ```bash
   dart run tool/gen_native_descriptors.dart
   ```

   This regenerates the Kotlin and Swift copies. `test/native/native_sync_test.dart`
   fails if the natives drift. **Never hand-edit the generated native files.**
4. **String parity.** `lib/l10n/app_strings.dart` holds zh-TW and en maps; a
   test enforces identical key sets. Add every new string to **both** maps.
5. **Tests first for logic.** Encoders, layouts, theme validation and transport
   contracts have unit tests; UI changes need widget tests using `FakeTransport`.
6. **Traditional Chinese (zh-TW)** for user-facing Chinese strings — never
   Simplified Chinese, never HK-style phrasing.

## Commit style

Conventional commits: `feat:`, `fix:`, `docs:`, `test:`, `refactor:`, `chore:`.
One logical change per commit; keep the tree green (`flutter test` passes) at
every commit.

## CI

`.github/workflows/ci.yml` runs on every push/PR to `main`:

- format check → analyze → tests → debug APK build (artifact upload)

Release builds (signed APK, IPA) are documented in the release workflow added
with the first tagged release.

## Native code

- Android: `android/app/src/main/kotlin/tw/keylink/app/` — Kotlin, min SDK per
  `android/app/build.gradle.kts`. The BLE HID device profile requires Android 9+.
- iOS: `ios/Runner/*.swift` — `CBPeripheralManager`-based HOGP peripheral.
  Native compilation is verified by GitHub Actions (macOS runner for iOS).

## Reporting bugs

Include: device model, Android/iOS version, ROM (if Android), target device,
and the output of the capability screen (supported / unsupported / denied).