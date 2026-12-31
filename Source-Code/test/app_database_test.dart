import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:grocery_genie/services/app_database.dart';

void main() {
  late Directory tempDir;
  late AppDatabase db;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('gg001_db_test_');
    db = AppDatabase(baseDirectory: tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('AppDatabase initializes schema v2 tables and persists rows', () async {
    final schema = await db.readAll();
    expect(schema['schemaVersion'], AppDatabase.currentSchemaVersion);
    expect(schema[AppDatabase.tableShoppingLists], isNotEmpty);

    await db.replaceTable(AppDatabase.tableGroceryItems, [
      {'id': 'g1', 'name': 'Carrots', 'category': 'Vegetables'},
    ]);
    final rows = await db.queryTable(AppDatabase.tableGroceryItems);
    expect(rows, hasLength(1));
    expect(rows.first['name'], 'Carrots');
  });
}
