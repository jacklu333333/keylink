import 'package:material_ui/material_ui.dart';

import '../scopes.dart';
import '../../transport/hid_transport.dart';
/// Main screen once the device is confirmed capable of acting as a
/// Bluetooth HID device.
///
/// v0.1 shows connection status and a layout picker; the full keyboard +
/// trackpad surface (phone split / tablet full-size) lands on top of this
/// shell in the next iteration.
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

  @override
  Widget build(BuildContext context) {
    final scope = ThemeScope.of(context);
    final tokens = scope.tokens;
    final strings = scope.strings;
    final statusText = switch (widget.connState) {
      ConnState.connected => strings.t('home.status.connected'),
      ConnState.connecting => strings.t('home.status.connecting'),
      ConnState.disconnected => strings.t('home.status.disconnected'),
      ConnState.error => strings.t('home.status.unsupported'),
    };
    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                strings.t('app.tagline'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(statusText),
              const SizedBox(height: 24),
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
            ],
          ),
        ),
      ),
    );
  }
}