import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:grocery_genie/app.dart';
import 'package:grocery_genie/core/app_constants.dart';
import 'package:grocery_genie/providers/genie_store.dart';

void main() {
  testWidgets('Protected pages render when authenticated and block on logout', (
    tester,
  ) async {
    final store = GenieStore()..seedForTesting(authenticated: true);

    await tester.pumpWidget(GroceryGenieApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.appId), findsOneWidget);
    expect(find.text('Monthly Budget'), findsOneWidget);
    expect(find.text('Grocery Lists'), findsOneWidget);
    expect(find.text('Recent Purchases'), findsOneWidget);
    expect(find.text('Suggested Items'), findsOneWidget);
    expect(find.text('Extra Virgin Olive Oil'), findsOneWidget);

    await tester.tap(find.text('Shop'));
    await tester.pumpAndSettle();
    expect(find.text('Shopping List'), findsOneWidget);

    await tester.tap(find.text('Genie'));
    await tester.pumpAndSettle();

    // Logout protects dashboard and returns to LoginScreen
    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pumpAndSettle();

    expect(find.text('GENIE SMART BRIEF'), findsNothing);
    expect(find.text('Welcome to ${AppConstants.appName}'), findsOneWidget);
  });
}
