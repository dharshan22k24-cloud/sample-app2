/// Reminder for a frequently purchased or low-stock item that may run out soon.
class StockReminder {
  const StockReminder({
    required this.id,
    required this.itemName,
    required this.category,
    required this.location,
    required this.currentQty,
    required this.unit,
    required this.message,
    this.isUrgent = false,
  });

  final String id;
  final String itemName;
  final String category;
  final String location;
  final int currentQty;
  final String unit;
  final String message;
  final bool isUrgent;
}
