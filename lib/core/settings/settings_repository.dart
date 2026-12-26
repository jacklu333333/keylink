import 'package:shared_preferences/shared_preferences.dart';

import 'theme_presets.dart';
import 'theme_tokens.dart';
import 'theme_store.dart';

/// Persisted user settings: layout, theme, haptics, form factor.
///
/// Two implementations: [PrefsSettingsRepository] (production, backed by
/// shared_preferences) and [InMemorySettingsRepository] (tests / platforms
/// without preferences). Theme JSON validation lives in [ThemeStore]; an
/// invalid stored theme always falls back to the iOS preset — never a crash.
abstract class SettingsRepository {
  String get layoutId;

  Future<void> setLayoutId(String id);

  ThemeTokens get theme;

  Future<void> setTheme(ThemeTokens tokens);

  bool get hapticsEnabled;

  Future<void> setHapticsEnabled(bool enabled);

  double get hapticIntensity;

  Future<void> setHapticIntensity(double intensity);

  /// 'phone' / 'tablet', or null = auto-detect from screen width.
  String? get modeOverride;

  Future<void> setModeOverride(String? mode);

  /// Last connected host id (Android MAC / iOS UUID), or null = no memory.
  /// Drives the Touch Bar's reconnect button on Android (Review Focus #3).
  String? get lastDeviceId;

  Future<void> setLastDeviceId(String? id);

  Future<void> clear();
}

ThemeTokens _decodeTheme(String? json) {
  if (json == null) return ThemePresets.iosStyle();
  try {
    return const ThemeStore().importJson(json);
  } on ThemeValidationFailure {
    return ThemePresets.iosStyle();
  }
}

/// Production implementation backed by [SharedPreferences].
class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _kLayoutId = 'layout_id';
  static const _kThemeJson = 'theme_json';
  static const _kHapticsEnabled = 'haptics_enabled';
  static const _kHapticIntensity = 'haptic_intensity';
  static const _kModeOverride = 'mode_override';
  static const _kLastDeviceId = 'last_device_id';

  @override
  String get layoutId => _prefs.getString(_kLayoutId) ?? 'qwerty_en';

  @override
  Future<void> setLayoutId(String id) => _prefs.setString(_kLayoutId, id);

  @override
  ThemeTokens get theme => _decodeTheme(_prefs.getString(_kThemeJson));

  @override
  Future<void> setTheme(ThemeTokens tokens) =>
      _prefs.setString(_kThemeJson, const ThemeStore().exportJson(tokens));

  @override
  bool get hapticsEnabled => _prefs.getBool(_kHapticsEnabled) ?? true;

  @override
  Future<void> setHapticsEnabled(bool enabled) =>
      _prefs.setBool(_kHapticsEnabled, enabled);

  @override
  double get hapticIntensity => _prefs.getDouble(_kHapticIntensity) ?? 0.5;

  @override
  Future<void> setHapticIntensity(double intensity) =>
      _prefs.setDouble(_kHapticIntensity, intensity.clamp(0.0, 1.0));

  @override
  String? get modeOverride => _prefs.getString(_kModeOverride);

  @override
  Future<void> setModeOverride(String? mode) => mode == null
      ? _prefs.remove(_kModeOverride)
      : _prefs.setString(_kModeOverride, mode);

  @override
  String? get lastDeviceId => _prefs.getString(_kLastDeviceId);

  @override
  Future<void> setLastDeviceId(String? id) => id == null
      ? _prefs.remove(_kLastDeviceId)
      : _prefs.setString(_kLastDeviceId, id);

  @override
  Future<void> clear() => _prefs.clear();
}

/// Volatile implementation for tests and preference-less platforms.
class InMemorySettingsRepository implements SettingsRepository {
  final Map<String, Object?> _data = <String, Object?>{};

  @override
  String get layoutId => _data['layout_id'] as String? ?? 'qwerty_en';

  @override
  Future<void> setLayoutId(String id) async => _data['layout_id'] = id;

  @override
  ThemeTokens get theme => _decodeTheme(_data['theme_json'] as String?);

  @override
  Future<void> setTheme(ThemeTokens tokens) async =>
      _data['theme_json'] = const ThemeStore().exportJson(tokens);

  @override
  bool get hapticsEnabled => _data['haptics_enabled'] as bool? ?? true;

  @override
  Future<void> setHapticsEnabled(bool enabled) async =>
      _data['haptics_enabled'] = enabled;

  @override
  double get hapticIntensity => _data['haptic_intensity'] as double? ?? 0.5;

  @override
  Future<void> setHapticIntensity(double intensity) async =>
      _data['haptic_intensity'] = intensity.clamp(0.0, 1.0);

  @override
  String? get modeOverride => _data['mode_override'] as String?;

  @override
  Future<void> setModeOverride(String? mode) async =>
      _data['mode_override'] = mode;

  @override
  String? get lastDeviceId => _data['last_device_id'] as String?;

  @override
  Future<void> setLastDeviceId(String? id) async =>
      _data['last_device_id'] = id;

  @override
  Future<void> clear() async => _data.clear();
}
