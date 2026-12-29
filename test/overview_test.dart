import 'package:finora/features/transactions/data/transaction_repository.dart';
import 'package:finora/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('transactions filter, budget and analysis use live totals', (
    tester,
  ) async {
    await tester.pumpWidget(FinoraApp(repository: DemoTransactionRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transactions'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('transaction-search')),
      'Metro',
    );
    await tester.pumpAndSettle();
    expect(find.text('Metro commute'), findsOneWidget);
    expect(find.text('Studio salary'), findsNothing);
    await tester.tap(find.text('Budget'));
    await tester.pumpAndSettle();
    expect(find.text('Remaining budget'), findsOneWidget);
    await tester.tap(find.text('Edit budget'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '10000');
    await tester.tap(find.text('Save budget'));
    await tester.pumpAndSettle();
    expect(find.text('₹5,370.50'), findsOneWidget);
    await tester.tap(find.text('Analysis'));
    await tester.pumpAndSettle();
    expect(find.text('Spending by category'), findsOneWidget);
    expect(find.text('Shopping'), findsOneWidget);
  });
}
