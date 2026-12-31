import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:grocery_genie/app.dart';
import 'package:grocery_genie/providers/genie_store.dart';
import 'package:grocery_genie/services/auth_service.dart';
import 'package:grocery_genie/services/storage_service.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('gg001_signup_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  testWidgets('Signup registers user, unlocks dashboard, and supports logout', (
    tester,
  ) async {
    final storage = StorageService(baseDirectory: tempDir);
    final auth = AuthService(storage: storage);
    final store = GenieStore(storage: storage, authService: auth)
      ..seedForTesting(authenticated: false);

    await tester.pumpWidget(GroceryGenieApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('go_to_signup_button')));
    await tester.pumpAndSettle();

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

    await tester.enterText(
      find.byKey(const Key('signup_confirm_password_field')),
      'secret123',
    );
    await tester.tap(find.byKey(const Key('signup_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('GENIE SMART BRIEF'), findsOneWidget);
    expect(store.isAuthenticated, isTrue);

    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pumpAndSettle();

    expect(store.isAuthenticated, isFalse);
    expect(find.text('GENIE SMART BRIEF'), findsNothing);
  });
}
