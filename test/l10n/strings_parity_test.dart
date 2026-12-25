import 'package:flutter_test/flutter_test.dart';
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
}
