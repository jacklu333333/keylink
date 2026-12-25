import 'package:flutter_test/flutter_test.dart';
import 'package:keylink/app.dart';

void main() {
  testWidgets('KeyLinkApp boots without crashing', (tester) async {
    await tester.pumpWidget(const KeyLinkApp());
    expect(tester.takeException(), isNull);
  });
}
