import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/haptics/haptics_coordinator.dart';
import '../../core/hid/hid_usage.dart';
import '../../core/settings/theme_tokens.dart';
import '../../transport/hid_transport.dart';
import 'keyboard_modifier_state.dart';
import 'keyboard_view.dart';

/// MacBook-style Touch Bar: a state-driven strip above the keyboard.
///
/// The strip is assembled from three segments:
/// - **badges** — modifier / Caps indicators driven by [KeyboardModifierState];
/// - **media segment** (tablet mode only) — transport, volume and brightness
///   consumer keys; dimmed and inert while the keyboard is not connected;
/// - **dynamic segment** — layout cycling and (when offered) reconnect.
///
/// The bar never wraps: keys live in a horizontally scrollable row so narrow
/// phone screens cannot overflow (Review Focus #1).
class TouchBar extends StatefulWidget {
  const TouchBar({
    super.key,
    required this.tokens,
    required this.mode,
    required this.connState,
    required this.canReconnect,
    required this.modifierState,
    required this.haptics,
    required this.layoutLabel,
    required this.reconnectLabel,
    required this.onCycleLayout,
    required this.onReconnect,
    required this.onConsumer,
  });

  final ThemeTokens tokens;

  /// Phone renders only the dynamic segment; tablet renders the full bar.
  final KeyboardMode mode;

  final ConnState connState;

  /// Whether the reconnect button should be offered (Android: remembers a
  /// device; iOS: always true).
  final bool canReconnect;

  /// Shared modifier/Caps state fed by [KeyboardView]; the bar listens.
  final KeyboardModifierState modifierState;

  final HapticsCoordinator haptics;

  /// Current layout name (already translated), shown on the layout key.
  final String layoutLabel;

  /// Reconnect button text (already translated).
  final String reconnectLabel;

  final VoidCallback onCycleLayout;
  final VoidCallback onReconnect;

  /// Consumer media key events: usage ID and press/release.
  final void Function(int usage, bool down) onConsumer;

  @override
  State<TouchBar> createState() => _TouchBarState();
}

class _TouchBarState extends State<TouchBar> {
  /// Optimistic play/pause icon state, flipped on every press (same
  /// semantics as Caps: the bar mirrors what the user pressed).
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    widget.modifierState.addListener(_handleModifierChanged);
  }

  @override
  void didUpdateWidget(covariant TouchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.modifierState != widget.modifierState) {
      oldWidget.modifierState.removeListener(_handleModifierChanged);
      widget.modifierState.addListener(_handleModifierChanged);
    }
  }

  @override
  void dispose() {
    widget.modifierState.removeListener(_handleModifierChanged);
    super.dispose();
  }

  void _handleModifierChanged() {
    setState(() {});
  }

  void _emitConsumer(int usage, {required bool down}) {
    widget.onConsumer(usage, down);
    if (down) {
      unawaited(widget.haptics.keyPress());
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = widget.tokens;
    // Re-read the snapshot every build — heldModifiers returns a fresh
    // unmodifiable view per call and must never be cached.
    final held = widget.modifierState.heldModifiers;
    final showShift =
        held.contains(HidUsage.leftShift) || held.contains(HidUsage.rightShift);
    final showCaps = widget.modifierState.capsOn;
    final connected = widget.connState == ConnState.connected;
    final showReconnect =
        widget.connState == ConnState.disconnected && widget.canReconnect;

    final keys = <Widget>[
      if (showShift)
        _TouchKey(
          key: const ValueKey<String>('touchbar.shift'),
          tokens: tokens,
          enabled: true,
          label: '⇧',
        ),
      if (showCaps)
        _TouchKey(
          key: const ValueKey<String>('touchbar.caps'),
          tokens: tokens,
          enabled: true,
          label: '⇪',
        ),
      if (widget.mode == KeyboardMode.tablet) ...<Widget>[
        _TouchKey(
          key: const ValueKey<String>('touchbar.prev'),
          tokens: tokens,
          enabled: connected,
          icon: LucideIcons.skipBack,
          onTapDown: () =>
              _emitConsumer(HidUsage.consumerScanPrevious, down: true),
          onTapUp: () =>
              _emitConsumer(HidUsage.consumerScanPrevious, down: false),
        ),
        _TouchKey(
          key: const ValueKey<String>('touchbar.playPause'),
          tokens: tokens,
          enabled: connected,
          icon: _playing ? LucideIcons.pause : LucideIcons.play,
          onTapDown: () {
            setState(() => _playing = !_playing);
            _emitConsumer(HidUsage.consumerPlayPause, down: true);
          },
          onTapUp: () => _emitConsumer(HidUsage.consumerPlayPause, down: false),
        ),
        _TouchKey(
          key: const ValueKey<String>('touchbar.next'),
          tokens: tokens,
          enabled: connected,
          icon: LucideIcons.skipForward,
          onTapDown: () => _emitConsumer(HidUsage.consumerScanNext, down: true),
          onTapUp: () => _emitConsumer(HidUsage.consumerScanNext, down: false),
        ),
        _TouchKey(
          key: const ValueKey<String>('touchbar.volDown'),
          tokens: tokens,
          enabled: connected,
          icon: LucideIcons.volume1,
          onTapDown: () =>
              _emitConsumer(HidUsage.consumerVolumeDown, down: true),
          onTapUp: () =>
              _emitConsumer(HidUsage.consumerVolumeDown, down: false),
        ),
        _TouchKey(
          key: const ValueKey<String>('touchbar.volUp'),
          tokens: tokens,
          enabled: connected,
          icon: LucideIcons.volume2,
          onTapDown: () => _emitConsumer(HidUsage.consumerVolumeUp, down: true),
          onTapUp: () => _emitConsumer(HidUsage.consumerVolumeUp, down: false),
        ),
        _TouchKey(
          key: const ValueKey<String>('touchbar.brightDown'),
          tokens: tokens,
          enabled: connected,
          icon: LucideIcons.sunDim,
          onTapDown: () =>
              _emitConsumer(HidUsage.consumerBrightnessDec, down: true),
          onTapUp: () =>
              _emitConsumer(HidUsage.consumerBrightnessDec, down: false),
        ),
        _TouchKey(
          key: const ValueKey<String>('touchbar.brightUp'),
          tokens: tokens,
          enabled: connected,
          icon: LucideIcons.sun,
          onTapDown: () =>
              _emitConsumer(HidUsage.consumerBrightnessInc, down: true),
          onTapUp: () =>
              _emitConsumer(HidUsage.consumerBrightnessInc, down: false),
        ),
      ],
      _TouchKey(
        key: const ValueKey<String>('touchbar.layout'),
        tokens: tokens,
        enabled: true,
        icon: LucideIcons.globe,
        label: widget.layoutLabel,
        onTapDown: widget.onCycleLayout,
      ),
      if (showReconnect)
        _TouchKey(
          key: const ValueKey<String>('touchbar.reconnect'),
          tokens: tokens,
          enabled: true,
          icon: LucideIcons.bluetooth,
          label: widget.reconnectLabel,
          onTapDown: widget.onReconnect,
        ),
    ];

    return Container(
      color: tokens.background,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: keys),
      ),
    );
  }
}

/// A single Touch Bar key: mirrors [KeyWidget]'s gesture semantics
/// (tap-down fires down, tap-up / drag-off-cancel fire up) so a dragged-off
/// media key can never stick (Review Focus #2).
class _TouchKey extends StatefulWidget {
  const _TouchKey({
    super.key,
    required this.tokens,
    required this.enabled,
    this.icon,
    this.label,
    this.onTapDown,
    this.onTapUp,
  });

  final ThemeTokens tokens;

  /// When false the key is dimmed (opacity .38) and inert.
  final bool enabled;

  final IconData? icon;
  final String? label;
  final VoidCallback? onTapDown;
  final VoidCallback? onTapUp;

  @override
  State<_TouchKey> createState() => _TouchKeyState();
}

class _TouchKeyState extends State<_TouchKey> {
  static const double _height = 40;

  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = widget.tokens;
    final highlighted = _pressed && widget.enabled;
    return Padding(
      padding: EdgeInsets.all(tokens.keySpacing / 2),
      child: Opacity(
        opacity: widget.enabled ? 1.0 : 0.38,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: widget.enabled
              ? (_) {
                  setState(() => _pressed = true);
                  widget.onTapDown?.call();
                }
              : null,
          onTapUp: widget.enabled
              ? (_) {
                  setState(() => _pressed = false);
                  widget.onTapUp?.call();
                }
              : null,
          onTapCancel: widget.enabled
              ? () {
                  setState(() => _pressed = false);
                  widget.onTapUp?.call();
                }
              : null,
          child: AnimatedScale(
            scale: highlighted ? tokens.pressScale : 1.0,
            duration: Duration(milliseconds: tokens.animMs),
            curve: Curves.easeOut,
            child: AnimatedContainer(
              duration: Duration(milliseconds: tokens.animMs),
              height: _height,
              decoration: BoxDecoration(
                color: highlighted ? tokens.keyPressed : tokens.keyBackground,
                borderRadius: BorderRadius.circular(tokens.keyRadius),
                border: Border.all(
                  color: tokens.keyPressed.withValues(alpha: 0.35),
                  width: 0.5,
                ),
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (widget.icon != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(widget.icon, color: tokens.text, size: 20),
                      ),
                    if (widget.label != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          widget.label!,
                          style: TextStyle(
                            color: tokens.text,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
