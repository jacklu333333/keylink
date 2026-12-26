import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../core/haptics/haptics_coordinator.dart';
import '../../core/hid/hid_usage.dart';
import '../../core/hid/keyboard_report.dart';
import '../../core/settings/theme_tokens.dart';
import '../../input/keyboard_layout.dart';
import '../../transport/hid_transport.dart';
import 'keyboard_modifier_state.dart';
import 'key_widget.dart';

/// Physical form factor of the keyboard area (spec G2).
enum KeyboardMode {
  /// Phone: keys split left/right, trackpad strip in the middle.
  phone,

  /// Tablet: full-width keyboard, trackpad occupies the top area.
  tablet,
}

/// Renders a [KeyboardLayout] and routes key events to [HidTransport] as
/// keyboard reports.
///
/// State model: every report is a full snapshot of the keyboard state —
/// modifier keys are press-and-hold (multi-touch combos like Ctrl+Alt+Del
/// work), ordinary keys are momentary (pressed on down, released on up).
/// Hosts parse snapshot reports, so rapid typing produces correct sequences.
class KeyboardView extends StatefulWidget {
  const KeyboardView({
    required this.layout,
    required this.tokens,
    required this.haptics,
    required this.transport,
    this.mode = KeyboardMode.phone,
    this.trackpad,
    this.touchBar,
    this.modifierState,
    super.key,
  });

  final KeyboardLayout layout;
  final ThemeTokens tokens;
  final HapticsCoordinator haptics;
  final HidTransport transport;
  final KeyboardMode mode;

  /// Optional trackpad widget: centered strip in [KeyboardMode.phone],
  /// top area in [KeyboardMode.tablet].
  final Widget? trackpad;

  /// Optional strip rendered above the keyboard area in BOTH modes (the
  /// Touch Bar). Kept below it: the trackpad stays where it was.
  final Widget? touchBar;

  /// Optional shared modifier/Caps state (the Touch Bar listens to it).
  /// When null, the view creates its own instance and disposes it.
  final KeyboardModifierState? modifierState;

  @override
  State<KeyboardView> createState() => _KeyboardViewState();
}

class _KeyboardViewState extends State<KeyboardView> {
  /// Modifier/Caps state: the widget-provided instance, or one owned by
  /// this State (disposed in [dispose]).
  late final KeyboardModifierState _modifiers;
  late final bool _ownsModifiers;

  static const double _phoneTrackpadWidth = 76;

  @override
  void initState() {
    super.initState();
    _ownsModifiers = widget.modifierState == null;
    _modifiers = widget.modifierState ?? KeyboardModifierState();
  }

  void _handleCap(KeyCap cap, {required bool down}) {
    if (cap.isModifier) {
      if (down) {
        _modifiers.modifierDown(cap.hidUsage);
      } else {
        _modifiers.modifierUp(cap.hidUsage);
      }
    }
    if (down && cap.hidUsage == HidUsage.capsLock) {
      _modifiers.toggleCaps();
    }
    _send(
      keycodes: (down && !cap.isModifier) ? <int>[cap.hidUsage] : const <int>[],
    );
    if (down) {
      unawaited(widget.haptics.keyPress());
    }
  }

  void _send({required List<int> keycodes}) {
    final Uint8List report = KeyboardReportEncoder.encode(
      modifiers: _modifiers.heldModifiers,
      keycodes: keycodes,
    );
    unawaited(widget.transport.sendKeyboard(report));
  }

  @override
  void dispose() {
    // Safety: never leave a modifier stuck on the host.
    _send(keycodes: const <int>[]);
    if (_ownsModifiers) {
      _modifiers.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = widget.tokens;

    // Each row expands to fill the available space equally, so the view never
    // overflows on small surfaces (tests, split-screen, foldables).
    Widget keyRow(List<KeyCap> caps) => Expanded(
          child: Row(
            children: <Widget>[
              for (final cap in caps)
                Expanded(
                  child: KeyWidget(
                    key: ValueKey<String>(cap.id),
                    cap: cap,
                    tokens: tokens,
                    active: _modifiers.heldModifiers.contains(cap.hidUsage),
                    onPressDown: () => _handleCap(cap, down: true),
                    onPressUp: () => _handleCap(cap, down: false),
                  ),
                ),
            ],
          ),
        );

    final Widget content;
    if (widget.mode == KeyboardMode.tablet) {
      content = Column(
        children: <Widget>[
          if (widget.trackpad != null)
            Expanded(flex: 2, child: widget.trackpad!),
          for (final row in widget.layout.rows) keyRow(row),
        ],
      );
    } else {
      // Phone: left keys | trackpad strip | right keys.
      content = Row(
        children: <Widget>[
          Expanded(child: _halvesColumn(widget.layout.rows, isLeft: true)),
          SizedBox(width: _phoneTrackpadWidth, child: widget.trackpad),
          Expanded(child: _halvesColumn(widget.layout.rows, isLeft: false)),
        ],
      );
    }

    if (widget.touchBar == null) return content;

    // Touch Bar strip sits above the keyboard area in BOTH modes.
    return Column(
      children: <Widget>[
        widget.touchBar!,
        Expanded(child: content),
      ],
    );
  }

  Widget _halvesColumn(
    List<List<KeyCap>> rows, {
    required bool isLeft,
  }) {
    return Column(
      children: <Widget>[
        for (final row in rows)
          Expanded(
            child: Row(
              children: <Widget>[
                for (final cap in _halfOf(row, isLeft))
                  Expanded(
                    child: KeyWidget(
                      key: ValueKey<String>(
                          isLeft ? 'L:${cap.id}' : 'R:${cap.id}'),
                      cap: cap,
                      tokens: widget.tokens,
                      active: _modifiers.heldModifiers.contains(cap.hidUsage),
                      onPressDown: () => _handleCap(cap, down: true),
                      onPressUp: () => _handleCap(cap, down: false),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  List<KeyCap> _halfOf(List<KeyCap> row, bool isLeft) {
    final split = (row.length / 2).ceil();
    return isLeft ? row.sublist(0, split) : row.sublist(split);
  }
}
