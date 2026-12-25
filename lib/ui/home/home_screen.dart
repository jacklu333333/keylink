import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/haptics/haptics_coordinator.dart';
import '../../input/layouts/builtin_layouts.dart';
import '../../l10n/app_strings.dart';
import '../../transport/hid_transport.dart';
import '../keyboard/keyboard_view.dart';
import '../scopes.dart';
import '../trackpad/trackpad_surface.dart';

/// Main screen once the device is confirmed capable of acting as a
/// Bluetooth HID device: status, layout/mode pickers, pairing UI, and the
/// keyboard + trackpad surface (spec G2).
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.transport,
    required this.connState,
  });

  final HidTransport transport;
  final ConnState connState;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _layoutId = 'qwerty_en';
  KeyboardMode? _modeOverride;
  int _refreshNonce = 0;

  @override
  Widget build(BuildContext context) {
    final scope = ThemeScope.of(context);
    final tokens = scope.tokens;
    final strings = scope.strings;
    final haptics = HapticsCoordinator(enabled: tokens.hapticEnabled);
    final layout = BuiltinLayouts.all()[_layoutId]!;
    final width = MediaQuery.sizeOf(context).width;
    final mode = _modeOverride ??
        (width >= 600 ? KeyboardMode.tablet : KeyboardMode.phone);

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _statusBar(strings),
            _controls(strings, mode),
            Expanded(
              child: KeyboardView(
                layout: layout,
                tokens: tokens,
                haptics: haptics,
                transport: widget.transport,
                mode: mode,
                trackpad: TrackpadSurface(
                  transport: widget.transport,
                  haptics: haptics,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBar(AppStrings strings) {
    final statusText = switch (widget.connState) {
      ConnState.connected => strings.t('home.status.connected'),
      ConnState.connecting => strings.t('home.status.connecting'),
      ConnState.disconnected => strings.t('home.status.disconnected'),
      ConnState.error => strings.t('home.status.unsupported'),
    };
    final dotColor = switch (widget.connState) {
      ConnState.connected => Colors.green,
      ConnState.connecting => Colors.orange,
      ConnState.disconnected => Colors.grey,
      ConnState.error => Colors.red,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              strings.t('app.tagline'),
              style: Theme.of(context).textTheme.titleSmall,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(statusText, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _controls(AppStrings strings, KeyboardMode mode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          DropdownButton<String>(
            value: _layoutId,
            items: <String>[
              'qwerty_en',
              'azerty_fr',
              'qwertz_de',
              'qwerty_es',
              'zhuyin',
              'changjie',
            ]
                .map((id) => DropdownMenuItem<String>(
                      value: id,
                      child: Text(strings.t('layout.$id')),
                    ))
                .toList(),
            onChanged: (id) {
              if (id != null) setState(() => _layoutId = id);
            },
          ),
          TextButton.icon(
            onPressed: () => setState(() {
              _modeOverride = mode == KeyboardMode.phone
                  ? KeyboardMode.tablet
                  : KeyboardMode.phone;
            }),
            icon: Icon(mode == KeyboardMode.phone ? Icons.tablet : Icons.smartphone),
            label: Text(mode == KeyboardMode.phone
                ? strings.t('settings.mode.tablet')
                : strings.t('settings.mode.phone')),
          ),
          ..._pairingControls(strings),
        ],
      ),
    );
  }

  List<Widget> _pairingControls(AppStrings strings) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return <Widget>[
        FilledButton.tonal(
          onPressed: () => widget.transport.makeDiscoverable(),
          child: Text(strings.t('home.makeDiscoverable')),
        ),
        TextButton(
          onPressed: () => setState(() => _refreshNonce++),
          child: Text(strings.t('home.refresh')),
        ),
        FutureBuilder<List<PairedHost>>(
          key: ValueKey<int>(_refreshNonce),
          future: widget.transport.pairedHosts(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Text(strings.t('home.pairedHosts'));
            }
            final hosts = snapshot.data!;
            if (hosts.isEmpty) {
              return Text(strings.t('home.noHosts'));
            }
            return Wrap(
              spacing: 8,
              children: <Widget>[
                for (final host in hosts)
                  ActionChip(
                    avatar: const Icon(Icons.bluetooth),
                    label: Text(host.name.isEmpty ? host.address : host.name),
                    onPressed: () => widget.transport.connect(host.address),
                  ),
              ],
            );
          },
        ),
      ];
    }
    // iOS and other platforms: pairing is initiated from the host side.
    return <Widget>[Text(strings.t('home.pairHint'))];
  }
}