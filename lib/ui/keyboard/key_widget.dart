import 'package:material_ui/material_ui.dart';

import '../../core/settings/theme_tokens.dart';
import '../../input/keyboard_layout.dart';

/// A single tappable key on the virtual keyboard.
///
/// Press semantics live in the parent view: ordinary keys fire on tap-down
/// (typing latency), modifier keys use press-and-hold (down adds, up removes)
/// so combos like Ctrl+Alt+Del are possible with multi-touch.
class KeyWidget extends StatefulWidget {
  const KeyWidget({
    required this.cap,
    required this.tokens,
    required this.active,
    required this.onPressDown,
    required this.onPressUp,
    super.key,
  });

  final KeyCap cap;
  final ThemeTokens tokens;

  /// True while this key's modifier is held (highlight).
  final bool active;

  final VoidCallback onPressDown;
  final VoidCallback onPressUp;

  @override
  State<KeyWidget> createState() => _KeyWidgetState();
}

class _KeyWidgetState extends State<KeyWidget> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = widget.tokens;
    final highlighted = _pressed || widget.active;
    return Padding(
      padding: EdgeInsets.all(tokens.keySpacing / 2),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {
          setState(() => _pressed = true);
          widget.onPressDown();
        },
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onPressUp();
        },
        onTapCancel: () {
          setState(() => _pressed = false);
          widget.onPressUp();
        },
        child: AnimatedScale(
          scale: _pressed ? tokens.pressScale : 1.0,
          duration: Duration(milliseconds: tokens.animMs),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: Duration(milliseconds: tokens.animMs),
            decoration: BoxDecoration(
              color: highlighted ? tokens.keyPressed : tokens.keyBackground,
              borderRadius: BorderRadius.circular(tokens.keyRadius),
              border: Border.all(
                color: tokens.keyPressed.withValues(alpha: 0.35),
                width: 0.5,
              ),
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.cap.label,
                  style: TextStyle(
                    color: tokens.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
