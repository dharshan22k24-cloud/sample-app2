import 'package:material_ui/material_ui.dart';

import '../providers/genie_store.dart';
import '../services/price_comparison_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';

/// Compares grocery item and basket prices across nearby sample stores.
class PriceComparisonScreen extends StatelessWidget {
  const PriceComparisonScreen({super.key, required this.store});

  final GenieStore store;
  static const _service = PriceComparisonService();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Price Comparison')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final items = store.groceryItems.where((i) => !i.isChecked).toList();
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.storefront_outlined,
              title: 'No active grocery items',
              subtitle: 'Add items to your shopping list to compare store prices.',
            );
          }

          final basketTotals = _service.compareBasketTotals(items);
          final comparisons = _service.compareItems(items);
          final bestEntry = basketTotals.entries.first;
          final worstEntry = basketTotals.entries.last;
          final potentialSavings = worstEntry.value - bestEntry.value;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primaryGreen, AppTheme.deepGreen],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'BEST BASKET DEAL',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${bestEntry.key} • \$${bestEntry.value.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Save up to \$${potentialSavings.toStringAsFixed(2)} compared to ${worstEntry.key} (sample data)',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nearby Store Totals',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.deepGreen,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: basketTotals.entries.toList().asMap().entries.map((entry) {
                        final isBest = entry.key == 0;
                        final storeEntry = entry.value;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                isBest ? AppTheme.mintTint : colors.surfaceContainerHighest,
                            child: Icon(
                              Icons.storefront_outlined,
                              color: isBest ? AppTheme.primaryGreen : colors.onSurfaceVariant,
                            ),
                          ),
                          title: Text(
                            storeEntry.key,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(isBest ? 'Lowest estimated total' : 'Nearby partner store'),
                          trailing: Text(
                            '\$${storeEntry.value.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: isBest ? AppTheme.primaryGreen : null,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Item Breakdown',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.deepGreen,
                        ),
                  ),
                  const SizedBox(height: 8),
                  ...comparisons.map(
                    (comp) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${comp.itemName} (${comp.quantity} ${comp.unit})',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  'Save \$${comp.maxSavings.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: AppTheme.primaryGreen,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: comp.quotes.map((quote) {
                                final isLowest =
                                    quote.storeName == comp.bestQuote.storeName;
                                return Chip(
                                  backgroundColor:
                                      isLowest ? AppTheme.mintTint : Colors.white,
                                  label: Text(
                                    '${quote.storeName}: \$${quote.unitPrice.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isLowest
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                      color: isLowest
                                          ? AppTheme.primaryGreen
                                          : colors.onSurface,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
