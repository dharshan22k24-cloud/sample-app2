/// Application-wide constants for Grocery Genie (GG-001).
abstract final class AppConstants {
  static const String appName = 'Grocery Genie';
  static const String appId = 'GG-001';
  static const String appTagline = 'Smart grocery shopping & home management';

  static const double defaultMonthlyBudget = 250.0;

  static const List<String> groceryCategories = [
    'Produce',
    'Dairy',
    'Bakery',
    'Pantry',
    'Frozen',
    'Beverages',
    'Household',
  ];

  static const List<String> pantryLocations = [
    'Fridge',
    'Pantry',
    'Freezer',
    'Utility',
  ];

  static const List<String> homeRooms = [
    'Kitchen',
    'Living Room',
    'Laundry',
    'General',
  ];

  static const List<String> commonUnits = [
    'pcs',
    'kg',
    'g',
    'L',
    'ml',
    'pack',
    'bottle',
    'box',
  ];
}
