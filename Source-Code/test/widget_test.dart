import 'package:flutter_test/flutter_test.dart';

import 'package:grocery_genie/app.dart';
import 'package:grocery_genie/core/app_constants.dart';
import 'package:grocery_genie/providers/genie_store.dart';

void main() {
  testWidgets('Grocery Genie (GG-001) renders dashboard and tabs', (
    tester,
  ) async {
    final store = GenieStore()..seedForTesting();

    await tester.pumpWidget(
      GroceryGenieApp(store: store, initialAuthenticated: true),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.appId), findsOneWidget);
    expect(find.text('Genie'), findsOneWidget);
    expect(find.text('Shop'), findsOneWidget);
    expect(find.text('Pantry'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);

    await tester.tap(find.text('Shop'));
    await tester.pumpAndSettle();
    expect(find.text('Shopping List'), findsOneWidget);
    expect(find.text('Organic Avocados'), findsOneWidget);

    await tester.tap(find.text('Pantry'));
    await tester.pumpAndSettle();
    expect(find.text('Smart Pantry'), findsOneWidget);
    expect(find.text('Greek Yogurt'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Home Tasks'), findsOneWidget);
    expect(find.text('Household Progress'), findsOneWidget);
  });
}
