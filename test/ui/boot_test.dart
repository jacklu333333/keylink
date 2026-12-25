import 'package:flutter_test/flutter_test.dart';
import 'package:keylink/app.dart';
import 'package:keylink/transport/fake_transport.dart';
import 'package:keylink/transport/hid_transport.dart';

void main() {
  testWidgets('supported capability boots to the home screen', (tester) async {
    final transport = FakeTransport(probeResult: CapabilityStatus.supported);
    await tester.pumpWidget(KeyLinkApp(transport: transport));
    await tester.pumpAndSettle();
    // Home screen shows the tagline; unsupported screen must NOT appear.
    expect(find.text('Turn an old phone into a Bluetooth keyboard & trackpad'),
        findsOneWidget);
    expect(
        find.text('Bluetooth HID keyboard mode not supported'), findsNothing);
  });

  testWidgets('unsupported hardware shows the explanatory screen (G7)',
      (tester) async {
    final transport =
        FakeTransport(probeResult: CapabilityStatus.unsupportedHardware);
    await tester.pumpWidget(KeyLinkApp(transport: transport));
    await tester.pumpAndSettle();
    expect(
        find.text('Bluetooth HID keyboard mode not supported'), findsOneWidget);
    expect(find.textContaining('ROM'), findsWidgets);
    // Retry button exists and re-probes.
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('permission denied shows guidance + retry', (tester) async {
    final transport =
        FakeTransport(probeResult: CapabilityStatus.permissionDenied);
    await tester.pumpWidget(KeyLinkApp(transport: transport));
    await tester.pumpAndSettle();
    expect(
        find.text('Bluetooth HID keyboard mode not supported'), findsOneWidget);
    expect(find.textContaining('Bluetooth permission'), findsWidgets);
    expect(find.text('Retry'), findsOneWidget);
  });
}
