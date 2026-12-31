import '../models/grocery_item.dart';

/// Sample price quote for a grocery item at a nearby store.
class StoreQuote {
  const StoreQuote({
    required this.storeName,
    required this.distanceKm,
    required this.unitPrice,
    required this.inStock,
  });

  final String storeName;
  final double distanceKm;
  final double unitPrice;
  final bool inStock;
}

/// Price comparison summary for a single grocery item.
class ItemPriceComparison {
  const ItemPriceComparison({
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.quotes,
  });

  final String itemName;
  final int quantity;
  final String unit;
  final List<StoreQuote> quotes;

  StoreQuote get bestQuote {
    final sorted = [...quotes]..sort((a, b) => a.unitPrice.compareTo(b.unitPrice));
    return sorted.first;
  }

  double get maxSavings {
    if (quotes.length < 2) return 0.0;
    final prices = quotes.map((q) => q.unitPrice).toList()..sort();
    return (prices.last - prices.first) * quantity;
  }
}

/// Provides deterministic sample price comparisons across nearby stores.
class PriceComparisonService {
  const PriceComparisonService();

  static const List<({String name, double distance, double multiplier})> _stores = [
    (name: 'ValueGrocer', distance: 1.8, multiplier: 0.92),
    (name: 'FreshMart', distance: 0.9, multiplier: 1.00),
    (name: 'GreenBasket', distance: 1.4, multiplier: 1.04),
    (name: 'Corner Organics', distance: 0.6, multiplier: 1.12),
  ];

  List<ItemPriceComparison> compareItems(List<GroceryItem> items) {
    return items.map((item) {
      final basePrice = item.estimatedPrice > 0 ? item.estimatedPrice : 2.50;
      final hashOffset = (item.name.length % 3) * 0.03;
      final quotes = _stores.asMap().entries.map((entry) {
        final idx = entry.key;
        final store = entry.value;
        final variance = idx == 0 ? -hashOffset : (idx == 2 ? hashOffset : 0.0);
        final unitPrice = double.parse(
          (basePrice * (store.multiplier + variance)).clamp(0.25, 999.0).toStringAsFixed(2),
        );
        return StoreQuote(
          storeName: store.name,
          distanceKm: store.distance,
          unitPrice: unitPrice,
          inStock: true,
        );
      }).toList()
        ..sort((a, b) => a.unitPrice.compareTo(b.unitPrice));

      return ItemPriceComparison(
        itemName: item.name,
        quantity: item.quantity,
        unit: item.unit,
        quotes: quotes,
      );
    }).toList();
  }

  Map<String, double> compareBasketTotals(List<GroceryItem> items) {
    final comparisons = compareItems(items);
    final totals = <String, double>{};
    for (final store in _stores) {
      totals[store.name] = 0.0;
    }
    for (final comp in comparisons) {
      for (final quote in comp.quotes) {
        totals[quote.storeName] =
            (totals[quote.storeName] ?? 0.0) + (quote.unitPrice * comp.quantity);
      }
    }
    final sorted = totals.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    return Map.fromEntries(sorted);
  }
}
