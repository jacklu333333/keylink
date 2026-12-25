import 'package:material_ui/material_ui.dart';

/// Root widget for KeyLink.
///
/// The boot flow (capability probe → home or unsupported screen) is wired in
/// Task 8; for now this is the minimal Material shell.
class KeyLinkApp extends StatelessWidget {
  const KeyLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KeyLink',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const _BootPlaceholder(),
    );
  }
}

class _BootPlaceholder extends StatelessWidget {
  const _BootPlaceholder();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}