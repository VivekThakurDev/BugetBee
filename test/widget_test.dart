import 'package:flutter_test/flutter_test.dart';
import 'package:budget_bee/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('BudgetBee app renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: BudgetBeeApp()));
  });
}
