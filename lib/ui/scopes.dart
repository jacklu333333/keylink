import 'package:material_ui/material_ui.dart';

import '../core/settings/theme_tokens.dart';
import '../l10n/app_strings.dart';

/// Exposes the active [ThemeTokens] to the widget tree (spec §5.5).
class ThemeScope extends InheritedWidget {
  const ThemeScope({
    super.key,
    required this.tokens,
    required this.strings,
    required super.child,
  });

  final ThemeTokens tokens;
  final AppStrings strings;

  static ThemeScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    assert(scope != null, 'ThemeScope not found in widget tree');
    return scope!;
  }

  @override
  bool updateShouldNotify(ThemeScope oldWidget) =>
      tokens != oldWidget.tokens || strings != oldWidget.strings;
}
