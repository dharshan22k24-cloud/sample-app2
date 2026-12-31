import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../providers/genie_store.dart';
import '../theme/app_theme.dart';
import '../widgets/summary_card.dart';
import 'expenses_screen.dart';
import 'family_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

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
        final spent = store.monthlySpent;
        final basketTotal = store.estimatedBasketTotal;
        final budgetRatio = budget > 0 ? (spent / budget).clamp(0.0, 1.0) : 0.0;
        final remaining = (budget - spent).clamp(0.0, budget);
        final activeGroceries =
            store.groceryItems.where((item) => !item.isChecked).take(4).toList();
        final recentPurchases = store.recentPurchases.take(3).toList();
        final suggestions = store.smartSuggestions;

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
                              store.currentUser != null
                                  ? 'Hi, ${store.currentUser!.name}'
                                  : AppConstants.appTagline,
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
                            tooltip: 'Family Management',
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => FamilyScreen(store: store),
                              ),
                            ),
                            icon: const Icon(Icons.group_outlined),
                          ),
                          const SizedBox(width: 8),
                          Badge(
                            isLabelVisible: store.unreadNotificationCount > 0,
                            label: Text('${store.unreadNotificationCount}'),
                            child: IconButton.outlined(
                              tooltip: 'Notifications',
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      NotificationsScreen(store: store),
                                ),
                              ),
                              icon: const Icon(Icons.notifications_outlined),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.outlined(
                            tooltip: 'Profile & Settings',
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ProfileScreen(store: store),
                              ),
                            ),
                            icon: const Icon(Icons.person_outline_rounded),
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
                              'Spent: \$${spent.toStringAsFixed(2)} / \$${budget.toStringAsFixed(0)}',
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
                            value: '\$${remaining.toStringAsFixed(0)}',
                            subtitle: 'Edit budget',
                            onTap: () => _showBudgetDialog(context),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 22),
                  _SectionHeader(
                    title: 'Monthly Budget',
                    actionLabel: 'Edit',
                    onAction: () => _showBudgetDialog(context),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '\$${spent.toStringAsFixed(2)} spent',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: AppTheme.deepGreen,
                                ),
                              ),
                              Text(
                                'Target \$${budget.toStringAsFixed(0)}',
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: budgetRatio,
                              minHeight: 10,
                              backgroundColor: AppTheme.mintTint,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppTheme.primaryGreen,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Remaining: \$${remaining.toStringAsFixed(2)} • Planned basket: \$${basketTotal.toStringAsFixed(2)}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                          if (store.isBudgetExceeded || store.isBudgetWarning) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: store.isBudgetExceeded
                                    ? colors.errorContainer
                                    : const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.warning_amber_rounded,
                                    size: 16,
                                    color: store.isBudgetExceeded
                                        ? colors.error
                                        : const Color(0xFFB45309),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    store.isBudgetExceeded
                                        ? 'Monthly budget exceeded!'
                                        : 'Approaching budget (${(store.budgetUsageRatio * 100).toStringAsFixed(0)}%)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: store.isBudgetExceeded
                                          ? colors.onErrorContainer
                                          : const Color(0xFF92400E),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  _SectionHeader(
                    title: 'Grocery Lists',
                    actionLabel: 'View all',
                    onAction: () => onNavigate(1),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: activeGroceries.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('All grocery items are checked off!'),
                          )
                        : Column(
                            children: activeGroceries
                                .map(
                                  (item) => ListTile(
                                    leading: Checkbox(
                                      value: item.isChecked,
                                      onChanged: (_) =>
                                          store.toggleGroceryItem(item.id),
                                    ),
                                    title: Text(
                                      item.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${item.quantity} ${item.unit} • ${item.category}',
                                    ),
                                    trailing: Text(
                                      '\$${item.lineTotal.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primaryGreen,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                  ),
                  const SizedBox(height: 22),
                  _SectionHeader(
                    title: 'Recent Purchases',
                    actionLabel: 'History',
                    onAction: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ExpensesScreen(store: store),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: recentPurchases.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('No recent purchases recorded yet.'),
                          )
                        : Column(
                            children: recentPurchases
                                .map(
                                  (purchase) => ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: AppTheme.mintTint,
                                      child: const Icon(
                                        Icons.receipt_long_outlined,
                                        color: AppTheme.primaryGreen,
                                        size: 20,
                                      ),
                                    ),
                                    title: Text(
                                      purchase.itemName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${purchase.quantity} ${purchase.unit} • ${_formatDate(purchase.purchasedAt)}',
                                    ),
                                    trailing: Text(
                                      '\$${purchase.totalCost.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                  ),
                  const SizedBox(height: 22),
                  _SectionHeader(
                    title: 'Suggested Items',
                    actionLabel: 'Pantry',
                    onAction: () => onNavigate(2),
                  ),
                  const SizedBox(height: 8),
                  if (suggestions.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Pantry stock looks healthy right now.'),
                      ),
                    )
                  else
                    ...suggestions.map(
                      (suggestion) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.mintTint,
                            child: const Icon(
                              Icons.auto_awesome_outlined,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                          title: Text(
                            suggestion.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${suggestion.reason} • ~\$${suggestion.estimatedPrice.toStringAsFixed(2)}/${suggestion.unit}',
                          ),
                          trailing: FilledButton.tonalIcon(
                            onPressed: () async {
                              await store.addGroceryItem(
                                name: suggestion.name,
                                category: suggestion.category,
                                quantity: suggestion.recommendedQty,
                                unit: suggestion.unit,
                                estimatedPrice: suggestion.estimatedPrice,
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Added ${suggestion.name} to shopping list',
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
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = DateTime(now.year, now.month, now.day)
        .difference(DateTime(date.year, date.month, date.day))
        .inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return '$diff days ago';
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppTheme.deepGreen,
              ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}
