import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/haptics/haptics_coordinator.dart';
import '../../core/hid/hid_usage.dart';
import '../../core/hid/mouse_report.dart';
import '../../transport/hid_transport.dart';

/// Touch surface that behaves like a computer trackpad.
///
/// - Single-finger pan → relative cursor movement ([MouseReportEncoder])
/// - Tap → left mouse button click
///
/// The relative-delta sign convention matches screen coordinates: finger
/// moving down produces positive dy, which hosts interpret as cursor-down.
/// Multi-finger gestures (scroll/pinch) build on [GestureMapper] and land in
/// a later iteration.
class TrackpadSurface extends StatefulWidget {
  const TrackpadSurface({
    required this.transport,
    required this.haptics,
    super.key,
  });

  final HidTransport transport;
  final HapticsCoordinator haptics;

  @override
  State<TrackpadSurface> createState() => _TrackpadSurfaceState();
}

class _TrackpadSurfaceState extends State<TrackpadSurface> {
  int _buttons = 0;

  @override
  void dispose() {
    // Review M-4: never leave a mouse button stuck on the host if the widget
    // is torn down mid-press (mode switch, layout change, hot restart).
    if (_buttons != 0) {
      _buttons = 0;
      unawaited(widget.transport.sendMouse(
        MouseReportEncoder.encode(buttons: 0, dx: 0, dy: 0, wheel: 0),
      ));
    }
    super.dispose();
  }

  void _sendMouse({int dx = 0, int dy = 0, int wheel = 0}) {
    unawaited(widget.transport.sendMouse(
      MouseReportEncoder.encode(
          buttons: _buttons, dx: dx, dy: dy, wheel: wheel),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        _buttons |= HidUsage.mouseLeft;
        unawaited(widget.haptics.trackpadTap());
        _sendMouse();
      },
      onTapUp: (_) {
        _buttons &= ~HidUsage.mouseLeft;
        _sendMouse();
      },
      onTapCancel: () {
        _buttons &= ~HidUsage.mouseLeft;
        _sendMouse();
      },
      onPanUpdate: (details) => _sendMouse(
        dx: details.delta.dx.round(),
        dy: details.delta.dy.round(),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest
              .withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
            width: 0.5,
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}
