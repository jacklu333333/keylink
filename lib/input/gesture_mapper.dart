/// Four-direction swipe classification for multi-finger trackpad gestures.
enum SwipeDirection { none, up, down, left, right }

/// Maps raw trackpad finger movement to scroll ticks and swipe key combos.
///
/// Scroll contract: [addVerticalScroll] takes finger movement where positive dy
/// means the finger moved **down** the screen; it returns wheel ticks where
/// **-1 means "scroll content down"** and **+1 means "scroll content up"**.
/// Converting ticks to host wheel bytes (and applying natural-scrolling
/// preference) is the UI layer's job — this mapper stays pure.
class GestureMapper {
  GestureMapper({
    this.scrollThreshold = 48.0,
    this.swipeThreshold = 96.0,
  });

  /// Pixels of finger movement per wheel tick.
  final double scrollThreshold;

  /// Pixels of movement required to classify a swipe.
  final double swipeThreshold;

  double _scrollAccum = 0.0;

  /// Adds vertical finger movement; returns the wheel ticks to emit now.
  /// Remainder carries over to the next call.
  List<int> addVerticalScroll(double dy) {
    _scrollAccum += dy;
    final ticks = <int>[];
    while (_scrollAccum >= scrollThreshold) {
      _scrollAccum -= scrollThreshold;
      ticks.add(-1); // finger down → scroll content down
    }
    while (_scrollAccum <= -scrollThreshold) {
      _scrollAccum += scrollThreshold;
      ticks.add(1); // finger up → scroll content up
    }
    return ticks;
  }

  /// Classifies a swipe from total movement since gesture start.
  SwipeDirection classifySwipe(double dx, double dy) {
    if (dx.abs() < swipeThreshold && dy.abs() < swipeThreshold) {
      return SwipeDirection.none;
    }
    if (dx.abs() >= dy.abs()) {
      return dx > 0 ? SwipeDirection.right : SwipeDirection.left;
    }
    return dy > 0 ? SwipeDirection.down : SwipeDirection.up;
  }

  /// Looks up the keycode combo configured for a swipe direction.
  List<int>? swipeKeycodes(
          SwipeDirection dir, Map<SwipeDirection, List<int>> config) =>
      config[dir];

  /// Clears accumulated scroll remainder (call on gesture end).
  void reset() => _scrollAccum = 0.0;
}
