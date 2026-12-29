import 'package:finora/features/transactions/data/transaction_repository.dart';
import 'package:finora/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('dashboard displays totals and saves an expense', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(FinoraApp(repository: DemoTransactionRepository()));
    await tester.pumpAndSettle();
    expect(find.text('Total balance'), findsOneWidget);
    await tester.tap(find.text('Add transaction'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('merchant')), 'Test coffee');
    await tester.enterText(find.byKey(const Key('amount')), '125.50');
    await tester.tap(find.text('Save transaction'));
    await tester.pumpAndSettle();
    expect(find.text('Test coffee'), findsOneWidget);
    expect(find.text('-₹125.50'), findsOneWidget);
  });

  testWidgets('rejects invalid monetary amount', (tester) async {
    await tester.pumpWidget(FinoraApp(repository: DemoTransactionRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add transaction'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('merchant')), 'Test');
    await tester.enterText(find.byKey(const Key('amount')), '0');
    await tester.tap(find.text('Save transaction'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a positive amount'), findsOneWidget);
  });
}
