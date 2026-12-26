import 'package:flutter_test/flutter_test.dart';
import 'package:keylink/core/hid/hid_usage.dart';
import 'package:keylink/ui/keyboard/keyboard_modifier_state.dart';

void main() {
  test('modifierDown adds once; duplicate notifies zero extra times', () {
    final s = KeyboardModifierState();
    var n = 0;
    s.addListener(() => n++);
    s.modifierDown(HidUsage.leftShift);
    s.modifierDown(HidUsage.leftShift);
    expect(s.heldModifiers, contains(HidUsage.leftShift));
    expect(n, 1);
  });

  test('modifierUp removes and notifies', () {
    final s = KeyboardModifierState();
    var n = 0;
    s.addListener(() => n++);
    s.modifierDown(HidUsage.leftShift);
    s.modifierUp(HidUsage.leftShift);
    expect(s.heldModifiers, isEmpty);
    expect(n, 2);
  });

  test('toggleCaps flips parity', () {
    final s = KeyboardModifierState();
    s.toggleCaps();
    expect(s.capsOn, isTrue);
    s.toggleCaps();
    expect(s.capsOn, isFalse);
  });

  test('heldModifiers is unmodifiable', () {
    final s = KeyboardModifierState();
    expect(() => s.heldModifiers.add(1), throwsUnsupportedError);
  });
}
