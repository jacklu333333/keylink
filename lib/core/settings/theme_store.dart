import 'dart:convert';

import 'theme_tokens.dart';

/// Serializes [ThemeTokens] to/from user-shareable JSON (spec §5.5:
/// "主題檔可匯出匯入分享").
///
/// All parse failures surface as [ThemeValidationFailure] — importing a
/// garbage or hand-edited file must never crash the app (Review Focus #5).
class ThemeStore {
  const ThemeStore();

  /// Encodes tokens to pretty JSON.
  String exportJson(ThemeTokens tokens) {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(tokens.toJson());
  }

  /// Decodes and validates JSON produced by [exportJson] (or hand-written).
  /// Throws [ThemeValidationFailure] on malformed input.
  ThemeTokens importJson(String source) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (e) {
      throw ThemeValidationFailure('not valid JSON: ${e.message}');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const ThemeValidationFailure('theme file must be a JSON object');
    }
    return ThemeTokens.fromJson(decoded);
  }
}
