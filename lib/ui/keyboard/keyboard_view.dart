import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../core/haptics/haptics_coordinator.dart';
import '../../core/hid/keyboard_report.dart';
import '../../core/settings/theme_tokens.dart';
import '../../input/keyboard_layout.dart';
import '../../transport/hid_transport.dart';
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

  @override
  State<KeyboardView> createState() => _KeyboardViewState();
}

class _KeyboardViewState extends State<KeyboardView> {
  /// Held modifier HID usages (0xE0-0xE7 range).
  final Set<int> _heldModifiers = <int>{};

  static const double _phoneRowHeight = 46;
  static const double _tabletRowHeight = 56;
  static const double _phoneTrackpadWidth = 76;

  void _handleCap(KeyCap cap, {required bool down}) {
    if (cap.isModifier) {
      if (down) {
        _heldModifiers.add(cap.hidUsage);
      } else {
        _heldModifiers.remove(cap.hidUsage);
      }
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
      modifiers: _heldModifiers,
      keycodes: keycodes,
    );
    unawaited(widget.transport.sendKeyboard(report));
  }

  @override
  void dispose() {
    // Safety: never leave a modifier stuck on the host.
    _send(keycodes: const <int>[]);
    _heldModifiers.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = widget.tokens;
    final rowHeight = widget.mode == KeyboardMode.tablet
        ? _tabletRowHeight
        : _phoneRowHeight;

    Widget keyRow(List<KeyCap> caps) => SizedBox(
          height: rowHeight,
          child: Row(
            children: <Widget>[
              for (final cap in caps)
                Expanded(
                  child: KeyWidget(
                    key: ValueKey<String>(cap.id),
                    cap: cap,
                    tokens: tokens,
                    active: _heldModifiers.contains(cap.hidUsage),
                    onPressDown: () => _handleCap(cap, down: true),
                    onPressUp: () => _handleCap(cap, down: false),
                  ),
                ),
            ],
          ),
        );

    if (widget.mode == KeyboardMode.tablet) {
      return Column(
        children: <Widget>[
          if (widget.trackpad != null)
            Expanded(flex: 2, child: widget.trackpad!),
          for (final row in widget.layout.rows) keyRow(row),
        ],
      );
    }

    // Phone: left keys | trackpad strip | right keys.
    return Row(
      children: <Widget>[
        Expanded(child: _halvesColumn(widget.layout.rows, isLeft: true, rowHeight: rowHeight)),
        SizedBox(width: _phoneTrackpadWidth, child: widget.trackpad),
        Expanded(child: _halvesColumn(widget.layout.rows, isLeft: false, rowHeight: rowHeight)),
      ],
    );
  }

  Widget _halvesColumn(
    List<List<KeyCap>> rows, {
    required bool isLeft,
    required double rowHeight,
  }) {
    return Column(
      children: <Widget>[
        for (final row in rows)
          SizedBox(
            height: rowHeight,
            child: Row(
              children: <Widget>[
                for (final cap in _halfOf(row, isLeft))
                  Expanded(
                    child: KeyWidget(
                      key: ValueKey<String>(isLeft ? 'L:${cap.id}' : 'R:${cap.id}'),
                      cap: cap,
                      tokens: widget.tokens,
                      active: _heldModifiers.contains(cap.hidUsage),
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