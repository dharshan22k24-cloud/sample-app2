/// Represents a completed grocery purchase or pantry restock event.
class PurchaseRecord {
  const PurchaseRecord({
    required this.id,
    required this.itemName,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.totalCost,
    required this.purchasedAt,
  });

  final String id;
  final String itemName;
  final String category;
  final int quantity;
  final String unit;
  final double totalCost;
  final DateTime purchasedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'itemName': itemName,
        'category': category,
        'quantity': quantity,
        'unit': unit,
        'totalCost': totalCost,
        'purchasedAt': purchasedAt.toIso8601String(),
      };

  factory PurchaseRecord.fromJson(Map<String, dynamic> json) {
    return PurchaseRecord(
      id: json['id'] as String,
      itemName: json['itemName'] as String? ?? 'Item',
      category: json['category'] as String? ?? 'Pantry',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unit: json['unit'] as String? ?? 'pcs',
      totalCost: (json['totalCost'] as num?)?.toDouble() ?? 0.0,
      purchasedAt: DateTime.tryParse(json['purchasedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
