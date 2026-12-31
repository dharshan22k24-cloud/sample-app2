import 'dart:io';

import '../core/app_constants.dart';
import '../models/grocery_item.dart';
import '../models/home_task.dart';
import '../models/pantry_item.dart';
import '../models/purchase_record.dart';
import 'app_database.dart';

/// Persists GroceryGenie data using the schema-versioned [AppDatabase].
class StorageService {
  StorageService({Directory? baseDirectory, AppDatabase? database})
      : _db = database ?? AppDatabase(baseDirectory: baseDirectory);

  final AppDatabase _db;

  AppDatabase get database => _db;

  Future<bool> isSeeded() async {
    final meta = await _db.readObject(AppDatabase.tableMeta);
    return meta?['seeded'] as bool? ?? false;
  }

  Future<void> markSeeded() async {
    final meta = await _db.readObject(AppDatabase.tableMeta) ?? {};
    meta['seeded'] = true;
    await _db.writeObject(AppDatabase.tableMeta, meta);
  }

  Future<double> loadBudget() async {
    final meta = await _db.readObject(AppDatabase.tableMeta);
    return (meta?['budget'] as num?)?.toDouble() ??
        AppConstants.defaultMonthlyBudget;
  }

  Future<void> saveBudget(double budget) async {
    final meta = await _db.readObject(AppDatabase.tableMeta) ?? {};
    meta['budget'] = budget;
    await _db.writeObject(AppDatabase.tableMeta, meta);
  }

  Future<List<GroceryItem>> loadGroceryItems() async {
    final rows = await _db.queryTable(AppDatabase.tableGroceryItems);
    return rows.map(GroceryItem.fromJson).toList();
  }

  Future<void> saveGroceryItems(List<GroceryItem> items) => _db.replaceTable(
        AppDatabase.tableGroceryItems,
        items.map((item) => item.toJson()).toList(),
      );

  Future<List<PantryItem>> loadPantryItems() async {
    final rows = await _db.queryTable(AppDatabase.tablePantryItems);
    return rows.map(PantryItem.fromJson).toList();
  }

  Future<void> savePantryItems(List<PantryItem> items) => _db.replaceTable(
        AppDatabase.tablePantryItems,
        items.map((item) => item.toJson()).toList(),
      );

  Future<List<HomeTask>> loadHomeTasks() async {
    final rows = await _db.queryTable(AppDatabase.tableHomeTasks);
    return rows.map(HomeTask.fromJson).toList();
  }

  Future<void> saveHomeTasks(List<HomeTask> tasks) => _db.replaceTable(
        AppDatabase.tableHomeTasks,
        tasks.map((task) => task.toJson()).toList(),
      );

  Future<List<PurchaseRecord>> loadPurchases() async {
    final rows = await _db.queryTable(AppDatabase.tablePurchaseHistory);
    return rows.map(PurchaseRecord.fromJson).toList();
  }

  Future<void> savePurchases(List<PurchaseRecord> purchases) async {
    final serialized = purchases.map((p) => p.toJson()).toList();
    await _db.replaceTable(AppDatabase.tablePurchaseHistory, serialized);
    await _db.replaceTable(AppDatabase.tableExpenses, serialized);
  }

  Future<List<Map<String, dynamic>>> loadUsers() =>
      _db.queryTable(AppDatabase.tableUsers);

  Future<void> saveUsers(List<Map<String, dynamic>> users) =>
      _db.replaceTable(AppDatabase.tableUsers, users);

  Future<Map<String, dynamic>?> loadSession() =>
      _db.readObject(AppDatabase.tableSession);

  Future<void> saveSession(Map<String, dynamic> session) =>
      _db.writeObject(AppDatabase.tableSession, session);

  Future<void> clearSession() =>
      _db.writeObject(AppDatabase.tableSession, null);
}
