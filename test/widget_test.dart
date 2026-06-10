import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/app.dart';

void main() {
  testWidgets('SmartCart app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartCartApp());
    expect(find.text('SmartCart'), findsOneWidget);
  });
}
