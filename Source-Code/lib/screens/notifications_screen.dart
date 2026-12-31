import 'package:material_ui/material_ui.dart';

import '../models/app_notification.dart';
import '../providers/genie_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';

/// Displays low-stock reminders, budget alerts, and shopping-list updates.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, required this.store});

  final GenieStore store;

  IconData _iconFor(NotificationType type) => switch (type) {
        NotificationType.lowStock => Icons.inventory_2_outlined,
        NotificationType.budget => Icons.savings_outlined,
        NotificationType.shoppingList => Icons.shopping_cart_outlined,
        NotificationType.family => Icons.group_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final items = store.notifications;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            actions: [
              if (store.unreadNotificationCount > 0)
                TextButton(
                  onPressed: store.markAllNotificationsRead,
                  child: const Text('Mark all read'),
                ),
              if (items.isNotEmpty)
                IconButton(
                  tooltip: 'Clear all',
                  icon: const Icon(Icons.clear_all_rounded),
                  onPressed: store.clearNotifications,
                ),
            ],
          ),
          body: items.isEmpty
              ? const EmptyState(
                  icon: Icons.notifications_none_rounded,
                  title: 'You are all caught up',
                  subtitle:
                      'Low-stock reminders, budget alerts, and list updates appear here.',
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final n = items[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          color: n.isRead ? Colors.white : AppTheme.mintTint,
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.white,
                              child: Icon(
                                _iconFor(n.type),
                                color: n.type == NotificationType.budget
                                    ? colors.error
                                    : AppTheme.primaryGreen,
                              ),
                            ),
                            title: Text(
                              n.title,
                              style: TextStyle(
                                fontWeight:
                                    n.isRead ? FontWeight.w500 : FontWeight.w800,
                              ),
                            ),
                            subtitle: Text(n.body),
                            trailing: n.isRead
                                ? null
                                : const Icon(
                                    Icons.circle,
                                    size: 10,
                                    color: AppTheme.primaryGreen,
                                  ),
                            onTap: () => store.markNotificationRead(n.id),
                          ),
                        );
                      },
                    ),
                  ),
                ),
        );
      },
    );
  }
}
