import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_testapp/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Test application (Card Validator)'), findsOneWidget);
  });
}
