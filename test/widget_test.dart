// Basic smoke test for FreePay

import 'package:flutter_test/flutter_test.dart';
import 'package:freepay/main.dart';

void main() {
  testWidgets('FreePay app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const FreePayApp());
    // The app should render without crashing
    expect(find.text('Camera permission required'), findsOneWidget);
  });
}
