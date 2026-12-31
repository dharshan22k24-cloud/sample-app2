import 'package:flutter/foundation.dart';

import '../core/app_constants.dart';
import '../models/app_notification.dart';
import '../models/auth_user.dart';
import '../models/family_member.dart';
import '../models/grocery_item.dart';
import '../models/home_task.dart';
import '../models/pantry_item.dart';
import '../models/profile_settings.dart';
import '../models/purchase_record.dart';
import '../models/smart_suggestion.dart';
import '../models/stock_reminder.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

/// Central state store for Grocery Genie (GG-001).
class GenieStore extends ChangeNotifier {
  GenieStore({StorageService? storage, AuthService? authService})
      : _storage = storage ?? StorageService(),
        _authService = authService ?? AuthService(storage: storage);

  final StorageService _storage;
  final AuthService _authService;

  AuthUser? _currentUser;
  final List<GroceryItem> _groceryItems = [];
  final List<PantryItem> _pantryItems = [];
  final List<HomeTask> _homeTasks = [];
  final List<PurchaseRecord> _recentPurchases = [];
  final List<AppNotification> _notifications = [];
  final List<FamilyMember> _familyMembers = [];
  final Set<String> _dismissedReminderIds = {};
  ProfileSettings _profileSettings = const ProfileSettings();
  double _monthlyBudget = AppConstants.defaultMonthlyBudget;
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;
  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  double get monthlyBudget => _monthlyBudget;

  List<GroceryItem> get groceryItems => List.unmodifiable(_groceryItems);
  List<GroceryItem> get sharedGroceryItems =>
      _groceryItems.where((item) => item.isShared).toList();
  List<PantryItem> get pantryItems => List.unmodifiable(_pantryItems);
  List<HomeTask> get homeTasks => List.unmodifiable(_homeTasks);
  List<PurchaseRecord> get recentPurchases =>
      List.unmodifiable(_recentPurchases);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  List<FamilyMember> get familyMembers => List.unmodifiable(_familyMembers);
  ProfileSettings get profileSettings => _profileSettings;
  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  double get monthlySpent => _recentPurchases.fold(
        0.0,
        (sum, record) => sum + record.totalCost,
      );

  double get budgetUsageRatio =>
      _monthlyBudget > 0 ? (monthlySpent / _monthlyBudget) : 0.0;

  bool get isBudgetWarning => budgetUsageRatio >= 0.8 && budgetUsageRatio <= 1.0;

  bool get isBudgetExceeded => budgetUsageRatio > 1.0;

  Map<String, double> get spendingByCategory {
    final map = <String, double>{};
    for (final record in _recentPurchases) {
      map[record.category] = (map[record.category] ?? 0.0) + record.totalCost;
    }
    return map;
  }

  double get estimatedBasketTotal => _groceryItems.fold(
        0.0,
        (sum, item) => sum + item.lineTotal,
      );

  double get checkedBasketTotal => _groceryItems
      .where((item) => item.isChecked)
      .fold(0.0, (sum, item) => sum + item.lineTotal);

  int get pendingGroceryCount =>
      _groceryItems.where((item) => !item.isChecked).length;

  int get checkedGroceryCount =>
      _groceryItems.where((item) => item.isChecked).length;

  List<PantryItem> get lowStockItems =>
      _pantryItems.where((item) => item.isLowStock).toList();

  /// Suggests items based on low pantry stock and previous purchase patterns.
  List<SmartSuggestion> get smartSuggestions {
    final activeNames = _groceryItems
        .where((i) => !i.isChecked)
        .map((i) => i.name.toLowerCase())
        .toSet();
    final suggestions = <SmartSuggestion>[];
    final seen = <String>{};

    // 1. Low-stock pantry items
    for (final item in lowStockItems) {
      final key = item.name.toLowerCase();
      if (!activeNames.contains(key) && seen.add(key)) {
        suggestions.add(
          SmartSuggestion(
            name: item.name,
            category: item.category == 'Produce' ? 'Vegetables' : item.category,
            unit: item.unit,
            estimatedPrice: 3.50,
            reason: 'Low in ${item.location} (${item.quantity} ${item.unit} left)',
            recommendedQty: (item.minThreshold - item.quantity + 1).clamp(1, 5),
          ),
        );
      }
    }

    // 2. Frequently purchased items from recentPurchases
    final counts = <String, int>{};
    final latest = <String, PurchaseRecord>{};
    for (final record in _recentPurchases) {
      final key = record.itemName.toLowerCase();
      counts[key] = (counts[key] ?? 0) + 1;
      latest.putIfAbsent(key, () => record);
    }
    final ranked = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    for (final entry in ranked) {
      if (activeNames.contains(entry.key) || !seen.add(entry.key)) continue;
      final rec = latest[entry.key]!;
      final unitPrice = rec.quantity > 0 ? rec.totalCost / rec.quantity : 3.0;
      suggestions.add(
        SmartSuggestion(
          name: rec.itemName,
          category: AppConstants.groceryCategories.contains(rec.category)
              ? rec.category
              : 'Vegetables',
          unit: rec.unit,
          estimatedPrice: double.parse(unitPrice.toStringAsFixed(2)),
          reason: entry.value > 1
              ? 'Bought ${entry.value} times recently'
              : 'From your recent purchases',
          recommendedQty: rec.quantity.clamp(1, 5),
        ),
      );
      if (suggestions.length >= 6) break;
    }

    return suggestions;
  }

  List<PantryItem> get expiringSoonItems => _pantryItems
      .where((item) => item.isExpiringSoon() || item.isExpired())
      .toList();

  /// Generates active reminders for low-stock or soon-expiring pantry items.
  List<StockReminder> get stockReminders {
    final reminders = <StockReminder>[];
    for (final item in _pantryItems) {
      if (_dismissedReminderIds.contains(item.id)) continue;
      if (item.isExpired()) {
        reminders.add(
          StockReminder(
            id: item.id,
            itemName: item.name,
            category: item.category,
            location: item.location,
            currentQty: item.quantity,
            unit: item.unit,
            message: 'Expired — check and replace soon',
            isUrgent: true,
          ),
        );
      } else if (item.isLowStock || item.isExpiringSoon()) {
        final reason = item.isLowStock && item.isExpiringSoon()
            ? 'Low stock & expiring soon'
            : (item.isLowStock ? 'Running low on stock' : 'Expiring within 3 days');
        reminders.add(
          StockReminder(
            id: item.id,
            itemName: item.name,
            category: item.category,
            location: item.location,
            currentQty: item.quantity,
            unit: item.unit,
            message: reason,
            isUrgent: item.quantity == 0 || item.isExpiringSoon(),
          ),
        );
      }
    }
    return reminders;
  }

  void dismissReminder(String id) {
    _dismissedReminderIds.add(id);
    notifyListeners();
  }

  int get pendingTaskCount =>
      _homeTasks.where((task) => !task.isCompleted).length;

  int get completedTaskCount =>
      _homeTasks.where((task) => task.isCompleted).length;

  /// Loads persisted data or seeds starter items on first launch.
  Future<void> initialize() async {
    if (_isLoaded) return;
    final seeded = await _storage.isSeeded();
    if (!seeded) {
      _seedDefaults();
      await Future.wait([
        _storage.saveGroceryItems(_groceryItems),
        _storage.savePantryItems(_pantryItems),
        _storage.saveHomeTasks(_homeTasks),
        _storage.savePurchases(_recentPurchases),
        _storage.saveBudget(_monthlyBudget),
        _storage.markSeeded(),
      ]);
    } else {
      _groceryItems
        ..clear()
        ..addAll(await _storage.loadGroceryItems());
      _pantryItems
        ..clear()
        ..addAll(await _storage.loadPantryItems());
      _homeTasks
        ..clear()
        ..addAll(await _storage.loadHomeTasks());
      _recentPurchases
        ..clear()
        ..addAll(await _storage.loadPurchases());
      _monthlyBudget = await _storage.loadBudget();
    }
    _currentUser = await _authService.restoreSession();
    _isLoaded = true;
    notifyListeners();
  }

  /// Registers a new user and signs them in.
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _currentUser = await _authService.register(
      name: name,
      email: email,
      password: password,
    );
    notifyListeners();
  }

  /// Signs in an existing user with email and password.
  Future<void> login({
    required String email,
    required String password,
  }) async {
    _currentUser = await _authService.login(
      email: email,
      password: password,
    );
    notifyListeners();
  }

  /// Signs out the active user and clears the persisted session.
  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    notifyListeners();
  }

  /// Seeds a realistic initial state for first-time users and widget tests.
  void seedForTesting({bool authenticated = false}) {
    _seedDefaults();
    _currentUser = authenticated
        ? const AuthUser(name: 'Alex Morgan', email: 'alex@grocerygenie.app')
        : null;
    _isLoaded = true;
    notifyListeners();
  }

  void _seedDefaults() {
    final now = DateTime.now();
    _groceryItems
      ..clear()
      ..addAll([
        const GroceryItem(
          id: 'g1',
          name: 'Organic Avocados',
          category: 'Fruits',
          quantity: 4,
          unit: 'pcs',
          estimatedPrice: 1.50,
          addedBy: 'Alex',
          isShared: true,
        ),
        const GroceryItem(
          id: 'g2',
          name: 'Almond Milk',
          category: 'Dairy',
          quantity: 2,
          unit: 'bottle',
          estimatedPrice: 3.40,
          addedBy: 'Maya',
          isShared: true,
        ),
        const GroceryItem(
          id: 'g3',
          name: 'Roasted Almonds',
          category: 'Snacks',
          quantity: 1,
          unit: 'pack',
          estimatedPrice: 4.50,
          isChecked: true,
          addedBy: 'Alex',
          isShared: false,
        ),
        const GroceryItem(
          id: 'g4',
          name: 'Dishwasher Pods',
          category: 'Household Essentials',
          quantity: 1,
          unit: 'box',
          estimatedPrice: 11.20,
          addedBy: 'Sam',
          isShared: true,
        ),
      ]);

    _pantryItems
      ..clear()
      ..addAll([
        PantryItem(
          id: 'p1',
          name: 'Greek Yogurt',
          category: 'Dairy',
          quantity: 1,
          unit: 'pack',
          minThreshold: 2,
          location: 'Fridge',
          expiryDate: now.add(const Duration(days: 2)),
        ),
        const PantryItem(
          id: 'p2',
          name: 'Basmati Rice',
          category: 'Pantry',
          quantity: 3,
          unit: 'kg',
          minThreshold: 1,
          location: 'Pantry',
        ),
        PantryItem(
          id: 'p3',
          name: 'Fresh Spinach',
          category: 'Produce',
          quantity: 1,
          unit: 'pack',
          minThreshold: 1,
          location: 'Fridge',
          expiryDate: now.add(const Duration(days: 1)),
        ),
        const PantryItem(
          id: 'p4',
          name: 'Olive Oil',
          category: 'Pantry',
          quantity: 1,
          unit: 'bottle',
          minThreshold: 1,
          location: 'Pantry',
        ),
      ]);

    _homeTasks
      ..clear()
      ..addAll([
        const HomeTask(
          id: 't1',
          title: 'Wipe kitchen counters & sink',
          room: 'Kitchen',
          priority: TaskPriority.high,
          dueLabel: 'Today',
        ),
        const HomeTask(
          id: 't2',
          title: 'Run laundry & fold towels',
          room: 'Laundry',
          priority: TaskPriority.medium,
          dueLabel: 'Today',
        ),
        const HomeTask(
          id: 't3',
          title: 'Check fridge expiry dates',
          room: 'Kitchen',
          isCompleted: true,
          priority: TaskPriority.low,
          dueLabel: 'Done',
        ),
        const HomeTask(
          id: 't4',
          title: 'Restock bathroom essentials',
          room: 'General',
          priority: TaskPriority.medium,
          dueLabel: 'Tomorrow',
        ),
      ]);

    _recentPurchases
      ..clear()
      ..addAll([
        PurchaseRecord(
          id: 'pr1',
          itemName: 'Extra Virgin Olive Oil',
          category: 'Pantry',
          quantity: 1,
          unit: 'bottle',
          totalCost: 14.50,
          purchasedAt: now.subtract(const Duration(days: 1)),
        ),
        PurchaseRecord(
          id: 'pr2',
          itemName: 'Fresh Strawberries',
          category: 'Produce',
          quantity: 2,
          unit: 'pack',
          totalCost: 8.80,
          purchasedAt: now.subtract(const Duration(days: 2)),
        ),
        PurchaseRecord(
          id: 'pr3',
          itemName: 'Whole Grain Oats',
          category: 'Pantry',
          quantity: 1,
          unit: 'kg',
          totalCost: 5.20,
          purchasedAt: now.subtract(const Duration(days: 4)),
        ),
      ]);

    _notifications
      ..clear()
      ..addAll([
        AppNotification(
          id: 'n1',
          title: 'Low stock: Greek Yogurt',
          body: 'Only 1 pack remaining in Fridge. Add to your shopping list.',
          type: NotificationType.lowStock,
          createdAt: now.subtract(const Duration(hours: 2)),
        ),
        AppNotification(
          id: 'n2',
          title: 'Shared list updated',
          body: 'Maya added Almond Milk (2 bottles) to the family list.',
          type: NotificationType.shoppingList,
          createdAt: now.subtract(const Duration(hours: 5)),
        ),
      ]);

    _familyMembers
      ..clear()
      ..addAll([
        const FamilyMember(
          id: 'fm1',
          name: 'Alex Morgan',
          email: 'alex@grocerygenie.app',
          role: FamilyRole.owner,
        ),
        const FamilyMember(
          id: 'fm2',
          name: 'Maya Morgan',
          email: 'maya@grocerygenie.app',
          role: FamilyRole.editor,
        ),
        const FamilyMember(
          id: 'fm3',
          name: 'Sam Morgan',
          email: 'sam@grocerygenie.app',
          role: FamilyRole.viewer,
        ),
      ]);
  }

  void inviteFamilyMember({
    required String name,
    required String email,
    FamilyRole role = FamilyRole.editor,
  }) {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    if (cleanName.isEmpty || !AuthService.isValidEmail(cleanEmail)) return;
    if (_familyMembers.any((m) => m.email.toLowerCase() == cleanEmail)) return;

    _familyMembers.add(
      FamilyMember(
        id: _nextId('fm'),
        name: cleanName,
        email: cleanEmail,
        role: role,
        isPending: true,
      ),
    );
    pushNotification(
      title: 'Family invite sent',
      body: 'Invited $cleanName ($cleanEmail) as ${role.name}.',
      type: NotificationType.family,
    );
  }

  void updateFamilyRole(String id, FamilyRole role) {
    final idx = _familyMembers.indexWhere((m) => m.id == id);
    if (idx == -1) return;
    _familyMembers[idx] = _familyMembers[idx].copyWith(role: role);
    notifyListeners();
  }

  void removeFamilyMember(String id) {
    _familyMembers.removeWhere((m) => m.id == id && m.role != FamilyRole.owner);
    notifyListeners();
  }

  /// Updates the current user's profile display name and email.
  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    if (cleanName.isEmpty || !AuthService.isValidEmail(cleanEmail)) return;
    _currentUser = AuthUser(name: cleanName, email: cleanEmail);
    await _storage.saveSession(_currentUser!.toJson());
    notifyListeners();
  }

  /// Updates account preferences such as household name, currency, and theme.
  void updateProfileSettings(ProfileSettings settings) {
    _profileSettings = settings;
    notifyListeners();
  }

  void pushNotification({
    required String title,
    required String body,
    required NotificationType type,
  }) {
    _notifications.insert(
      0,
      AppNotification(
        id: _nextId('n'),
        title: title,
        body: body,
        type: type,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx == -1) return;
    _notifications[idx] = _notifications[idx].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  void clearNotifications() {
    _notifications.clear();
    notifyListeners();
  }

  Future<void> updateBudget(double budget) async {
    _monthlyBudget = budget < 0 ? 0 : budget;
    if (isBudgetExceeded) {
      pushNotification(
        title: 'Budget exceeded',
        body:
            'Monthly spending (\$${monthlySpent.toStringAsFixed(2)}) exceeds \$${_monthlyBudget.toStringAsFixed(0)}.',
        type: NotificationType.budget,
      );
    } else if (isBudgetWarning) {
      pushNotification(
        title: 'Budget alert',
        body:
            'You have used ${(budgetUsageRatio * 100).toStringAsFixed(0)}% of your monthly budget.',
        type: NotificationType.budget,
      );
    } else {
      notifyListeners();
    }
    await _storage.saveBudget(_monthlyBudget);
  }

  Future<void> recordExpense({
    required String itemName,
    required String category,
    required int quantity,
    required String unit,
    required double totalCost,
    DateTime? purchasedAt,
  }) async {
    final trimmed = itemName.trim();
    if (trimmed.isEmpty || totalCost < 0) return;

    _recentPurchases.insert(
      0,
      PurchaseRecord(
        id: _nextId('pr'),
        itemName: trimmed,
        category: category,
        quantity: quantity < 1 ? 1 : quantity,
        unit: unit,
        totalCost: totalCost,
        purchasedAt: purchasedAt ?? DateTime.now(),
      ),
    );
    notifyListeners();
    await _storage.savePurchases(_recentPurchases);
  }

  Future<void> removePurchaseRecord(String id) async {
    _recentPurchases.removeWhere((p) => p.id == id);
    notifyListeners();
    await _storage.savePurchases(_recentPurchases);
  }

  Future<void> addGroceryItem({
    required String name,
    required String category,
    required int quantity,
    required String unit,
    required double estimatedPrice,
    String note = '',
    String? addedBy,
    bool isShared = true,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final existingIndex = _groceryItems.indexWhere(
      (item) => item.name.toLowerCase() == trimmed.toLowerCase(),
    );
    if (existingIndex != -1) {
      final current = _groceryItems[existingIndex];
      _groceryItems[existingIndex] = current.copyWith(
        quantity: current.quantity + quantity,
        isChecked: false,
        isShared: isShared || current.isShared,
      );
    } else {
      _groceryItems.insert(
        0,
        GroceryItem(
          id: _nextId('g'),
          name: trimmed,
          category: category,
          quantity: quantity < 1 ? 1 : quantity,
          unit: unit,
          estimatedPrice: estimatedPrice < 0 ? 0 : estimatedPrice,
          note: note.trim(),
          addedBy: addedBy ?? _currentUser?.name.split(' ').first ?? 'You',
          isShared: isShared,
        ),
      );
    }
    notifyListeners();
    await _storage.saveGroceryItems(_groceryItems);
  }

  Future<void> updateGroceryItem({
    required String id,
    required String name,
    required String category,
    required int quantity,
    required String unit,
    required double estimatedPrice,
    String note = '',
    bool? isShared,
  }) async {
    final index = _groceryItems.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    _groceryItems[index] = _groceryItems[index].copyWith(
      name: trimmed,
      category: category,
      quantity: quantity < 1 ? 1 : quantity,
      unit: unit,
      estimatedPrice: estimatedPrice < 0 ? 0 : estimatedPrice,
      note: note.trim(),
      isShared: isShared,
    );
    notifyListeners();
    await _storage.saveGroceryItems(_groceryItems);
  }

  Future<void> toggleItemShared(String id) async {
    final index = _groceryItems.indexWhere((item) => item.id == id);
    if (index == -1) return;
    _groceryItems[index] = _groceryItems[index].copyWith(
      isShared: !_groceryItems[index].isShared,
    );
    notifyListeners();
    await _storage.saveGroceryItems(_groceryItems);
  }

  Future<void> toggleGroceryItem(String id) async {
    final index = _groceryItems.indexWhere((item) => item.id == id);
    if (index == -1) return;
    _groceryItems[index] = _groceryItems[index].copyWith(
      isChecked: !_groceryItems[index].isChecked,
    );
    notifyListeners();
    await _storage.saveGroceryItems(_groceryItems);
  }

  Future<void> removeGroceryItem(String id) async {
    _groceryItems.removeWhere((item) => item.id == id);
    notifyListeners();
    await _storage.saveGroceryItems(_groceryItems);
  }

  /// Moves all checked grocery items into the pantry and removes them from the list.
  Future<int> restockCheckedToPantry() async {
    final checked = _groceryItems.where((item) => item.isChecked).toList();
    if (checked.isEmpty) return 0;

    for (final item in checked) {
      final pantryIndex = _pantryItems.indexWhere(
        (p) => p.name.toLowerCase() == item.name.toLowerCase(),
      );
      if (pantryIndex != -1) {
        final existing = _pantryItems[pantryIndex];
        _pantryItems[pantryIndex] = existing.copyWith(
          quantity: existing.quantity + item.quantity,
        );
      } else {
        _pantryItems.insert(
          0,
          PantryItem(
            id: _nextId('p'),
            name: item.name,
            category: item.category,
            quantity: item.quantity,
            unit: item.unit,
            minThreshold: 1,
            location: item.category == 'Dairy' || item.category == 'Produce'
                ? 'Fridge'
                : (item.category == 'Frozen' ? 'Freezer' : 'Pantry'),
          ),
        );
      }
      _recentPurchases.insert(
        0,
        PurchaseRecord(
          id: _nextId('pr'),
          itemName: item.name,
          category: item.category,
          quantity: item.quantity,
          unit: item.unit,
          totalCost: item.lineTotal,
          purchasedAt: DateTime.now(),
        ),
      );
    }
    _groceryItems.removeWhere((item) => item.isChecked);
    notifyListeners();
    await Future.wait([
      _storage.saveGroceryItems(_groceryItems),
      _storage.savePantryItems(_pantryItems),
      _storage.savePurchases(_recentPurchases),
    ]);
    return checked.length;
  }

  Future<void> addPantryItem({
    required String name,
    required String category,
    required int quantity,
    required String unit,
    required int minThreshold,
    required String location,
    DateTime? expiryDate,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    _pantryItems.insert(
      0,
      PantryItem(
        id: _nextId('p'),
        name: trimmed,
        category: category,
        quantity: quantity < 0 ? 0 : quantity,
        unit: unit,
        minThreshold: minThreshold < 0 ? 0 : minThreshold,
        location: location,
        expiryDate: expiryDate,
      ),
    );
    notifyListeners();
    await _storage.savePantryItems(_pantryItems);
  }

  Future<void> adjustPantryQuantity(String id, int delta) async {
    final index = _pantryItems.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final nextQty = (_pantryItems[index].quantity + delta).clamp(0, 999);
    _pantryItems[index] = _pantryItems[index].copyWith(quantity: nextQty);
    notifyListeners();
    await _storage.savePantryItems(_pantryItems);
  }

  Future<void> removePantryItem(String id) async {
    _pantryItems.removeWhere((item) => item.id == id);
    notifyListeners();
    await _storage.savePantryItems(_pantryItems);
  }

  /// Adds a low-stock pantry item straight onto the grocery shopping list.
  Future<void> sendPantryItemToShoppingList(PantryItem item) async {
    final needed = (item.minThreshold - item.quantity + 1).clamp(1, 10);
    await addGroceryItem(
      name: item.name,
      category: item.category,
      quantity: needed,
      unit: item.unit,
      estimatedPrice: 3.00,
    );
  }

  Future<void> addHomeTask({
    required String title,
    required String room,
    TaskPriority priority = TaskPriority.medium,
    String dueLabel = 'Today',
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;

    _homeTasks.insert(
      0,
      HomeTask(
        id: _nextId('t'),
        title: trimmed,
        room: room,
        priority: priority,
        dueLabel: dueLabel.trim().isEmpty ? 'Today' : dueLabel.trim(),
      ),
    );
    notifyListeners();
    await _storage.saveHomeTasks(_homeTasks);
  }

  Future<void> toggleHomeTask(String id) async {
    final index = _homeTasks.indexWhere((task) => task.id == id);
    if (index == -1) return;
    _homeTasks[index] = _homeTasks[index].copyWith(
      isCompleted: !_homeTasks[index].isCompleted,
    );
    notifyListeners();
    await _storage.saveHomeTasks(_homeTasks);
  }

  Future<void> removeHomeTask(String id) async {
    _homeTasks.removeWhere((task) => task.id == id);
    notifyListeners();
    await _storage.saveHomeTasks(_homeTasks);
  }

  String _nextId(String prefix) =>
      '$prefix${DateTime.now().microsecondsSinceEpoch}';
}
