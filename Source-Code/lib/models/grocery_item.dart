/// Represents an item on the smart grocery shopping list.
class GroceryItem {
  const GroceryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.estimatedPrice,
    this.isChecked = false,
    this.note = '',
    this.addedBy = 'You',
    this.isShared = true,
  });

  final String id;
  final String name;
  final String category;
  final int quantity;
  final String unit;
  final double estimatedPrice;
  final bool isChecked;
  final String note;
  final String addedBy;
  final bool isShared;

  double get lineTotal => estimatedPrice * quantity;

  GroceryItem copyWith({
    String? id,
    String? name,
    String? category,
    int? quantity,
    String? unit,
    double? estimatedPrice,
    bool? isChecked,
    String? note,
    String? addedBy,
    bool? isShared,
  }) {
    return GroceryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      isChecked: isChecked ?? this.isChecked,
      note: note ?? this.note,
      addedBy: addedBy ?? this.addedBy,
      isShared: isShared ?? this.isShared,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'quantity': quantity,
        'unit': unit,
        'estimatedPrice': estimatedPrice,
        'isChecked': isChecked,
        'note': note,
        'addedBy': addedBy,
        'isShared': isShared,
      };

  factory GroceryItem.fromJson(Map<String, dynamic> json) {
    return GroceryItem(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String? ?? 'Vegetables',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unit: json['unit'] as String? ?? 'pcs',
      estimatedPrice: (json['estimatedPrice'] as num?)?.toDouble() ?? 0.0,
      isChecked: json['isChecked'] as bool? ?? false,
      note: json['note'] as String? ?? '',
      addedBy: json['addedBy'] as String? ?? 'You',
      isShared: json['isShared'] as bool? ?? true,
    );
  }
}
