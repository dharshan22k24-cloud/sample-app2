import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../providers/genie_store.dart';
import '../theme/app_theme.dart';
import '../widgets/summary_card.dart';

/// Responsive green-and-white home dashboard for Grocery Genie (GG-001).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.store,
    required this.onNavigate,
  });

  final GenieStore store;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final lowStock = store.lowStockItems;
        final expiring = store.expiringSoonItems;
        final budget = store.monthlyBudget;
        final spent = store.estimatedBasketTotal;
        final budgetRatio = budget > 0 ? (spent / budget).clamp(0.0, 1.0) : 0.0;

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppConstants.appName,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.deepGreen,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppConstants.appTagline,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Chip(
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: AppTheme.mintBorder),
                            label: const Text(
                              AppConstants.appId,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryGreen,
                              ),
                            ),
                            avatar: const Icon(
                              Icons.auto_awesome,
                              size: 16,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.outlined(
                            key: const Key('logout_button'),
                            tooltip: 'Logout',
                            onPressed: () => store.logout(),
                            icon: const Icon(Icons.logout_rounded),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppTheme.primaryGreen, AppTheme.deepGreen],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryGreen.withValues(alpha: 0.22),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'GENIE SMART BRIEF',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.9,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${store.pendingGroceryCount} items to buy • ${lowStock.length} low in pantry',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: budgetRatio,
                            minHeight: 8,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Basket: \$${spent.toStringAsFixed(2)} / \$${budget.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            FilledButton.icon(
                              onPressed: () => onNavigate(1),
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppTheme.primaryGreen,
                              ),
                              icon: const Icon(Icons.shopping_cart_outlined),
                              label: const Text('Open List'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 680 ? 4 : 2;
                      return GridView.count(
                        crossAxisCount: columns,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: columns == 4 ? 1.05 : 1.15,
                        children: [
                          SummaryCard(
                            icon: Icons.shopping_basket_outlined,
                            label: 'To Buy',
                            value: '${store.pendingGroceryCount}',
                            subtitle: 'Tap to shop',
                            onTap: () => onNavigate(1),
                          ),
                          SummaryCard(
                            icon: Icons.kitchen_outlined,
                            label: 'Pantry Alerts',
                            value: '${lowStock.length + expiring.length}',
                            subtitle: 'Low or expiring',
                            accentColor: colors.error,
                            onTap: () => onNavigate(2),
                          ),
                          SummaryCard(
                            icon: Icons.checklist_rounded,
                            label: 'Home Tasks',
                            value: '${store.pendingTaskCount}',
                            subtitle: 'Open chores',
                            accentColor: AppTheme.deepGreen,
                            onTap: () => onNavigate(3),
                          ),
                          SummaryCard(
                            icon: Icons.savings_outlined,
                            label: 'Budget Left',
                            value:
                                '\$${(budget - spent).clamp(0, budget).toStringAsFixed(0)}',
                            subtitle: 'Edit budget',
                            onTap: () => _showBudgetDialog(context),
                          ),
                        ],
                      );
                    },
                  ),
                  if (lowStock.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(
                      'Smart Restock Suggestions',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.deepGreen,
                          ),
                    ),
                    const SizedBox(height: 10),
                    ...lowStock.map(
                      (item) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.mintTint,
                            child: const Icon(
                              Icons.inventory_2_outlined,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                          title: Text(
                            item.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${item.quantity} ${item.unit} left in ${item.location}',
                          ),
                          trailing: FilledButton.tonalIcon(
                            onPressed: () async {
                              await store.sendPantryItemToShoppingList(item);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Added ${item.name} to shopping list',
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.add_shopping_cart, size: 18),
                            label: const Text('Add'),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showBudgetDialog(BuildContext context) async {
    final controller = TextEditingController(
      text: store.monthlyBudget.toStringAsFixed(0),
    );
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Monthly Grocery Budget'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            prefixText: '\$ ',
            labelText: 'Budget amount',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final parsed = double.tryParse(controller.text.trim());
              if (parsed != null) {
                store.updateBudget(parsed);
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
