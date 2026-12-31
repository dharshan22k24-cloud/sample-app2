import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../providers/genie_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import 'reports_screen.dart';

/// Displays grocery purchase history and allows recording manual expenses.
class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key, required this.store});

  final GenieStore store;

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final records = widget.store.recentPurchases.where((p) {
          return _selectedCategory == 'All' || p.category == _selectedCategory;
        }).toList();

        final filteredTotal =
            records.fold<double>(0.0, (sum, r) => sum + r.totalCost);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Expenses & History'),
            actions: [
              IconButton(
                tooltip: 'Spending Reports',
                icon: const Icon(Icons.bar_chart_rounded),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ReportsScreen(store: widget.store),
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showRecordExpenseSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Record Expense'),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Recorded',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(color: colors.onSurfaceVariant),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '\$${filteredTotal.toStringAsFixed(2)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.deepGreen,
                                      ),
                                ),
                              ],
                            ),
                            Chip(
                              backgroundColor: AppTheme.mintTint,
                              label: Text(
                                '${records.length} purchases',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: ['All', ...AppConstants.groceryCategories]
                          .map(
                            (c) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(c),
                                selected: _selectedCategory == c,
                                onSelected: (_) =>
                                    setState(() => _selectedCategory = c),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: records.isEmpty
                        ? const EmptyState(
                            icon: Icons.receipt_long_outlined,
                            title: 'No expenses recorded',
                            subtitle:
                                'Tap Record Expense or restock checked groceries.',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                            itemCount: records.length,
                            itemBuilder: (context, index) {
                              final rec = records[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: AppTheme.mintTint,
                                    child: const Icon(
                                      Icons.receipt_outlined,
                                      color: AppTheme.primaryGreen,
                                    ),
                                  ),
                                  title: Text(
                                    rec.itemName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${rec.quantity} ${rec.unit} • ${rec.category} • ${rec.purchasedAt.year}-${rec.purchasedAt.month.toString().padLeft(2, '0')}-${rec.purchasedAt.day.toString().padLeft(2, '0')}',
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '\$${rec.totalCost.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.primaryGreen,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete expense',
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () => widget.store
                                            .removePurchaseRecord(rec.id),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showRecordExpenseSheet(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final costCtrl = TextEditingController();
    String category = AppConstants.groceryCategories.first;
    String unit = AppConstants.commonUnits.first;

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
                'Record Grocery Expense',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Item or store description',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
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
                  const SizedBox(width: 12),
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: costCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Total cost (\$)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  final cost = double.tryParse(costCtrl.text.trim()) ?? -1;
                  if (nameCtrl.text.trim().isEmpty || cost < 0) return;
                  widget.store.recordExpense(
                    itemName: nameCtrl.text,
                    category: category,
                    quantity: int.tryParse(qtyCtrl.text.trim()) ?? 1,
                    unit: unit,
                    totalCost: cost,
                  );
                  Navigator.pop(context);
                },
                child: const Text('Save Expense'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
