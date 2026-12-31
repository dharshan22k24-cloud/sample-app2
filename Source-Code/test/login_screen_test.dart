import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:grocery_genie/app.dart';
import 'package:grocery_genie/core/app_constants.dart';
import 'package:grocery_genie/providers/genie_store.dart';

void main() {
  testWidgets('Login page validates, toggles password, and signs in', (
    tester,
  ) async {
    final store = GenieStore()..seedForTesting();

    await tester.pumpWidget(GroceryGenieApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to ${AppConstants.appName}'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);

    // Empty submit shows validation errors
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    // Toggle password visibility
    final passwordFieldBefore = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('login_password_field')),
        matching: find.byType(EditableText),
      ),
    );
    expect(passwordFieldBefore.obscureText, isTrue);

    await tester.tap(find.byKey(const Key('toggle_password_visibility')));
    await tester.pumpAndSettle();

    final passwordFieldAfter = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('login_password_field')),
        matching: find.byType(EditableText),
      ),
    );
    expect(passwordFieldAfter.obscureText, isFalse);

    // Forgot password dialog opens
    await tester.tap(find.byKey(const Key('forgot_password_button')));
    await tester.pumpAndSettle();
    expect(find.text('Reset Password'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Valid credentials navigate to dashboard
    await tester.enterText(
      find.byKey(const Key('login_email_field')),
      'alex@grocerygenie.app',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'secret123',
    );
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('GENIE SMART BRIEF'), findsOneWidget);
  });
}
