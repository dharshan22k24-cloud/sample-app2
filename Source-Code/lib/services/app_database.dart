import 'dart:convert';
import 'dart:io';

/// Schema-versioned local JSON database for GroceryGenie (GG-001).
///
/// Organizes application data into explicit table collections:
/// `users`, `session`, `grocery_items`, `shopping_lists`, `pantry_items`,
/// `expenses`, `purchase_history`, `family_members`, `home_tasks`,
/// `profile_settings`, and `meta`.
class AppDatabase {
  AppDatabase({Directory? baseDirectory})
      : _baseDirectory = baseDirectory ?? Directory.systemTemp;

  static const int currentSchemaVersion = 2;

  static const String tableUsers = 'users';
  static const String tableSession = 'session';
  static const String tableGroceryItems = 'grocery_items';
  static const String tableShoppingLists = 'shopping_lists';
  static const String tablePantryItems = 'pantry_items';
  static const String tableExpenses = 'expenses';
  static const String tablePurchaseHistory = 'purchase_history';
  static const String tableFamilyMembers = 'family_members';
  static const String tableHomeTasks = 'home_tasks';
  static const String tableProfileSettings = 'profile_settings';
  static const String tableMeta = 'meta';

  final Directory _baseDirectory;

  File get _dbFile =>
      File('${_baseDirectory.path}${Platform.pathSeparator}gg001_database.json');

  /// Reads the full database document and runs migrations if needed.
  Future<Map<String, dynamic>> readAll() async {
    if (!await _dbFile.exists()) {
      return _emptySchema();
    }
    try {
      final raw = await _dbFile.readAsString();
      if (raw.isEmpty) return _emptySchema();
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return _emptySchema();
      return _migrateIfNeeded(decoded);
    } catch (_) {
      return _emptySchema();
    }
  }

  /// Writes the database document atomically to disk.
  Future<void> writeAll(Map<String, dynamic> db) async {
    if (!await _baseDirectory.exists()) {
      await _baseDirectory.create(recursive: true);
    }
    db['schemaVersion'] = currentSchemaVersion;
    final temp = File('${_dbFile.path}.tmp');
    await temp.writeAsString(jsonEncode(db));
    await temp.rename(_dbFile.path);
  }

  /// Returns all rows for a list-based table.
  Future<List<Map<String, dynamic>>> queryTable(String table) async {
    final db = await readAll();
    final rows = db[table];
    if (rows is! List<dynamic>) return [];
    return rows.whereType<Map<String, dynamic>>().toList();
  }

  /// Replaces all rows for a list-based table.
  Future<void> replaceTable(
    String table,
    List<Map<String, dynamic>> rows,
  ) async {
    final db = await readAll();
    db[table] = rows;
    await writeAll(db);
  }

  /// Returns a key-value table map (e.g. `meta`, `session`, `profile_settings`).
  Future<Map<String, dynamic>?> readObject(String table) async {
    final db = await readAll();
    final value = db[table];
    return value is Map<String, dynamic> ? value : null;
  }

  /// Writes or clears a key-value table map.
  Future<void> writeObject(String table, Map<String, dynamic>? value) async {
    final db = await readAll();
    if (value == null) {
      db.remove(table);
    } else {
      db[table] = value;
    }
    await writeAll(db);
  }

  Map<String, dynamic> _emptySchema() => {
        'schemaVersion': currentSchemaVersion,
        tableUsers: <Map<String, dynamic>>[],
        tableGroceryItems: <Map<String, dynamic>>[],
        tableShoppingLists: <Map<String, dynamic>>[
          {
            'id': 'shared_default',
            'name': 'Family Shared List',
            'isShared': true,
          },
        ],
        tablePantryItems: <Map<String, dynamic>>[],
        tableExpenses: <Map<String, dynamic>>[],
        tablePurchaseHistory: <Map<String, dynamic>>[],
        tableFamilyMembers: <Map<String, dynamic>>[],
        tableHomeTasks: <Map<String, dynamic>>[],
        tableMeta: <String, dynamic>{},
      };

  Map<String, dynamic> _migrateIfNeeded(Map<String, dynamic> db) {
    final version = (db['schemaVersion'] as num?)?.toInt() ?? 1;
    if (version < 2) {
      db.putIfAbsent(tableShoppingLists, () => [
            {
              'id': 'shared_default',
              'name': 'Family Shared List',
              'isShared': true,
            },
          ]);
      db.putIfAbsent(tableExpenses, () => <Map<String, dynamic>>[]);
      db.putIfAbsent(tableFamilyMembers, () => <Map<String, dynamic>>[]);
      db['schemaVersion'] = currentSchemaVersion;
    }
    return db;
  }
}
