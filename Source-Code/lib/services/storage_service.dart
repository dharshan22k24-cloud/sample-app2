import 'dart:convert';
import 'dart:io';

import '../core/app_constants.dart';
import '../models/grocery_item.dart';
import '../models/home_task.dart';
import '../models/pantry_item.dart';
import '../models/purchase_record.dart';

/// Persists Grocery Genie data locally as JSON files.
class StorageService {
  StorageService({Directory? baseDirectory})
      : _baseDirectory = baseDirectory ?? Directory.systemTemp;

  final Directory _baseDirectory;

  File _file(String name) =>
      File('${_baseDirectory.path}${Platform.pathSeparator}gg001_$name.json');

  Future<Map<String, dynamic>> _readState() async {
    final file = _file('state');
    if (!await file.exists()) return {};
    try {
      final raw = await file.readAsString();
      if (raw.isEmpty) return {};
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<void> _writeState(Map<String, dynamic> state) async {
    final file = _file('state');
    await file.writeAsString(jsonEncode(state));
  }

  Future<bool> isSeeded() async {
    final state = await _readState();
    return state['seeded'] as bool? ?? false;
  }

  Future<void> markSeeded() async {
    final state = await _readState();
    state['seeded'] = true;
    await _writeState(state);
  }

  Future<double> loadBudget() async {
    final state = await _readState();
    return (state['budget'] as num?)?.toDouble() ??
        AppConstants.defaultMonthlyBudget;
  }

  Future<void> saveBudget(double budget) async {
    final state = await _readState();
    state['budget'] = budget;
    await _writeState(state);
  }

  Future<List<GroceryItem>> loadGroceryItems() =>
      _loadList('groceryItems', GroceryItem.fromJson);

  Future<void> saveGroceryItems(List<GroceryItem> items) => _saveList(
        'groceryItems',
        items.map((item) => item.toJson()).toList(),
      );

  Future<List<PantryItem>> loadPantryItems() =>
      _loadList('pantryItems', PantryItem.fromJson);

  Future<void> savePantryItems(List<PantryItem> items) => _saveList(
        'pantryItems',
        items.map((item) => item.toJson()).toList(),
      );

  Future<List<HomeTask>> loadHomeTasks() =>
      _loadList('homeTasks', HomeTask.fromJson);

  Future<void> saveHomeTasks(List<HomeTask> tasks) => _saveList(
        'homeTasks',
        tasks.map((task) => task.toJson()).toList(),
      );

  Future<List<PurchaseRecord>> loadPurchases() =>
      _loadList('purchases', PurchaseRecord.fromJson);

  Future<void> savePurchases(List<PurchaseRecord> purchases) => _saveList(
        'purchases',
        purchases.map((p) => p.toJson()).toList(),
      );

  Future<List<T>> _loadList<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final state = await _readState();
    final rawList = state[key];
    if (rawList is! List<dynamic>) return [];
    return rawList.whereType<Map<String, dynamic>>().map(fromJson).toList();
  }

  Future<void> _saveList(String key, List<Map<String, dynamic>> data) async {
    final prefs = await _readState();
    prefs[key] = data;
    await _writeState(prefs);
  }

  Future<List<Map<String, dynamic>>> loadUsers() async {
    final state = await _readState();
    final raw = state['users'];
    if (raw is! List<dynamic>) return [];
    return raw.whereType<Map<String, dynamic>>().toList();
  }

  Future<void> saveUsers(List<Map<String, dynamic>> users) async {
    final state = await _readState();
    state['users'] = users;
    await _writeState(state);
  }

  Future<Map<String, dynamic>?> loadSession() async {
    final state = await _readState();
    final raw = state['session'];
    return raw is Map<String, dynamic> ? raw : null;
  }

  Future<void> saveSession(Map<String, dynamic> session) async {
    final state = await _readState();
    state['session'] = session;
    await _writeState(state);
  }

  Future<void> clearSession() async {
    final state = await _readState();
    state.remove('session');
    await _writeState(state);
  }
}
