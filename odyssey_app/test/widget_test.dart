import 'package:flutter_test/flutter_test.dart';
import 'package:odyssey_app/app/app.dart';

void main() {
  testWidgets('Home screen renders goal prompt', (tester) async {
    await tester.pumpWidget(const OdysseyApp());
    expect(
      find.text('What would you like to accomplish?'),
      findsOneWidget,
    );
  });
}
