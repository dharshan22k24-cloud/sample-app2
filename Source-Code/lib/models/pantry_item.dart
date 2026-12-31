/// Represents an item currently tracked in the home pantry or fridge.
class PantryItem {
  const PantryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.minThreshold,
    required this.location,
    this.expiryDate,
  });

  final String id;
  final String name;
  final String category;
  final int quantity;
  final String unit;
  final int minThreshold;
  final String location;
  final DateTime? expiryDate;

  bool get isLowStock => quantity <= minThreshold;

  bool isExpiringSoon([DateTime? reference]) {
    if (expiryDate == null) return false;
    final now = reference ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(expiryDate!.year, expiryDate!.month, expiryDate!.day);
    final diff = exp.difference(today).inDays;
    return diff >= 0 && diff <= 3;
  }

  bool isExpired([DateTime? reference]) {
    if (expiryDate == null) return false;
    final now = reference ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(expiryDate!.year, expiryDate!.month, expiryDate!.day);
    return exp.isBefore(today);
  }

  PantryItem copyWith({
    String? id,
    String? name,
    String? category,
    int? quantity,
    String? unit,
    int? minThreshold,
    String? location,
    DateTime? expiryDate,
    bool clearExpiry = false,
  }) {
    return PantryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      minThreshold: minThreshold ?? this.minThreshold,
      location: location ?? this.location,
      expiryDate: clearExpiry ? null : (expiryDate ?? this.expiryDate),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'quantity': quantity,
        'unit': unit,
        'minThreshold': minThreshold,
        'location': location,
        'expiryDate': expiryDate?.toIso8601String(),
      };

  factory PantryItem.fromJson(Map<String, dynamic> json) {
    final expiryRaw = json['expiryDate'] as String?;
    return PantryItem(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String? ?? 'Pantry',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unit: json['unit'] as String? ?? 'pcs',
      minThreshold: (json['minThreshold'] as num?)?.toInt() ?? 1,
      location: json['location'] as String? ?? 'Pantry',
      expiryDate: expiryRaw != null ? DateTime.tryParse(expiryRaw) : null,
    );
  }
}
