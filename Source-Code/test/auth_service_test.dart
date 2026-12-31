import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:grocery_genie/services/auth_service.dart';
import 'package:grocery_genie/services/storage_service.dart';

void main() {
  late Directory tempDir;
  late StorageService storage;
  late AuthService auth;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('gg001_auth_test_');
    storage = StorageService(baseDirectory: tempDir);
    auth = AuthService(storage: storage);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('register hashes password with salt and persists session', () async {
    final user = await auth.register(
      name: 'Alex Morgan',
      email: 'alex@grocerygenie.app',
      password: 'secret123',
    );

    expect(user.email, 'alex@grocerygenie.app');
    final storedUsers = await storage.loadUsers();
    expect(storedUsers, hasLength(1));
    expect(storedUsers.first['passwordHash'], isNot('secret123'));
    expect(storedUsers.first['salt'], isNotEmpty);

    final restored = await auth.restoreSession();
    expect(restored?.email, 'alex@grocerygenie.app');
  });

  test('duplicate email and invalid credentials throw AuthException', () async {
    await auth.register(
      name: 'Alex Morgan',
      email: 'alex@grocerygenie.app',
      password: 'secret123',
    );

    await expectLater(
      auth.register(
        name: 'Alex Two',
        email: 'alex@grocerygenie.app',
        password: 'secret123',
      ),
      throwsA(isA<AuthException>()),
    );

    await auth.logout();
    expect(await auth.restoreSession(), isNull);

    await expectLater(
      auth.login(email: 'alex@grocerygenie.app', password: 'wrong123'),
      throwsA(isA<AuthException>()),
    );

    final signedIn = await auth.login(
      email: 'alex@grocerygenie.app',
      password: 'secret123',
    );
    expect(signedIn.name, 'Alex Morgan');
  });
}
