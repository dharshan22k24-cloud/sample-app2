/// Represents a smart grocery suggestion derived from household patterns.
class SmartSuggestion {
  const SmartSuggestion({
    required this.name,
    required this.category,
    required this.unit,
    required this.estimatedPrice,
    required this.reason,
    required this.recommendedQty,
  });

  final String name;
  final String category;
  final String unit;
  final double estimatedPrice;
  final String reason;
  final int recommendedQty;
}
