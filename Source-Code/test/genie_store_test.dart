import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:grocery_genie/models/home_task.dart';
import 'package:grocery_genie/providers/genie_store.dart';
import 'package:grocery_genie/services/storage_service.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('gg001_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('initialize seeds starter data on first launch', () async {
    final store = GenieStore(storage: StorageService(baseDirectory: tempDir));
    await store.initialize();

    expect(store.isLoaded, isTrue);
    expect(store.groceryItems, isNotEmpty);
    expect(store.pantryItems, isNotEmpty);
    expect(store.homeTasks, isNotEmpty);
  });

  test('add, toggle, and restock grocery items to pantry', () async {
    final store = GenieStore(storage: StorageService(baseDirectory: tempDir));
    await store.initialize();

    final initialPantryCount = store.pantryItems.length;
    await store.addGroceryItem(
      name: 'Oat Milk',
      category: 'Dairy',
      quantity: 2,
      unit: 'bottle',
      estimatedPrice: 3.50,
    );

    final added = store.groceryItems.firstWhere((i) => i.name == 'Oat Milk');
    expect(added.lineTotal, 7.0);

    await store.updateGroceryItem(
      id: added.id,
      name: 'Oat Milk Barista',
      category: 'Beverages',
      quantity: 3,
      unit: 'bottle',
      estimatedPrice: 4.0,
    );
    final updated = store.groceryItems.firstWhere((i) => i.id == added.id);
    expect(updated.category, 'Beverages');
    expect(updated.lineTotal, 12.0);

    await store.toggleGroceryItem(added.id);
    final moved = await store.restockCheckedToPantry();

    expect(moved, greaterThanOrEqualTo(2));
    expect(store.groceryItems.any((i) => i.id == added.id), isFalse);
    expect(store.pantryItems.length, greaterThan(initialPantryCount));
    expect(store.pantryItems.any((p) => p.name == 'Oat Milk Barista'), isTrue);
    expect(
      store.recentPurchases.any((p) => p.itemName == 'Oat Milk Barista'),
      isTrue,
    );
  });

  test('pantry quantity adjustment triggers low-stock alert', () async {
    final store = GenieStore(storage: StorageService(baseDirectory: tempDir));
    await store.initialize();

    final rice = store.pantryItems.firstWhere((p) => p.name == 'Basmati Rice');
    expect(rice.isLowStock, isFalse);

    await store.adjustPantryQuantity(rice.id, -2);
    final updated = store.pantryItems.firstWhere((p) => p.id == rice.id);
    expect(updated.quantity, 1);
    expect(updated.isLowStock, isTrue);
  });

  test('home tasks can be added, toggled, and removed', () async {
    final store = GenieStore(storage: StorageService(baseDirectory: tempDir));
    await store.initialize();

    await store.addHomeTask(
      title: 'Clean oven',
      room: 'Kitchen',
      priority: TaskPriority.high,
    );
    final task = store.homeTasks.firstWhere((t) => t.title == 'Clean oven');
    expect(task.isCompleted, isFalse);

    await store.toggleHomeTask(task.id);
    expect(
      store.homeTasks.firstWhere((t) => t.id == task.id).isCompleted,
      isTrue,
    );

    await store.removeHomeTask(task.id);
    expect(store.homeTasks.any((t) => t.id == task.id), isFalse);
  });

  test('shared shopping list toggle updates shared filter', () async {
    final store = GenieStore(storage: StorageService(baseDirectory: tempDir));
    await store.initialize();

    final initialShared = store.sharedGroceryItems.length;
    final personalItem = store.groceryItems.firstWhere((i) => !i.isShared);

    await store.toggleItemShared(personalItem.id);
    expect(store.sharedGroceryItems.length, initialShared + 1);
  });

  test('smartSuggestions ranks low-stock and recently purchased items', () async {
    final store = GenieStore(storage: StorageService(baseDirectory: tempDir));
    await store.initialize();

    final suggestions = store.smartSuggestions;
    expect(suggestions, isNotEmpty);
    expect(suggestions.any((s) => s.reason.contains('Low in')), isTrue);
  });

  test('stockReminders flags low-stock items and supports dismissal', () async {
    final store = GenieStore(storage: StorageService(baseDirectory: tempDir));
    await store.initialize();

    final reminders = store.stockReminders;
    expect(reminders, isNotEmpty);
    final first = reminders.first;
    store.dismissReminder(first.id);
    expect(store.stockReminders.any((r) => r.id == first.id), isFalse);
  });

  test('budget warning and exceeded thresholds compute accurately', () async {
    final store = GenieStore(storage: StorageService(baseDirectory: tempDir));
    await store.initialize();

    await store.updateBudget(store.monthlySpent / 0.85);
    expect(store.isBudgetWarning, isTrue);
    expect(store.isBudgetExceeded, isFalse);

    await store.updateBudget(10);
    expect(store.isBudgetExceeded, isTrue);
  });

  test('recordExpense and removePurchaseRecord update purchase history', () async {
    final store = GenieStore(storage: StorageService(baseDirectory: tempDir));
    await store.initialize();

    final initialCount = store.recentPurchases.length;
    await store.recordExpense(
      itemName: 'Sparkling Water',
      category: 'Beverages',
      quantity: 2,
      unit: 'pack',
      totalCost: 9.50,
    );
    expect(store.recentPurchases.length, initialCount + 1);
    final created = store.recentPurchases.first;
    expect(created.itemName, 'Sparkling Water');

    await store.removePurchaseRecord(created.id);
    expect(store.recentPurchases.length, initialCount);
  });

  test('updateProfile and updateProfileSettings persist user preferences', () async {
    final store = GenieStore(storage: StorageService(baseDirectory: tempDir));
    await store.initialize();

    await store.updateProfile(name: 'Maya Rao', email: 'maya@grocerygenie.app');
    expect(store.currentUser?.name, 'Maya Rao');
    expect(store.currentUser?.email, 'maya@grocerygenie.app');

    store.updateProfileSettings(
      store.profileSettings.copyWith(
        householdName: 'Rao Home',
        currencySymbol: '₹',
        preferDarkMode: true,
      ),
    );
    expect(store.profileSettings.householdName, 'Rao Home');
    expect(store.profileSettings.currencySymbol, '₹');
    expect(store.profileSettings.preferDarkMode, isTrue);
  });
}
