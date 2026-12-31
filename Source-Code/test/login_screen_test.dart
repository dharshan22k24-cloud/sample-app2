import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:grocery_genie/app.dart';
import 'package:grocery_genie/core/app_constants.dart';
import 'package:grocery_genie/providers/genie_store.dart';
import 'package:grocery_genie/services/auth_service.dart';
import 'package:grocery_genie/services/storage_service.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('gg001_login_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  testWidgets('Login page validates, rejects bad credentials, and signs in', (
    tester,
  ) async {
    final storage = StorageService(baseDirectory: tempDir);
    final auth = AuthService(storage: storage);
    await auth.register(
      name: 'Alex Morgan',
      email: 'alex@grocerygenie.app',
      password: 'secret123',
    );
    await auth.logout();

    final store = GenieStore(storage: storage, authService: auth)
      ..seedForTesting(authenticated: false);

    await tester.pumpWidget(GroceryGenieApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to ${AppConstants.appName}'), findsOneWidget);

    // Invalid password shows error banner
    await tester.enterText(
      find.byKey(const Key('login_email_field')),
      'alex@grocerygenie.app',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'wrong999',
    );
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login_error_banner')), findsOneWidget);

    // Valid credentials sign in and unlock protected dashboard
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'secret123',
    );
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('GENIE SMART BRIEF'), findsOneWidget);
  });
}
