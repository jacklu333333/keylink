import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/haptics/haptics_coordinator.dart';
import '../../core/hid/consumer_report.dart';
import '../../core/settings/settings_repository.dart';
import '../../core/settings/theme_presets.dart';
import '../../core/settings/theme_tokens.dart';
import '../../input/layouts/builtin_layouts.dart';
import '../../l10n/app_strings.dart';
import '../../transport/hid_transport.dart';
import '../keyboard/keyboard_modifier_state.dart';
import '../keyboard/keyboard_view.dart';
import '../keyboard/touch_bar.dart';
import '../scopes.dart';
import '../trackpad/trackpad_surface.dart';

/// Main screen once the device is confirmed capable of acting as a
/// Bluetooth HID device: status, layout/theme/haptics/mode controls, pairing
/// UI, and the keyboard + trackpad surface (spec G2/G5/G6).
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.transport,
    required this.connState,
    required this.settings,
    required this.onThemeSelected,
  });

  final HidTransport transport;
  final ConnState connState;
  final SettingsRepository settings;
  final ValueChanged<ThemeTokens> onThemeSelected;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _refreshNonce = 0;

  /// Shared modifier/Caps state: fed by [KeyboardView], listened to by the
  /// [TouchBar]. HomeScreen owns the single instance (created in [initState],
  /// disposed in [dispose]).
  late final KeyboardModifierState _modifiers;

  @override
  void initState() {
    super.initState();
    _modifiers = KeyboardModifierState();
  }

  @override
  void dispose() {
    _modifiers.dispose();
    super.dispose();
  }

  /// Review L-4: platform-channel failures (permission revoked, bad address)
  /// must not become unhandled async errors. Logged for now; surfacing them
  /// in the status bar is a follow-up.
  void _guard(Future<void> future) {
    unawaited(future.catchError((Object error) {
      debugPrint('KeyLink: transport call failed: $error');
    }));
  }

  KeyboardMode _resolveMode(double width) {
    switch (widget.settings.modeOverride) {
      case 'phone':
        return KeyboardMode.phone;
      case 'tablet':
        return KeyboardMode.tablet;
      default:
        return width >= 600 ? KeyboardMode.tablet : KeyboardMode.phone;
    }
  }

  void _cycleMode() {
    final next = switch (widget.settings.modeOverride) {
      null => 'phone',
      'phone' => 'tablet',
      _ => null, // back to auto-detect
    };
    unawaited(widget.settings.setModeOverride(next));
    setState(() {});
  }

  void _selectLayout(String id) {
    unawaited(widget.settings.setLayoutId(id));
    setState(() {});
  }

  void _setHaptics(bool enabled) {
    unawaited(widget.settings.setHapticsEnabled(enabled));
    setState(() {});
  }

  void _setIntensity(double value) {
    unawaited(widget.settings.setHapticIntensity(value));
    setState(() {});
  }

  String _validLayoutId() {
    final id = widget.settings.layoutId;
    return BuiltinLayouts.all().containsKey(id) ? id : 'qwerty_en';
  }

  /// Touch Bar consumer media keys → consumer reports (press/release pairs).
  void _onConsumer(int usage, bool down) {
    _guard(widget.transport.sendConsumer(down
        ? ConsumerReportEncoder.encodePress(usage)
        : ConsumerReportEncoder.encodeRelease()));
  }

  /// Cycle to the next built-in layout (wraps around).
  void _cycleLayout() {
    final ids = BuiltinLayouts.all().keys.toList();
    final next = ids[(ids.indexOf(_validLayoutId()) + 1) % ids.length];
    _selectLayout(next);
  }

  /// Android with a remembered device → reconnect to it; otherwise (or on
  /// iOS, where the host initiates pairing) → make discoverable.
  void _reconnect() {
    final last = widget.settings.lastDeviceId;
    if (defaultTargetPlatform == TargetPlatform.android &&
        last != null &&
        last.isNotEmpty) {
      _guard(widget.transport.connect(last));
    } else {
      _guard(widget.transport.makeDiscoverable());
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = ThemeScope.of(context);
    final tokens = scope.tokens;
    final strings = scope.strings;
    final haptics = HapticsCoordinator(enabled: widget.settings.hapticsEnabled);
    final layout = BuiltinLayouts.all()[_validLayoutId()]!;
    final width = MediaQuery.sizeOf(context).width;
    final mode = _resolveMode(width);

    // Reconnect is offered on Android only when a device is remembered
    // (Review Focus #3); iOS/other platforms always offer it.
    final canReconnect = defaultTargetPlatform == TargetPlatform.android
        ? (widget.settings.lastDeviceId?.isNotEmpty ?? false)
        : true;
    final touchBar = TouchBar(
      tokens: tokens,
      mode: mode,
      connState: widget.connState,
      canReconnect: canReconnect,
      modifierState: _modifiers,
      haptics: haptics,
      layoutLabel: strings.t('layout.${_validLayoutId()}'),
      reconnectLabel: strings.t('touchbar.reconnect'),
      onCycleLayout: _cycleLayout,
      onReconnect: _reconnect,
      onConsumer: _onConsumer,
    );

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _statusBar(strings),
            _controls(strings, tokens, mode),
            Expanded(
              child: KeyboardView(
                layout: layout,
                tokens: tokens,
                haptics: haptics,
                transport: widget.transport,
                mode: mode,
                touchBar: touchBar,
                modifierState: _modifiers,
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

  Widget _controls(AppStrings strings, ThemeTokens tokens, KeyboardMode mode) {
    final modeLabel = switch (widget.settings.modeOverride) {
      'phone' => strings.t('settings.mode.phone'),
      'tablet' => strings.t('settings.mode.tablet'),
      _ => strings.t('settings.mode.auto'),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          DropdownButton<String>(
            value: _validLayoutId(),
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
              if (id != null) _selectLayout(id);
            },
          ),
          TextButton.icon(
            onPressed: _cycleMode,
            icon: Icon(mode == KeyboardMode.phone
                ? LucideIcons.smartphone
                : LucideIcons.tablet),
            label: Text(modeLabel),
          ),
          for (final entry in ThemePresets.all().entries)
            ChoiceChip(
              label: Text(strings.t('theme.preset.${entry.key}')),
              selected: widget.settings.theme.name == entry.value.name,
              onSelected: (_) => widget.onThemeSelected(entry.value),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(strings.t('settings.haptics')),
              Switch(
                  value: widget.settings.hapticsEnabled,
                  onChanged: _setHaptics),
            ],
          ),
          if (widget.settings.hapticsEnabled)
            SizedBox(
              width: 140,
              child: Slider(
                value: widget.settings.hapticIntensity.clamp(0.0, 1.0),
                label: strings.t('settings.hapticIntensity'),
                onChanged: _setIntensity,
              ),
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
          onPressed: () => _guard(widget.transport.makeDiscoverable()),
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
                    avatar: const Icon(LucideIcons.bluetooth),
                    label: Text(host.name.isEmpty ? host.address : host.name),
                    onPressed: () {
                      // Remember the host first: the Touch Bar's reconnect
                      // button (and _reconnect) depends on this memory.
                      unawaited(widget.settings.setLastDeviceId(host.address));
                      _guard(widget.transport.connect(host.address));
                    },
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
