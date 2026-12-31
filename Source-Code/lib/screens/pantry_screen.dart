import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/pantry_item.dart';
import '../providers/genie_store.dart';
import '../widgets/empty_state.dart';

enum _PantryFilter { all, lowStock, expiringSoon }

/// Smart pantry & fridge inventory tracker with low-stock and expiry alerts.
class PantryScreen extends StatefulWidget {
  const PantryScreen({super.key, required this.store});

  final GenieStore store;

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  _PantryFilter _filter = _PantryFilter.all;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final items = widget.store.pantryItems.where((item) {
          return switch (_filter) {
            _PantryFilter.all => true,
            _PantryFilter.lowStock => item.isLowStock,
            _PantryFilter.expiringSoon =>
              item.isExpiringSoon() || item.isExpired(),
          };
        }).toList();

        final reminders = widget.store.stockReminders;
        return Scaffold(
          appBar: AppBar(title: const Text('Smart Pantry')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAddPantrySheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Stock'),
          ),
          body: Column(
            children: [
              if (reminders.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Card(
                    color: colors.errorContainer.withValues(alpha: 0.45),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.notifications_active_outlined,
                                size: 18,
                                color: colors.error,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Stock Reminders (${reminders.length})',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: colors.onErrorContainer,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ...reminders.take(3).map(
                                (rem) => Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${rem.itemName} — ${rem.message}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          widget.store.addGroceryItem(
                                            name: rem.itemName,
                                            category: rem.category == 'Produce'
                                                ? 'Vegetables'
                                                : rem.category,
                                            quantity: 1,
                                            unit: rem.unit,
                                            estimatedPrice: 3.00,
                                          );
                                          widget.store.dismissReminder(rem.id);
                                        },
                                        child: const Text('Restock'),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                        ],
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: SegmentedButton<_PantryFilter>(
                  segments: const [
                    ButtonSegment(value: _PantryFilter.all, label: Text('All')),
                    ButtonSegment(
                      value: _PantryFilter.lowStock,
                      label: Text('Low Stock'),
                    ),
                    ButtonSegment(
                      value: _PantryFilter.expiringSoon,
                      label: Text('Expiring'),
                    ),
                  ],
                  selected: {_filter},
                  onSelectionChanged: (selection) =>
                      setState(() => _filter = selection.first),
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const EmptyState(
                        icon: Icons.kitchen_outlined,
                        title: 'No pantry items match',
                        subtitle:
                            'Add items or switch filters to see your home inventory.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return _PantryCard(
                            item: item,
                            colors: colors,
                            store: widget.store,
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showAddPantrySheet(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '2');
    final minCtrl = TextEditingController(text: '1');
    String category = AppConstants.groceryCategories.first;
    String unit = AppConstants.commonUnits.first;
    String location = AppConstants.pantryLocations.first;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add Pantry Stock',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Item name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: location,
                      decoration: const InputDecoration(
                        labelText: 'Location',
                        border: OutlineInputBorder(),
                      ),
                      items: AppConstants.pantryLocations
                          .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => location = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: AppConstants.groceryCategories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => category = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: unit,
                      decoration: const InputDecoration(
                        labelText: 'Unit',
                        border: OutlineInputBorder(),
                      ),
                      items: AppConstants.commonUnits
                          .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => unit = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: minCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Min alert',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  widget.store.addPantryItem(
                    name: nameCtrl.text,
                    category: category,
                    quantity: int.tryParse(qtyCtrl.text.trim()) ?? 1,
                    unit: unit,
                    minThreshold: int.tryParse(minCtrl.text.trim()) ?? 1,
                    location: location,
                  );
                  Navigator.pop(context);
                },
                child: const Text('Save to Pantry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PantryCard extends StatelessWidget {
  const _PantryCard({
    required this.item,
    required this.colors,
    required this.store,
  });

  final PantryItem item;
  final ColorScheme colors;
  final GenieStore store;

  @override
  Widget build(BuildContext context) {
    final alerts = <String>[
      if (item.isLowStock) 'Low stock',
      if (item.isExpired())
        'Expired'
      else if (item.isExpiringSoon())
        'Expiring soon',
    ];

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${item.location} • ${item.category}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () => store.adjustPantryQuantity(item.id, -1),
                ),
                Text(
                  '${item.quantity} ${item.unit}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => store.adjustPantryQuantity(item.id, 1),
                ),
              ],
            ),
            if (alerts.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Wrap(
                    spacing: 6,
                    children: alerts
                        .map(
                          (alert) => Chip(
                            label: Text(alert),
                            backgroundColor: colors.errorContainer,
                            labelStyle: TextStyle(color: colors.onErrorContainer),
                            visualDensity: VisualDensity.compact,
                          ),
                        )
                        .toList(),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      await store.sendPantryItemToShoppingList(item);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Added ${item.name} to shopping list'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.add_shopping_cart, size: 18),
                    label: const Text('Restock'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
