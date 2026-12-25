import 'package:flutter/painting.dart';

/// Background rendering style for the keyboard area.
enum BackgroundStyle { solid, gradient, blur }

/// Thrown when user-provided theme data fails validation.
///
/// Spec §7 / Review Focus #5: importing a garbage or hand-edited theme file
/// must surface a typed failure — never crash, never silently accept junk.
class ThemeValidationFailure implements Exception {
  const ThemeValidationFailure(this.message);

  final String message;

  @override
  String toString() => 'ThemeValidationFailure: $message';
}

/// The complete, serializable appearance contract of the app (spec §5.5).
///
/// Everything visual is a token: themes are data, not code. Presets
/// (iOS-style, Material You-style) and user-created custom themes are all
/// just [ThemeTokens] instances serialized to JSON.
class ThemeTokens {
  const ThemeTokens({
    required this.name,
    required this.background,
    required this.keyBackground,
    required this.keyPressed,
    required this.accent,
    required this.text,
    required this.keyRadius,
    required this.keySpacing,
    required this.backgroundStyle,
    required this.gradientEnd,
    required this.animMs,
    required this.pressScale,
    required this.hapticEnabled,
    required this.hapticIntensity,
  });

  /// Human-readable theme name (not translated; user-visible in settings).
  final String name;

  // --- Colors (stored/serialized as '#RRGGBB') ---
  final Color background;
  final Color keyBackground;
  final Color keyPressed;
  final Color accent;
  final Color text;

  // --- Geometry ---
  /// Key corner radius in logical pixels (0 = square, 40 = fully rounded).
  final double keyRadius;

  /// Gap between keys in logical pixels.
  final double keySpacing;

  // --- Background rendering ---
  final BackgroundStyle backgroundStyle;

  /// Second color for [BackgroundStyle.gradient].
  final Color gradientEnd;

  // --- Motion ---
  /// Key press animation duration in milliseconds (0 = instant).
  final int animMs;

  /// Key scale factor while pressed (0.8 = shrinks to 80%).
  final double pressScale;

  // --- Haptics ---
  final bool hapticEnabled;

  /// 0.0 (off) … 1.0 (maximum) — scales platform haptic strength where the
  /// platform supports it; Android vibration intensity is set directly.
  final double hapticIntensity;

  /// Parses a '#RRGGBB' or '#RRGGBBAA' string; throws [ThemeValidationFailure]
  /// on malformed input.
  static Color parseColor(String value) {
    final hex = value.replaceFirst('#', '');
    if (hex.length != 6 && hex.length != 8) {
      throw ThemeValidationFailure('invalid color "$value" (want #RRGGBB)');
    }
    final parsed = int.tryParse(hex, radix: 16);
    if (parsed == null) {
      throw const ThemeValidationFailure('invalid color');
    }
    return Color(hex.length == 6 ? (0xFF000000 | parsed) : parsed);
  }

  static String encodeColor(Color color) {
    final argb = color.toARGB32();
    if (((argb >> 24) & 0xFF) == 0xFF) {
      return '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}'.toUpperCase();
    }
    return '#${argb.toRadixString(16).padLeft(8, '0')}'.toUpperCase();
  }

  static BackgroundStyle parseBackgroundStyle(String value) {
    switch (value) {
      case 'solid':
        return BackgroundStyle.solid;
      case 'gradient':
        return BackgroundStyle.gradient;
      case 'blur':
        return BackgroundStyle.blur;
      default:
        throw ThemeValidationFailure('invalid backgroundStyle "$value"');
    }
  }

  static String encodeBackgroundStyle(BackgroundStyle style) {
    switch (style) {
      case BackgroundStyle.solid:
        return 'solid';
      case BackgroundStyle.gradient:
        return 'gradient';
      case BackgroundStyle.blur:
        return 'blur';
    }
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'background': encodeColor(background),
        'keyBackground': encodeColor(keyBackground),
        'keyPressed': encodeColor(keyPressed),
        'accent': encodeColor(accent),
        'text': encodeColor(text),
        'keyRadius': keyRadius,
        'keySpacing': keySpacing,
        'backgroundStyle': encodeBackgroundStyle(backgroundStyle),
        'gradientEnd': encodeColor(gradientEnd),
        'animMs': animMs,
        'pressScale': pressScale,
        'hapticEnabled': hapticEnabled,
        'hapticIntensity': hapticIntensity,
      };

  /// Validates and builds tokens from decoded JSON. Throws
  /// [ThemeValidationFailure] on anything malformed — callers must catch.
  factory ThemeTokens.fromJson(Map<String, dynamic> json) {
    String color(String key) {
      final v = json[key];
      if (v is! String) throw ThemeValidationFailure('$key must be a String');
      return v;
    }

    double number(String key, double min, double max) {
      final v = json[key];
      if (v is! num) throw ThemeValidationFailure('$key must be a number');
      final d = v.toDouble();
      if (d < min || d > max) {
        throw ThemeValidationFailure('$key must be in [$min, $max]');
      }
      return d;
    }

    int integer(String key, int min, int max) {
      final v = json[key];
      if (v is! int || v < min || v > max) {
        throw ThemeValidationFailure('$key must be an int in [$min, $max]');
      }
      return v;
    }

    final name = json['name'];
    if (name is! String || name.isEmpty) {
      throw const ThemeValidationFailure('name must be a non-empty String');
    }
    final hapticEnabled = json['hapticEnabled'];
    if (hapticEnabled is! bool) {
      throw const ThemeValidationFailure('hapticEnabled must be a bool');
    }

    return ThemeTokens(
      name: name,
      background: parseColor(color('background')),
      keyBackground: parseColor(color('keyBackground')),
      keyPressed: parseColor(color('keyPressed')),
      accent: parseColor(color('accent')),
      text: parseColor(color('text')),
      keyRadius: number('keyRadius', 0, 40),
      keySpacing: number('keySpacing', 0, 20),
      backgroundStyle: parseBackgroundStyle(color('backgroundStyle')),
      gradientEnd: parseColor(color('gradientEnd')),
      animMs: integer('animMs', 0, 1000),
      pressScale: number('pressScale', 0.5, 1.0),
      hapticEnabled: hapticEnabled,
      hapticIntensity: number('hapticIntensity', 0, 1),
    );
  }
}