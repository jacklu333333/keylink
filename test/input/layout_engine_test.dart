import 'package:flutter_test/flutter_test.dart';
import 'package:keylink/core/hid/hid_usage.dart';
import 'package:keylink/input/layout_engine.dart';
import 'package:keylink/input/layouts/builtin_layouts.dart';

void main() {
  group('BuiltinLayouts', () {
    test('exposes all six built-in layouts', () {
      final layouts = BuiltinLayouts.all();
      expect(
          layouts.keys,
          containsAll(<String>[
            'qwerty_en',
            'azerty_fr',
            'qwertz_de',
            'qwerty_es',
            'zhuyin',
            'changjie',
          ]));
    });

    test('every layout has unique key ids and non-empty rows', () {
      for (final entry in BuiltinLayouts.all().entries) {
        final ids = <String>{};
        for (final row in entry.value.rows) {
          expect(row, isNotEmpty, reason: '${entry.key} has an empty row');
          for (final cap in row) {
            expect(ids.add(cap.id), isTrue,
                reason: 'duplicate key id ${cap.id} in ${entry.key}');
          }
        }
      }
    });

    test('layouts share the positional grid: same ids and usages', () {
      // All layouts must map the same positional id → same HID usage, so the
      // target OS layout (not our app) decides the character.
      final base = BuiltinLayouts.qwertyEn();
      for (final entry in BuiltinLayouts.all().entries) {
        final layout = entry.value;
        expect(layout.rows.length, base.rows.length, reason: entry.key);
        for (var r = 0; r < layout.rows.length; r++) {
          expect(layout.rows[r].length, base.rows[r].length,
              reason: '${entry.key} row $r');
          for (var c = 0; c < layout.rows[r].length; c++) {
            expect(layout.rows[r][c].id, base.rows[r][c].id,
                reason: '${entry.key} position ($r,$c)');
            expect(layout.rows[r][c].hidUsage, base.rows[r][c].hidUsage,
                reason: '${entry.key} position ($r,$c) usage');
          }
        }
      }
    });

    test('zhuyin uses the 大千式 standard arrangement', () {
      final zhuyin = BuiltinLayouts.zhuyin();
      // Number row: 1=ㄅ 2=ㄉ 3=ˇ 4=ˋ 5=ㄓ 6=ˊ 7=˙ 8=ㄚ 9=ㄞ 0=ㄢ -=ㄦ
      expect(zhuyin.cap('digit1')!.label, 'ㄅ');
      expect(zhuyin.cap('digit2')!.label, 'ㄉ');
      expect(zhuyin.cap('digit3')!.label, 'ˇ');
      expect(zhuyin.cap('digit5')!.label, 'ㄓ');
      expect(zhuyin.cap('digit8')!.label, 'ㄚ');
      expect(zhuyin.cap('digit0')!.label, 'ㄢ');
      expect(zhuyin.cap('minus')!.label, 'ㄦ');
      // Top row: Q=ㄆ W=ㄊ E=ㄍ R=ㄐ T=ㄔ Y=ㄗ U=ㄧ I=ㄛ O=ㄟ P=ㄣ
      expect(zhuyin.cap('q')!.label, 'ㄆ');
      expect(zhuyin.cap('w')!.label, 'ㄊ');
      expect(zhuyin.cap('e')!.label, 'ㄍ');
      expect(zhuyin.cap('r')!.label, 'ㄐ');
      expect(zhuyin.cap('t')!.label, 'ㄔ');
      expect(zhuyin.cap('y')!.label, 'ㄗ');
      expect(zhuyin.cap('u')!.label, 'ㄧ');
      expect(zhuyin.cap('i')!.label, 'ㄛ');
      expect(zhuyin.cap('o')!.label, 'ㄟ');
      expect(zhuyin.cap('p')!.label, 'ㄣ');
      // Home row: A=ㄇ S=ㄋ D=ㄎ F=㑑 G=ㄕ H=ㄘ J=ㄨ K=ㄜ L=ㄠ ;=ㄤ
      expect(zhuyin.cap('a')!.label, 'ㄇ');
      expect(zhuyin.cap('s')!.label, 'ㄋ');
      expect(zhuyin.cap('d')!.label, 'ㄎ');
      expect(zhuyin.cap('f')!.label, '㑑');
      expect(zhuyin.cap('g')!.label, 'ㄕ');
      expect(zhuyin.cap('h')!.label, 'ㄘ');
      expect(zhuyin.cap('j')!.label, 'ㄨ');
      expect(zhuyin.cap('k')!.label, 'ㄜ');
      expect(zhuyin.cap('l')!.label, 'ㄠ');
      expect(zhuyin.cap('semicolon')!.label, 'ㄤ');
      // Bottom row: Z=ㄈ X=ㄌ C=ㄏ V=ㄒ B=ㄖ N=ㄙ M=ㄩ ,=ㄝ .=ㄡ /=ㄥ
      expect(zhuyin.cap('z')!.label, 'ㄈ');
      expect(zhuyin.cap('x')!.label, 'ㄌ');
      expect(zhuyin.cap('c')!.label, 'ㄏ');
      expect(zhuyin.cap('v')!.label, 'ㄒ');
      expect(zhuyin.cap('b')!.label, 'ㄖ');
      expect(zhuyin.cap('n')!.label, 'ㄙ');
      expect(zhuyin.cap('m')!.label, 'ㄩ');
      expect(zhuyin.cap('comma')!.label, 'ㄝ');
      expect(zhuyin.cap('period')!.label, 'ㄡ');
      expect(zhuyin.cap('slash')!.label, 'ㄥ');
      // Space = tone 1.
      expect(zhuyin.cap('space')!.label, 'ˉ');
      // Usages stay positional (US grid): the target IME composes.
      expect(zhuyin.cap('q')!.hidUsage, HidUsage.q);
      expect(zhuyin.cap('digit1')!.hidUsage, HidUsage.digit1);
    });

    test('changjie maps the 24 radicals to letter positions', () {
      final cj = BuiltinLayouts.changjie();
      expect(cj.cap('a')!.label, '日');
      expect(cj.cap('b')!.label, '月');
      expect(cj.cap('c')!.label, '金');
      expect(cj.cap('d')!.label, '木');
      expect(cj.cap('e')!.label, '水');
      expect(cj.cap('f')!.label, '火');
      expect(cj.cap('g')!.label, '土');
      expect(cj.cap('h')!.label, '竹');
      expect(cj.cap('i')!.label, '戈');
      expect(cj.cap('j')!.label, '十');
      expect(cj.cap('k')!.label, '大');
      expect(cj.cap('l')!.label, '中');
      expect(cj.cap('m')!.label, '一');
      expect(cj.cap('n')!.label, '弓');
      expect(cj.cap('o')!.label, '人');
      expect(cj.cap('p')!.label, '心');
      expect(cj.cap('q')!.label, '手');
      expect(cj.cap('r')!.label, '口');
      expect(cj.cap('s')!.label, '尸');
      expect(cj.cap('t')!.label, '廿');
      expect(cj.cap('u')!.label, '山');
      expect(cj.cap('v')!.label, '女');
      expect(cj.cap('w')!.label, '田');
      expect(cj.cap('y')!.label, '卜');
      expect(cj.cap('x')!.label, '難');
      expect(cj.cap('z')!.label, '重');
      // Positional usages preserved.
      expect(cj.cap('q')!.hidUsage, HidUsage.q);
    });

    test('azerty swaps Q↔A and W↔Z labels but keeps positional usages', () {
      final az = BuiltinLayouts.azertyFr();
      expect(az.cap('q')!.label, 'a');
      expect(az.cap('a')!.label, 'q');
      expect(az.cap('w')!.label, 'z');
      expect(az.cap('z')!.label, 'w');
      // Usages unchanged (positional grid).
      expect(az.cap('q')!.hidUsage, HidUsage.q);
      expect(az.cap('a')!.hidUsage, HidUsage.a);
    });

    test('qwertz swaps Y↔Z and places German umlauts', () {
      final de = BuiltinLayouts.qwertzDe();
      expect(de.cap('y')!.label, 'z');
      expect(de.cap('z')!.label, 'y');
      expect(de.cap('semicolon')!.label, 'ö');
      expect(de.cap('quote')!.label, 'ä');
      expect(de.cap('leftBracket')!.label, 'ü');
      expect(de.cap('rightBracket')!.label, 'ß');
    });

    test('qwerty_es places ñ at the semicolon position', () {
      final es = BuiltinLayouts.qwertyEs();
      expect(es.cap('semicolon')!.label, 'ñ');
      expect(es.cap('q')!.label, 'q'); // letters match US positions
    });
  });

  group('LayoutEngine', () {
    test('press encodes the key\'s positional usage with no modifiers', () {
      final engine = LayoutEngine(BuiltinLayouts.qwertyEn());
      final report = engine.press('q');
      expect(report.length, 8);
      expect(report[0], 0x00); // no modifiers
      expect(report[1], HidUsage.q);
      expect(report.sublist(2).every((b) => b == 0), isTrue);
    });

    test('press ORs caller-provided modifiers into the modifier byte', () {
      final engine = LayoutEngine(BuiltinLayouts.qwertyEn());
      final report = engine.press('s', modifiers: {HidUsage.leftControl});
      expect(report[0], HidUsage.modifierBits[HidUsage.leftControl]);
      expect(report[1], HidUsage.s);
    });

    test('modifier keys signal via the modifier byte, not a keycode', () {
      final engine = LayoutEngine(BuiltinLayouts.qwertyEn());
      final report = engine.press('lShift');
      expect(report[0], HidUsage.modifierBits[HidUsage.leftShift]);
      expect(report.sublist(1).every((b) => b == 0), isTrue);
    });

    test('every isModifier cap is a real modifier usage (0xE0-0xE7)', () {
      // Review C-2: capsLock was misflagged as a modifier, which made every
      // press throw inside KeyboardReportEncoder.modifierByte. Guard the
      // invariant for all layouts, past and future.
      for (final entry in BuiltinLayouts.all().entries) {
        for (final row in entry.value.rows) {
          for (final cap in row) {
            if (cap.isModifier) {
              expect(HidUsage.modifierBits, contains(cap.hidUsage),
                  reason: '${entry.key}/${cap.id} flagged isModifier '
                      'with non-modifier usage 0x'
                      '${cap.hidUsage.toRadixString(16)}');
            }
          }
        }
      }
    });

    test('pressing an unknown key id throws ArgumentError', () {
      final engine = LayoutEngine(BuiltinLayouts.qwertyEn());
      expect(() => engine.press('no_such_key'), throwsArgumentError);
    });

    test('releaseAll produces an all-zero report', () {
      final engine = LayoutEngine(BuiltinLayouts.zhuyin());
      expect(engine.releaseAll().every((b) => b == 0), isTrue);
    });
  });
}
