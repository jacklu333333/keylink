import 'package:flutter_test/flutter_test.dart';
import 'package:keylink/input/layouts/builtin_layouts.dart';
import 'package:keylink/l10n/app_strings.dart';

void main() {
  test('zh-TW and en string tables have identical keys', () {
    expect(AppStrings.missingKeys('zh'), isEmpty);
    expect(AppStrings.missingKeys('en'), isEmpty);
    expect(AppStrings.allKeys.length, greaterThanOrEqualTo(30));
  });

  test('unknown keys fall back visibly (never silent)', () {
    const strings = AppStrings('zh');
    expect(strings.t('definitely.not.a.key'), 'definitely.not.a.key');
  });

  test('every layout dropdown id resolves to a real label (review M-2)', () {
    // The home-screen dropdown builds keys as 'layout.$id'; the id and the
    // string-table key must agree or the UI shows raw keys.
    final ids = BuiltinLayouts.all().keys.toList();
    expect(ids, isNotEmpty);
    for (final locale in <String>['zh', 'en']) {
      final strings = AppStrings(locale);
      for (final id in ids) {
        final label = strings.t('layout.$id');
        expect(label, isNot('layout.$id'),
            reason: '$locale layout.$id unresolved');
        expect(label, isNotEmpty);
      }
    }
  });
}
