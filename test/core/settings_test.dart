import 'package:flutter_test/flutter_test.dart';
import 'package:keylink/core/settings/settings_repository.dart';
import 'package:keylink/core/settings/theme_presets.dart';
import 'package:keylink/core/settings/theme_store.dart';
import 'package:keylink/core/settings/theme_tokens.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('PrefsSettingsRepository', () {
    setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

    test('defaults: qwerty_en layout, iOS theme, haptics on, auto mode',
        () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = PrefsSettingsRepository(prefs);
      expect(repo.layoutId, 'qwerty_en');
      expect(repo.theme.name, 'iOS');
      expect(repo.hapticsEnabled, isTrue);
      expect(repo.hapticIntensity, 0.5);
      expect(repo.modeOverride, isNull);
    });

    test('layout id round-trips', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = PrefsSettingsRepository(prefs);
      await repo.setLayoutId('zhuyin');
      expect(repo.layoutId, 'zhuyin');
    });

    test('theme round-trips through JSON', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = PrefsSettingsRepository(prefs);
      final tokens = ThemePresets.materialYou();
      await repo.setTheme(tokens);
      final restored = repo.theme;
      expect(restored.name, tokens.name);
      expect(restored.keyRadius, tokens.keyRadius);
      expect(restored.backgroundStyle, tokens.backgroundStyle);
    });

    test('corrupt stored theme falls back to the iOS preset (never crashes)',
        () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('theme_json', '{corrupt!!');
      final repo = PrefsSettingsRepository(prefs);
      expect(repo.theme.name, 'iOS');
    });

    test('haptics and mode override round-trip', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = PrefsSettingsRepository(prefs);
      await repo.setHapticsEnabled(false);
      await repo.setHapticIntensity(2.0); // clamped to 1.0
      await repo.setModeOverride('tablet');
      expect(repo.hapticsEnabled, isFalse);
      expect(repo.hapticIntensity, 1.0);
      expect(repo.modeOverride, 'tablet');
      await repo.setModeOverride(null);
      expect(repo.modeOverride, isNull);
    });

    test('clear wipes everything', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = PrefsSettingsRepository(prefs);
      await repo.setLayoutId('changjie');
      await repo.clear();
      expect(repo.layoutId, 'qwerty_en');
    });

    test('lastDeviceId round-trips and clear() wipes it', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = PrefsSettingsRepository(prefs);
      expect(repo.lastDeviceId, isNull);
      await repo.setLastDeviceId('AA:BB:CC:DD:EE:FF');
      expect(repo.lastDeviceId, 'AA:BB:CC:DD:EE:FF');
      await repo.clear();
      expect(repo.lastDeviceId, isNull);
    });
  });

  group('InMemorySettingsRepository mirrors the prefs contract', () {
    test('defaults and round-trips', () async {
      final repo = InMemorySettingsRepository();
      expect(repo.layoutId, 'qwerty_en');
      expect(repo.theme.name, 'iOS');
      expect(repo.hapticsEnabled, isTrue);
      await repo.setLayoutId('zhuyin');
      await repo.setTheme(ThemePresets.custom());
      await repo.setHapticsEnabled(false);
      await repo.setModeOverride('phone');
      expect(repo.layoutId, 'zhuyin');
      expect(repo.theme.name, 'Custom');
      expect(repo.hapticsEnabled, isFalse);
      expect(repo.modeOverride, 'phone');
      await repo.clear();
      expect(repo.layoutId, 'qwerty_en');
      expect(repo.modeOverride, isNull);
    });
  });

  group('ThemeStore through settings', () {
    test('exported JSON imports back identically', () {
      const store = ThemeStore();
      final tokens = ThemePresets.materialYou();
      expect(store.importJson(store.exportJson(tokens)).name, tokens.name);
      expect(() => store.importJson('not json'),
          throwsA(isA<ThemeValidationFailure>()));
    });
  });
}
