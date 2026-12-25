import 'package:material_ui/material_ui.dart';

import '../../l10n/app_strings.dart';
import '../scopes.dart';

/// Why the device cannot act as a Bluetooth HID device (goal G7).
enum UnsupportedReason { hardware, permissionDenied }

/// Clear, non-blank explanation shown when [HidTransport.probe] reports the
/// device cannot be a Bluetooth keyboard. Never a crash, never a silent
/// failure — the user always sees why and what to do (spec §5.4).
class UnsupportedScreen extends StatelessWidget {
  const UnsupportedScreen({
    super.key,
    required this.reason,
    required this.strings,
    this.onRetry,
  });

  final UnsupportedReason reason;
  final AppStrings strings;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final scope = ThemeScope.of(context);
    final tokens = scope.tokens;
    final body = switch (reason) {
      UnsupportedReason.permissionDenied => strings.t('unsupported.permission'),
      UnsupportedReason.hardware => strings.t('unsupported.hardware'),
    };
    return Scaffold(
      backgroundColor: tokens.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                Icons.bluetooth_disabled,
                size: 64,
                color: tokens.text.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 16),
              Text(
                strings.t('unsupported.title'),
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Text(body, textAlign: TextAlign.center),
              ),
              const SizedBox(height: 24),
              if (onRetry != null)
                FilledButton(
                  onPressed: onRetry,
                  child: Text(strings.t('unsupported.retry')),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
