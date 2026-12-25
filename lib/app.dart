import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'core/settings/settings_repository.dart';
import 'core/settings/theme_presets.dart';
import 'core/settings/theme_tokens.dart';
import 'l10n/app_strings.dart';
import 'transport/channel_transport.dart';
import 'transport/hid_transport.dart';
import 'ui/home/home_screen.dart';
import 'ui/scopes.dart';
import 'ui/unsupported/unsupported_screen.dart';

/// Root widget for KeyLink.
///
/// Boot flow (spec §5.1): probe the transport's [CapabilityStatus];
/// - supported → [HomeScreen] (keyboard + trackpad)
/// - unsupportedHardware / permissionDenied → [UnsupportedScreen] with the
///   reason and guidance — never a crash or blank screen (goal G7).
///
/// [transport] and [settings] are injectable for tests; production uses
/// [ChannelTransport] + [PrefsSettingsRepository].
class KeyLinkApp extends StatefulWidget {
  const KeyLinkApp({super.key, this.transport, this.settings});

  final HidTransport? transport;
  final SettingsRepository? settings;

  @override
  State<KeyLinkApp> createState() => _KeyLinkAppState();
}

class _KeyLinkAppState extends State<KeyLinkApp> {
  late final HidTransport _transport = widget.transport ?? ChannelTransport();
  late final SettingsRepository _settings =
      widget.settings ?? InMemorySettingsRepository();

  CapabilityStatus _capability = CapabilityStatus.unknown;
  ConnState _connState = ConnState.disconnected;
  ThemeTokens _tokens = ThemePresets.iosStyle();
  AppStrings _strings = const AppStrings('en');

  @override
  void initState() {
    super.initState();
    _strings = AppStrings(
      WidgetsBinding.instance.platformDispatcher.locale.languageCode,
    );
    _tokens = _settings.theme;
    _boot();
  }

  Future<void> _boot() async {
    final status = await _transport.probe();
    if (!mounted) return;
    setState(() => _capability = status);
    if (status == CapabilityStatus.supported) {
      _transport.states.listen(_onConnState);
    }
  }

  void _onConnState(ConnState state) {
    if (!mounted) return;
    setState(() => _connState = state);
  }

  void _selectTheme(ThemeTokens tokens) {
    unawaited(_settings.setTheme(tokens));
    setState(() => _tokens = tokens);
  }

  @override
  void dispose() {
    _transport.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KeyLink',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _tokens.accent),
      ),
      home: ThemeScope(
        tokens: _tokens,
        strings: _strings,
        child: Builder(
          builder: (context) {
            switch (_capability) {
              case CapabilityStatus.supported:
                return HomeScreen(
                  transport: _transport,
                  connState: _connState,
                  settings: _settings,
                  onThemeSelected: _selectTheme,
                );
              case CapabilityStatus.permissionDenied:
                return UnsupportedScreen(
                  reason: UnsupportedReason.permissionDenied,
                  strings: _strings,
                  onRetry: _boot,
                );
              case CapabilityStatus.unsupportedHardware:
              case CapabilityStatus.unknown:
                return UnsupportedScreen(
                  reason: UnsupportedReason.hardware,
                  strings: _strings,
                  onRetry: _boot,
                );
            }
          },
        ),
      ),
    );
  }
}
