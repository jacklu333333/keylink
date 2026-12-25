import 'package:flutter_test/flutter_test.dart';
import 'package:keylink/input/gesture_mapper.dart';

void main() {
  group('GestureMapper scroll accumulation', () {
    test('emits one negative tick per threshold of downward movement', () {
      final mapper = GestureMapper(scrollThreshold: 48.0);
      // 48px down → exactly one tick.
      expect(mapper.addVerticalScroll(48.0), <int>[-1]);
      // Remainder carries: 30 more px is below threshold.
      expect(mapper.addVerticalScroll(30.0), isEmpty);
      // 18 more px crosses the threshold again (30+18=48).
      expect(mapper.addVerticalScroll(18.0), <int>[-1]);
    });

    test('emits positive ticks for upward movement', () {
      final mapper = GestureMapper(scrollThreshold: 48.0);
      expect(mapper.addVerticalScroll(-96.0), <int>[1, 1]);
    });

    test('reset clears the remainder', () {
      final mapper = GestureMapper(scrollThreshold: 48.0);
      mapper.addVerticalScroll(40.0);
      mapper.reset();
      expect(mapper.addVerticalScroll(40.0), isEmpty);
    });
  });

  group('GestureMapper swipe classification', () {
    test('classifies dominant axis beyond threshold', () {
      final mapper = GestureMapper(swipeThreshold: 96.0);
      expect(mapper.classifySwipe(200, 10), SwipeDirection.right);
      expect(mapper.classifySwipe(-200, 10), SwipeDirection.left);
      expect(mapper.classifySwipe(10, 200), SwipeDirection.down);
      expect(mapper.classifySwipe(10, -200), SwipeDirection.up);
    });

    test('below threshold on both axes is none', () {
      final mapper = GestureMapper(swipeThreshold: 96.0);
      expect(mapper.classifySwipe(10, 10), SwipeDirection.none);
    });

    test('horizontal dominates ties', () {
      final mapper = GestureMapper(swipeThreshold: 96.0);
      expect(mapper.classifySwipe(150, 150), SwipeDirection.right);
    });

    test('swipeKeycodes looks up the configured combo', () {
      final mapper = GestureMapper();
      const config = <SwipeDirection, List<int>>{
        SwipeDirection.right: [0xE3, 0x4F], // Win+Right
      };
      expect(mapper.swipeKeycodes(SwipeDirection.right, config),
          <int>[0xE3, 0x4F]);
      expect(mapper.swipeKeycodes(SwipeDirection.left, config), isNull);
    });
  });
}
