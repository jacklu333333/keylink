import '../../core/hid/hid_usage.dart';
import '../keyboard_layout.dart';

/// Built-in keyboard layouts.
///
/// Architecture note (spec §4.3): HID usage codes are **position-based** — they
/// identify the physical key position on a US keyboard, and the *target device's*
/// OS layout + IME decide which character appears. Every layout below therefore
/// shares one positional grid; layouts differ only in their keycap labels.
/// This is what makes 注音/倉頡 support free: we send position keycodes and the
/// target's 新注音/倉頡 IME composes the characters.
///
/// 注音 uses the 大千式 (Dachen/standard) arrangement — the arrangement used by
/// the default 新注音 IME on Windows and macOS, and printed on virtually every
/// Chinese-market keyboard in Taiwan. Verified against:
/// - Microsoft IME documentation (standard keyboard layout)
/// - Academia Sinica 台語注音輸入法華音延伸鍵盤說明 (2012)
/// - Wikipedia 注音輸入法 §鍵盤排列
///
/// 倉頡 uses the standard 24-radical mapping (A=日 … Y=卜, X=難, Z=重).
class BuiltinLayouts {
  const BuiltinLayouts._();

  /// All built-in layouts, keyed by layout id.
  static Map<String, KeyboardLayout> all() => <String, KeyboardLayout>{
        for (final l in <KeyboardLayout>[
          qwertyEn(),
          azertyFr(),
          qwertzDe(),
          qwertyEs(),
          zhuyin(),
          changjie(),
        ])
          l.id: l,
      };

  static KeyboardLayout qwertyEn() => _build(
        id: 'qwerty_en',
        labelKey: 'layout.qwerty_en',
      );

  static KeyboardLayout azertyFr() => _build(
        id: 'azerty_fr',
        labelKey: 'layout.azerty_fr',
        labelOverrides: <String, String>{
          // AZERTY swaps vs US positions: Q↔A, W↔Z.
          'q': 'a',
          'a': 'q',
          'w': 'z',
          'z': 'w',
        },
      );

  static KeyboardLayout qwertzDe() => _build(
        id: 'qwertz_de',
        labelKey: 'layout.qwertz_de',
        labelOverrides: <String, String>{
          // German QWERTZ swaps vs US positions: Y↔Z, plus Umlaute positions.
          'y': 'z',
          'z': 'y',
          'semicolon': 'ö',
          'quote': 'ä',
          'leftBracket': 'ü',
          'rightBracket': 'ß',
        },
      );

  static KeyboardLayout qwertyEs() => _build(
        id: 'qwerty_es',
        labelKey: 'layout.qwerty_es',
        labelOverrides: <String, String>{
          // Spanish: letters match US positions; Ñ sits at the US ';' position.
          'semicolon': 'ñ',
        },
      );

  /// 注音 (Bopomofo), 大千式 standard arrangement.
  ///
  /// Tone input: space = tone 1, 6 = ˊ, 3 = ˇ, 4 = ˋ, 7 = ˙.
  static KeyboardLayout zhuyin() => _build(
        id: 'zhuyin',
        labelKey: 'layout.zhuyin',
        labelOverrides: <String, String>{
          // Number row: 聲母 ㄅㄉ + tones + 介母/韻母 start.
          'digit1': 'ㄅ',
          'digit2': 'ㄉ',
          'digit3': 'ˇ',
          'digit4': 'ˋ',
          'digit5': 'ㄓ',
          'digit6': 'ˊ',
          'digit7': '˙',
          'digit8': 'ㄚ',
          'digit9': 'ㄞ',
          'digit0': 'ㄢ',
          'minus': 'ㄦ',
          // Top letter row: ㄆㄊㄍㄐㄔㄗㄧㄛㄟㄣ.
          'q': 'ㄆ',
          'w': 'ㄊ',
          'e': 'ㄍ',
          'r': 'ㄐ',
          't': 'ㄔ',
          'y': 'ㄗ',
          'u': 'ㄧ',
          'i': 'ㄛ',
          'o': 'ㄟ',
          'p': 'ㄣ',
          // Home row: ㄇㄋㄎ㑑ㄕㄘㄨㄜㄠㄤ.
          'a': 'ㄇ',
          's': 'ㄋ',
          'd': 'ㄎ',
          'f': '㑑',
          'g': 'ㄕ',
          'h': 'ㄘ',
          'j': 'ㄨ',
          'k': 'ㄜ',
          'l': 'ㄠ',
          'semicolon': 'ㄤ',
          // Bottom row: ㄈㄌㄏㄒㄖㄙㄩㄝㄡㄥ.
          'z': 'ㄈ',
          'x': 'ㄌ',
          'c': 'ㄏ',
          'v': 'ㄒ',
          'b': 'ㄖ',
          'n': 'ㄙ',
          'm': 'ㄩ',
          'comma': 'ㄝ',
          'period': 'ㄡ',
          'slash': 'ㄥ',
          // Space = tone 1.
          'space': 'ˉ',
        },
      );

  /// 倉頡 (Cangjie): standard 24-radical mapping on the letter keys.
  static KeyboardLayout changjie() => _build(
        id: 'changjie',
        labelKey: 'layout.changjie',
        labelOverrides: <String, String>{
          'a': '日',
          'b': '月',
          'c': '金',
          'd': '木',
          'e': '水',
          'f': '火',
          'g': '土',
          'h': '竹',
          'i': '戈',
          'j': '十',
          'k': '大',
          'l': '中',
          'm': '一',
          'n': '弓',
          'o': '人',
          'p': '心',
          'q': '手',
          'r': '口',
          's': '尸',
          't': '廿',
          'u': '山',
          'v': '女',
          'w': '田',
          'y': '卜',
          'x': '難',
          'z': '重',
        },
      );

  /// Builds a layout from the shared positional grid with optional label
  /// overrides. [labelOverrides] maps positional key id → display label.
  static KeyboardLayout _build({
    required String id,
    required String labelKey,
    Map<String, String> labelOverrides = const <String, String>{},
  }) {
    String label(String positionalId, String fallback) =>
        labelOverrides[positionalId] ?? fallback;

    KeyCap cap(String positionalId, String baseLabel, int usage,
        {bool isModifier = false}) {
      final l = label(positionalId, baseLabel);
      return KeyCap(
        id: positionalId,
        label: l,
        shiftedLabel: _shiftedOf(l),
        hidUsage: usage,
        isModifier: isModifier,
      );
    }

    final rows = <List<KeyCap>>[
      // Function row.
      <KeyCap>[
        cap('esc', 'Esc', HidUsage.escape),
        for (var i = 0; i < 12; i++)
          cap('f${i + 1}', 'F${i + 1}', HidUsage.f1 + i),
      ],
      // Number row.
      <KeyCap>[
        cap('grave', '`', HidUsage.graveAccent),
        cap('digit1', '1', HidUsage.digit1),
        cap('digit2', '2', HidUsage.digit2),
        cap('digit3', '3', HidUsage.digit3),
        cap('digit4', '4', HidUsage.digit4),
        cap('digit5', '5', HidUsage.digit5),
        cap('digit6', '6', HidUsage.digit6),
        cap('digit7', '7', HidUsage.digit7),
        cap('digit8', '8', HidUsage.digit8),
        cap('digit9', '9', HidUsage.digit9),
        cap('digit0', '0', HidUsage.digit0),
        cap('minus', '-', HidUsage.hyphen),
        cap('equal', '=', HidUsage.equalSign),
        cap('backspace', '⌫', HidUsage.backspace),
      ],
      // Tab row (QWERTY letter row).
      <KeyCap>[
        cap('tab', '⇥', HidUsage.tab),
        cap('q', 'q', HidUsage.q),
        cap('w', 'w', HidUsage.w),
        cap('e', 'e', HidUsage.e),
        cap('r', 'r', HidUsage.r),
        cap('t', 't', HidUsage.t),
        cap('y', 'y', HidUsage.y),
        cap('u', 'u', HidUsage.u),
        cap('i', 'i', HidUsage.i),
        cap('o', 'o', HidUsage.o),
        cap('p', 'p', HidUsage.p),
        cap('leftBracket', '[', HidUsage.leftBracket),
        cap('rightBracket', ']', HidUsage.rightBracket),
        cap('backslash', '\\', HidUsage.backslash),
      ],
      // Home row.
      <KeyCap>[
        // Review C-2: Caps Lock (0x39) is a toggle key, not one of the
        // modifier-bit usages (0xE0-0xE7). Marking it isModifier made every
        // press throw in KeyboardReportEncoder.modifierByte.
        cap('capsLock', 'Caps', HidUsage.capsLock),
        cap('a', 'a', HidUsage.a),
        cap('s', 's', HidUsage.s),
        cap('d', 'd', HidUsage.d),
        cap('f', 'f', HidUsage.f),
        cap('g', 'g', HidUsage.g),
        cap('h', 'h', HidUsage.h),
        cap('j', 'j', HidUsage.j),
        cap('k', 'k', HidUsage.k),
        cap('l', 'l', HidUsage.l),
        cap('semicolon', ';', HidUsage.semicolon),
        cap('quote', "'", HidUsage.quote),
        cap('enter', '↵', HidUsage.enter),
      ],
      // Bottom row.
      <KeyCap>[
        cap('lShift', 'Shift', HidUsage.leftShift, isModifier: true),
        cap('z', 'z', HidUsage.z),
        cap('x', 'x', HidUsage.x),
        cap('c', 'c', HidUsage.c),
        cap('v', 'v', HidUsage.v),
        cap('b', 'b', HidUsage.b),
        cap('n', 'n', HidUsage.n),
        cap('m', 'm', HidUsage.m),
        cap('comma', ',', HidUsage.comma),
        cap('period', '.', HidUsage.period),
        cap('slash', '/', HidUsage.slash),
        cap('rShift', 'Shift', HidUsage.rightShift, isModifier: true),
      ],
      // Space row.
      <KeyCap>[
        cap('lCtrl', 'Ctrl', HidUsage.leftControl, isModifier: true),
        cap('lGui', 'Win', HidUsage.leftGui, isModifier: true),
        cap('lAlt', 'Alt', HidUsage.leftAlt, isModifier: true),
        cap('space', '', HidUsage.spacebar),
        cap('rAlt', 'Alt', HidUsage.rightAlt, isModifier: true),
        cap('rGui', 'Win', HidUsage.rightGui, isModifier: true),
        cap('rCtrl', 'Ctrl', HidUsage.rightControl, isModifier: true),
      ],
    ];

    return KeyboardLayout(id: id, labelKey: labelKey, rows: rows);
  }

  static String? _shiftedOf(String label) {
    if (label.isEmpty) return null;
    // Single ASCII letters get an uppercase shifted label; everything else
    // (symbols, CJK) keeps the same label when shifted.
    if (label.length == 1 &&
        label.codeUnitAt(0) >= 0x61 &&
        label.codeUnitAt(0) <= 0x7A) {
      return label.toUpperCase();
    }
    return null;
  }
}
