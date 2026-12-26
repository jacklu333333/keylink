import 'package:flutter_test/flutter_test.dart';
import 'package:keylink/core/haptics/haptics_coordinator.dart';
import 'package:keylink/transport/fake_transport.dart';
import 'package:keylink/ui/trackpad/trackpad_surface.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const haptics = HapticsCoordinator(enabled: false);

  Future<FakeTransport> pumpTrackpad(WidgetTester tester) async {
    final fake = FakeTransport();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 300,
            height: 200,
            child: TrackpadSurface(transport: fake, haptics: haptics),
          ),
        ),
      ),
    ));
    await tester.pump();
    return fake;
  }

  List<List<int>> mouseReports(FakeTransport fake) => <List<int>>[
        for (final entry in fake.sent)
          if (entry.$1 == 'mouse') entry.$2,
      ];

  /// Decodes a two's-complement byte as a signed value.
  int signed(int b) => b > 0x7F ? b - 0x100 : b;

  testWidgets('tap produces left-button press then release', (tester) async {
    final fake = await pumpTrackpad(tester);
    await tester.tap(find.byType(TrackpadSurface));
    await tester.pump();
    final reports = mouseReports(fake);
    expect(reports.length, greaterThanOrEqualTo(2));
    expect(reports.first[0], 0x01); // left button down
    expect(reports.first.sublist(1).every((b) => b == 0), isTrue);
    expect(reports.last[0], 0x00); // button released
  });

  testWidgets('dispose while button held releases it (review M-4)',
      (tester) async {
    final fake = await pumpTrackpad(tester);
    final gesture = await tester
        .startGesture(tester.getCenter(find.byType(TrackpadSurface)));
    // Let the tap gesture register (onTapDown sets the held-button state).
    await tester.pump(const Duration(milliseconds: 500));
    expect(mouseReports(fake), isNotEmpty,
        reason: 'button press should have been recorded');
    // Tear the surface down mid-press: dispose must release the button.
    await tester
        .pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox.shrink())));
    await tester.pump();
    final reports = mouseReports(fake);
    expect(reports.last[0], 0x00, reason: 'button must be released');
    await gesture.up();
  });

  testWidgets('pan produces clamped relative mouse movement', (tester) async {
    final fake = await pumpTrackpad(tester);
    await tester.drag(find.byType(TrackpadSurface), const Offset(400, -400));
    await tester.pump();
    final reports = mouseReports(fake);
    expect(reports, isNotEmpty);
    // Every byte is a valid unsigned encoding of a value in [-127, 127].
    for (final r in reports) {
      expect(r.length, 4);
      for (final b in r.sublist(1)) {
        final s = signed(b);
        expect(s.abs(), lessThanOrEqualTo(127));
      }
    }
    // Net horizontal movement follows the drag direction (right = positive dx).
    final netDx = reports.fold<int>(0, (sum, r) => sum + signed(r[1]));
    expect(netDx, greaterThan(0));
  });

  testWidgets('vertical pan produces signed dy values', (tester) async {
    final fake = await pumpTrackpad(tester);
    await tester.drag(find.byType(TrackpadSurface), const Offset(0, 150));
    await tester.pump();
    final reports = mouseReports(fake);
    expect(reports, isNotEmpty);
    final netDy = reports.fold<int>(0, (sum, r) => sum + signed(r[2]));
    // Finger moved down → positive dy (screen-coordinate convention).
    expect(netDy, greaterThan(0));
  });
}
