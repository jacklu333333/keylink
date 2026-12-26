import 'package:flutter_test/flutter_test.dart';
import 'package:keylink/core/settings/theme_presets.dart';
import 'package:keylink/core/settings/theme_store.dart';
import 'package:keylink/core/settings/theme_tokens.dart';

void main() {
  group('ThemeStore round-trip', () {
    test('export then import yields equal tokens', () {
      const store = ThemeStore();
      for (final preset in ThemePresets.all().values) {
        final json = store.exportJson(preset);
        final restored = store.importJson(json);
        expect(restored.name, preset.name);
        expect(restored.keyRadius, preset.keyRadius);
        expect(restored.keySpacing, preset.keySpacing);
        expect(restored.animMs, preset.animMs);
        expect(restored.pressScale, preset.pressScale);
        expect(restored.backgroundStyle, preset.backgroundStyle);
        expect(restored.background.toARGB32(), preset.background.toARGB32());
        expect(
            restored.keyBackground.toARGB32(), preset.keyBackground.toARGB32());
      }
    });
  });

  group('ThemeStore validation (Review Focus #5)', () {
    const store = ThemeStore();

    test('malformed JSON throws ThemeValidationFailure, never crashes', () {
      expect(() => store.importJson('{not json'),
          throwsA(isA<ThemeValidationFailure>()));
      expect(
          () => store.importJson('[]'), throwsA(isA<ThemeValidationFailure>()));
      expect(
          () => store.importJson(''), throwsA(isA<ThemeValidationFailure>()));
    });

    test('wrong-typed fields are rejected', () {
      final good = store.importJson(store.exportJson(ThemePresets.iosStyle()));
      expect(good.name, 'iOS');
      expect(
        () => store.importJson(store
            .exportJson(ThemePresets.iosStyle())
            .replaceFirst('"iOS"', '42')),
        throwsA(isA<ThemeValidationFailure>()),
      );
    });

    test('out-of-range values are rejected', () {
      final tokens = ThemePresets.iosStyle();
      final json = store.exportJson(tokens);
      // keyRadius out of [0, 40]
      expect(
        () => store
            .importJson(json.replaceFirst('"keyRadius": 8', '"keyRadius": 99')),
        throwsA(isA<ThemeValidationFailure>()),
      );
      // animMs out of [0, 1000]
      expect(
        () => store
            .importJson(json.replaceFirst('"animMs": 80', '"animMs": 5000')),
        throwsA(isA<ThemeValidationFailure>()),
      );
    });

    test('invalid color strings are rejected', () {
      final json = store.exportJson(ThemePresets.iosStyle());
      expect(
        () => store.importJson(json.replaceFirst('#F2F2F7', '#GGGGGG')),
        throwsA(isA<ThemeValidationFailure>()),
      );
    });

    test('invalid backgroundStyle is rejected', () {
      final json = store.exportJson(ThemePresets.iosStyle());
      expect(
        () => store.importJson(json.replaceFirst('"blur"', '"sparkles"')),
        throwsA(isA<ThemeValidationFailure>()),
      );
    });
  });

  group('ThemeTokens colors', () {
    test('parseColor handles #RRGGBB and #RRGGBBAA', () {
      expect(ThemeTokens.parseColor('#FF0000').toARGB32(), 0xFFFF0000);
      expect(ThemeTokens.parseColor('#80FF0000').toARGB32(), 0x80FF0000);
    });

    test('encodeColor is stable for round-trip', () {
      final tokens = ThemePresets.materialYou();
      expect(ThemeTokens.encodeColor(tokens.accent), '#D0BCFF');
      expect(ThemeTokens.parseColor(ThemeTokens.encodeColor(tokens.accent)),
          tokens.accent);
    });
  });

  group('Presets', () {
    test('iOS preset matches the frosted, softly-rounded look', () {
      final ios = ThemePresets.iosStyle();
      expect(ios.backgroundStyle, BackgroundStyle.blur);
      expect(ios.keyRadius, greaterThanOrEqualTo(5));
      expect(ios.name, 'iOS');
    });

    test('Material You preset is dark with M3 rounding', () {
      final m3 = ThemePresets.materialYou();
      expect(m3.backgroundStyle, BackgroundStyle.solid);
      expect(m3.keyRadius, greaterThanOrEqualTo(8));
      expect(m3.text.toARGB32(), 0xFFE6E1E5);
    });

    test('custom preset is a valid gradient theme', () {
      final custom = ThemePresets.custom();
      expect(custom.backgroundStyle, BackgroundStyle.gradient);
      expect(custom.name, 'Custom');
    });
  });

  group('macOS preset (Task 1)', () {
    test('macOsStyle has Apple-light values and is registered', () {
      final mac = ThemePresets.macOsStyle();
      expect(mac.name, 'macOS');
      expect(mac.background.toARGB32(), 0xFFF5F5F7);
      expect(mac.keyBackground.toARGB32(), 0xFFFFFFFF);
      expect(mac.accent.toARGB32(), 0xFF0071E3);
      expect(mac.text.toARGB32(), 0xFF1D1D1F);
      expect(ThemePresets.all().containsKey('macOs'), isTrue);
    });
  });
}
