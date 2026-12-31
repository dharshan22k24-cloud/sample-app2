import 'package:flutter_test/flutter_test.dart';

import 'package:grocery_genie/models/grocery_item.dart';
import 'package:grocery_genie/services/price_comparison_service.dart';

void main() {
  test('PriceComparisonService compares items and sorts basket totals', () {
    const service = PriceComparisonService();
    const items = [
      GroceryItem(
        id: '1',
        name: 'Almond Milk',
        category: 'Dairy',
        quantity: 2,
        unit: 'bottle',
        estimatedPrice: 4.0,
      ),
      GroceryItem(
        id: '2',
        name: 'Tomatoes',
        category: 'Vegetables',
        quantity: 3,
        unit: 'kg',
        estimatedPrice: 2.0,
      ),
    ];

    final comparisons = service.compareItems(items);
    expect(comparisons, hasLength(2));
    expect(comparisons.first.quotes, hasLength(4));
    expect(comparisons.first.maxSavings, greaterThan(0));

    final totals = service.compareBasketTotals(items);
    final values = totals.values.toList();
    expect(values.first, lessThanOrEqualTo(values.last));
  });
}
