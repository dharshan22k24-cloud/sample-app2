import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:grocery_genie/app.dart';
import 'package:grocery_genie/providers/genie_store.dart';

void main() {
  testWidgets('Signup page validates fields, checks password match, and registers', (
    tester,
  ) async {
    final store = GenieStore()..seedForTesting();

    await tester.pumpWidget(GroceryGenieApp(store: store));
    await tester.pumpAndSettle();

    // Navigate from Login to Signup
    await tester.tap(find.byKey(const Key('go_to_signup_button')));
    await tester.pumpAndSettle();

    expect(find.text('Create Account'), findsWidgets);

    // Empty submit shows validation errors
    await tester.tap(find.byKey(const Key('signup_submit_button')));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your full name'), findsOneWidget);
    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter a password'), findsOneWidget);
    expect(find.text('Please confirm your password'), findsOneWidget);

    // Mismatched passwords show error
    await tester.enterText(
      find.byKey(const Key('signup_name_field')),
      'Alex Morgan',
    );
    await tester.enterText(
      find.byKey(const Key('signup_email_field')),
      'alex@grocerygenie.app',
    );
    await tester.enterText(
      find.byKey(const Key('signup_password_field')),
      'secret123',
    );
    await tester.enterText(
      find.byKey(const Key('signup_confirm_password_field')),
      'different123',
    );
    await tester.tap(find.byKey(const Key('signup_submit_button')));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);

    // Matching passwords navigate to dashboard
    await tester.enterText(
      find.byKey(const Key('signup_confirm_password_field')),
      'secret123',
    );
    await tester.tap(find.byKey(const Key('signup_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('GENIE SMART BRIEF'), findsOneWidget);
  });
}
