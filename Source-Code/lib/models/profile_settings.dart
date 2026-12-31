/// User-configurable account and household preferences for GroceryGenie.
class ProfileSettings {
  const ProfileSettings({
    this.householdName = 'Morgan Family',
    this.currencySymbol = '\$',
    this.lowStockAlerts = true,
    this.budgetAlerts = true,
    this.preferDarkMode = false,
  });

  final String householdName;
  final String currencySymbol;
  final bool lowStockAlerts;
  final bool budgetAlerts;
  final bool preferDarkMode;

  ProfileSettings copyWith({
    String? householdName,
    String? currencySymbol,
    bool? lowStockAlerts,
    bool? budgetAlerts,
    bool? preferDarkMode,
  }) {
    return ProfileSettings(
      householdName: householdName ?? this.householdName,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      lowStockAlerts: lowStockAlerts ?? this.lowStockAlerts,
      budgetAlerts: budgetAlerts ?? this.budgetAlerts,
      preferDarkMode: preferDarkMode ?? this.preferDarkMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'householdName': householdName,
        'currencySymbol': currencySymbol,
        'lowStockAlerts': lowStockAlerts,
        'budgetAlerts': budgetAlerts,
        'preferDarkMode': preferDarkMode,
      };

  factory ProfileSettings.fromJson(Map<String, dynamic> json) {
    return ProfileSettings(
      householdName: json['householdName'] as String? ?? 'Morgan Family',
      currencySymbol: json['currencySymbol'] as String? ?? '\$',
      lowStockAlerts: json['lowStockAlerts'] as bool? ?? true,
      budgetAlerts: json['budgetAlerts'] as bool? ?? true,
      preferDarkMode: json['preferDarkMode'] as bool? ?? false,
    );
  }
}
