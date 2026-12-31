import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/grocery_item.dart';
import '../providers/genie_store.dart';
import '../widgets/empty_state.dart';
import 'price_comparison_screen.dart';

/// Smart grocery shopping list with category filtering, search, and pantry restock.
class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key, required this.store});

  final GenieStore store;

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

enum _GrocerySort { nameAsc, priceAsc, priceDesc, quantityDesc, categoryAsc }

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  String _selectedCategory = 'All';
  String _listScope = 'All';
  String _query = '';
  _GrocerySort _sort = _GrocerySort.nameAsc;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final items = widget.store.groceryItems.where((item) {
          final matchesScope = switch (_listScope) {
            'Shared' => item.isShared,
            'Personal' => !item.isShared,
            _ => true,
          };
          final matchesCategory =
              _selectedCategory == 'All' || item.category == _selectedCategory;
          final matchesQuery = _query.isEmpty ||
              item.name.toLowerCase().contains(_query.toLowerCase()) ||
              item.category.toLowerCase().contains(_query.toLowerCase());
          return matchesScope && matchesCategory && matchesQuery;
        }).toList();

        items.sort((a, b) => switch (_sort) {
              _GrocerySort.nameAsc => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
              _GrocerySort.priceAsc => a.lineTotal.compareTo(b.lineTotal),
              _GrocerySort.priceDesc => b.lineTotal.compareTo(a.lineTotal),
              _GrocerySort.quantityDesc => b.quantity.compareTo(a.quantity),
              _GrocerySort.categoryAsc => a.category.compareTo(b.category),
            });

        return Scaffold(
          appBar: AppBar(
            title: const Text('Shopping List'),
            actions: [
              IconButton(
                tooltip: 'Compare Store Prices',
                icon: const Icon(Icons.compare_arrows_rounded),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PriceComparisonScreen(store: widget.store),
                  ),
                ),
              ),
              PopupMenuButton<_GrocerySort>(
                tooltip: 'Sort items',
                icon: const Icon(Icons.sort_rounded),
                initialValue: _sort,
                onSelected: (value) => setState(() => _sort = value),
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: _GrocerySort.nameAsc,
                    child: Text('Name (A–Z)'),
                  ),
                  PopupMenuItem(
                    value: _GrocerySort.priceAsc,
                    child: Text('Price (Low to High)'),
                  ),
                  PopupMenuItem(
                    value: _GrocerySort.priceDesc,
                    child: Text('Price (High to Low)'),
                  ),
                  PopupMenuItem(
                    value: _GrocerySort.quantityDesc,
                    child: Text('Quantity (High to Low)'),
                  ),
                  PopupMenuItem(
                    value: _GrocerySort.categoryAsc,
                    child: Text('Category (A–Z)'),
                  ),
                ],
              ),
              if (widget.store.checkedGroceryCount > 0)
                TextButton.icon(
                  onPressed: () async {
                    final moved = await widget.store.restockCheckedToPantry();
                    if (context.mounted && moved > 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Moved $moved item(s) to Pantry'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.move_to_inbox),
                  label: const Text('Restock'),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showItemSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Item'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search groceries...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                child: SegmentedButton<String>(
                  segments: [
                    const ButtonSegment(value: 'All', label: Text('All')),
                    ButtonSegment(
                      value: 'Shared',
                      icon: const Icon(Icons.group_outlined, size: 18),
                      label: Text(
                        'Shared (${widget.store.sharedGroceryItems.length})',
                      ),
                    ),
                    const ButtonSegment(
                      value: 'Personal',
                      icon: Icon(Icons.person_outline, size: 18),
                      label: Text('Personal'),
                    ),
                  ],
                  selected: {_listScope},
                  onSelectionChanged: (sel) =>
                      setState(() => _listScope = sel.first),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: ['All', ...AppConstants.groceryCategories]
                      .map(
                        (category) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: _selectedCategory == category,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = category),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${items.length} items shown',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                    Text(
                      'Est. \$${widget.store.estimatedBasketTotal.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.primary,
                          ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const EmptyState(
                        icon: Icons.shopping_cart_outlined,
                        title: 'Your shopping list is clear',
                        subtitle: 'Tap Add Item to plan your next grocery run.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Checkbox(
                                value: item.isChecked,
                                onChanged: (_) =>
                                    widget.store.toggleGroceryItem(item.id),
                              ),
                              title: Text(
                                item.name,
                                style: TextStyle(
                                  decoration: item.isChecked
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: Text(
                                '${item.quantity} ${item.unit} • ${item.category} • ${item.isShared ? 'Shared by ${item.addedBy}' : 'Personal'}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '\$${item.lineTotal.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Edit item',
                                    icon: const Icon(Icons.edit_outlined),
                                    onPressed: () =>
                                        _showItemSheet(context, existing: item),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete item',
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () =>
                                        widget.store.removeGroceryItem(item.id),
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
        );
      },
    );
  }

  Future<void> _showItemSheet(
    BuildContext context, {
    GroceryItem? existing,
  }) async {
    final isEdit = existing != null;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final qtyCtrl = TextEditingController(
      text: '${existing?.quantity ?? 1}',
    );
    final priceCtrl = TextEditingController(
      text: (existing?.estimatedPrice ?? 2.50).toStringAsFixed(2),
    );
    String category = existing != null &&
            AppConstants.groceryCategories.contains(existing.category)
        ? existing.category
        : AppConstants.groceryCategories.first;
    String unit = existing != null &&
            AppConstants.commonUnits.contains(existing.unit)
        ? existing.unit
        : AppConstants.commonUnits.first;
    bool isShared = existing?.isShared ?? true;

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
                isEdit ? 'Edit Grocery Item' : 'Add Grocery Item',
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
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Est. price (\$)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Share with family'),
                subtitle: const Text(
                  'Visible on the common household shopping list',
                ),
                value: isShared,
                onChanged: (value) => setModalState(() => isShared = value),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () {
                  if (isEdit) {
                    widget.store.updateGroceryItem(
                      id: existing.id,
                      name: nameCtrl.text,
                      category: category,
                      quantity: int.tryParse(qtyCtrl.text.trim()) ?? 1,
                      unit: unit,
                      estimatedPrice:
                          double.tryParse(priceCtrl.text.trim()) ?? 0.0,
                      isShared: isShared,
                    );
                  } else {
                    widget.store.addGroceryItem(
                      name: nameCtrl.text,
                      category: category,
                      quantity: int.tryParse(qtyCtrl.text.trim()) ?? 1,
                      unit: unit,
                      estimatedPrice:
                          double.tryParse(priceCtrl.text.trim()) ?? 0.0,
                      isShared: isShared,
                    );
                  }
                  Navigator.pop(context);
                },
                child: Text(isEdit ? 'Save Changes' : 'Add to Shopping List'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
