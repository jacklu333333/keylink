import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/settings/theme_presets.dart';
import '../core/settings/theme_tokens.dart';
import 'theme_store.dart';

/// Typed, persisted user settings (layout, theme, haptics, form factor).
///
/// Storage is [SharedPreferences]; the [ThemeStore] handles theme JSON
/// validation so importing a user theme file can never crash the app.
class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _kLayoutId = 'layout_id';
  static const _kThemeJson = 'theme_json';
  static const _kHzapicsEnabled = 'haptics_enabled';
  static const _kHzapticIntensity = 'haptic_intensity';
  static const _kModeOverride = 'mode_override'; // 'phone' | 'tablet' | absent

  /// Keyboard layout id (e.g. 'zhuyin'). Falls back to 'qwerty_en'.
  String get layoutId => _prefs.getString(_kLayoutId) ?? 'qwerty_en';

  Future<void> setLayoutId(String id) => _prefs.setString(_kLayoutId, id);

  /// Active theme; falls back to the iOS-style preset when unset or invalid.
  ThemeTokens get theme {
    final json = _prefs.getString(_kThemeJson);
    if (json == null) return ThemePresets.iosStyle();
    try {
      return const ThemeStore().importJson(json);
    } on ThemeValidationFailure {
      return ThemePresets.iosStyle();
    }
  }

  Future<void> setTheme(ThemeTokens tokens) =>
      _prefs.setString(_kThemeJson, const ThemeStore().exportJson(tokens));

  bool get hapticsEnabled => _prefs.getBool(_kHzapicsEnabled) ?? true;

  Future<void> setHapticsEnabled(bool enabled) =>
      _prefs.setBool(_kHzapicsEnabled, enabled);

  double get hapticIntensity => _prefs.getDouble(_kHzapticIntensity) ?? 0.5;

  Future<void> setHapticIntensity(double intensity) =>
      _prefs.setDouble(_kHzapticIntensity, intensity.clamp(0.0, 1.0));

  /// 'phone' / 'tablet', or null = auto-detect from screen width.
  String? get modeOverride => _prefs.getString(_kModeOverride);

  Future<void> setModeOverride(String? mode) => mode == null
      ? _prefs.remove(_kModeOverride)
      : _prefs.setString(_kModeOverride, mode);

  /// Wipes all settings (used by the "reset" action and by tests).
  Future<void> clear() => _prefs.clear();
}

/// Encodes/decodes the settings blob for import/export sharing (future use).
String settingsToJson(Map<String, Object?> settings) =>
    jsonEncode(settings);