import 'package:flutter_test/flutter_test.dart';
import 'package:smart_money/main.dart';

void main() {
  testWidgets('Smart Money App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartMoneyApp(isPinEnabled: false));
    expect(find.byType(SmartMoneyApp), findsOneWidget);
  });
}
