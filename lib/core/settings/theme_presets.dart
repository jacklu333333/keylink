import 'package:flutter/painting.dart';

import 'theme_tokens.dart';

/// Built-in theme presets (spec §5.5 / user requirement: "接近 iOS 與
/// Android 原廠設定的審美，不要冷冰冰").
///
/// Presets are data, not code: each one is a [ThemeTokens] instance that the
/// user can further edit in the theme editor. Haptics preferences live in
/// [SettingsRepository], not in themes — appearance and behavior are separate.
class ThemePresets {
  const ThemePresets._();

  /// iOS-style: light, frosted, softly rounded keycaps — mirrors the look of
  /// the system keyboard on iOS (light appearance).
  static ThemeTokens iosStyle() => const ThemeTokens(
        name: 'iOS',
        background: Color(0xFFF2F2F7), // systemGray6
        keyBackground: Color(0xFFFFFFFF),
        keyPressed: Color(0xFFD1D1D6), // systemGray4
        accent: Color(0xFF007AFF), // systemBlue
        text: Color(0xFF000000),
        keyRadius: 8,
        keySpacing: 6,
        backgroundStyle: BackgroundStyle.blur,
        gradientEnd: Color(0xFFE5E5EA),
        animMs: 80,
        pressScale: 0.92,
      );

  /// Material You-style: dark surface with tonal elevation, M3 rounded keys —
  /// mirrors the look of Gboard/Samsung keyboard in dark mode.
  static ThemeTokens materialYou() => const ThemeTokens(
        name: 'Material You',
        background: Color(0xFF1C1B1F), // M3 dark surface
        keyBackground: Color(0xFF2B2930), // M3 dark surface container
        keyPressed: Color(0xFF45434C),
        accent: Color(0xFFD0BCFF), // M3 dark primary
        text: Color(0xFFE6E1E5), // M3 dark on-surface
        keyRadius: 12,
        keySpacing: 4,
        backgroundStyle: BackgroundStyle.solid,
        gradientEnd: Color(0xFF211F26),
        animMs: 100,
        pressScale: 0.94,
      );

  /// Neutral starting point for user-created custom themes.
  static ThemeTokens custom() => const ThemeTokens(
        name: 'Custom',
        background: Color(0xFF101418),
        keyBackground: Color(0xFF1E242B),
        keyPressed: Color(0xFF2E3A44),
        accent: Color(0xFF4FC3F7),
        text: Color(0xFFECEFF1),
        keyRadius: 10,
        keySpacing: 5,
        backgroundStyle: BackgroundStyle.gradient,
        gradientEnd: Color(0xFF0A0D10),
        animMs: 90,
        pressScale: 0.93,
      );

  /// macOS-style: light Apple palette — near-white canvas, white keys, blue
  /// accent — mirrors the look of the macOS system keyboard (light appearance).
  static ThemeTokens macOsStyle() => const ThemeTokens(
        name: 'macOS',
        background: Color(0xFFF5F5F7),
        keyBackground: Color(0xFFFFFFFF),
        keyPressed: Color(0xFFE3E3E8),
        accent: Color(0xFF0071E3), // macOS blue
        text: Color(0xFF1D1D1F),
        keyRadius: 11,
        keySpacing: 7,
        backgroundStyle: BackgroundStyle.solid,
        gradientEnd: Color(0xFFEBEBF0),
        animMs: 80,
        pressScale: 0.95,
      );

  /// All presets, keyed by stable id (used by the settings UI).
  static Map<String, ThemeTokens> all() => <String, ThemeTokens>{
        'ios': iosStyle(),
        'materialYou': materialYou(),
        'macOs': macOsStyle(),
        'custom': custom(),
      };
}
