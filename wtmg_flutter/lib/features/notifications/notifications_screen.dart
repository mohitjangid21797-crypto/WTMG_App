import 'package:flutter/material.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../state/app_state.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final notifications = appState.notificationState.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: DemoDataBadge(compact: true),
          ),
          IconButton(
            tooltip: 'Mark all read',
            icon: const Icon(Icons.done_all),
            onPressed: appState.notificationState.markAllRead,
          ),
          IconButton(
            tooltip: 'Notification preferences',
            icon: const Icon(Icons.tune),
            onPressed: () => Navigator.of(context)
                .pushNamed(RouteNames.notificationSettings),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Local demo notification inbox only. Real Android push permissions and Firebase notifications are not enabled in this frontend phase.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (notifications.isEmpty)
                const AppEmptyState(
                  title: 'No demo notifications',
                  message: 'Your local inbox is empty.',
                )
              else
                ...notifications.map(
                  (n) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      onTap: () {
                        appState.notificationState.markRead(n.id);
                        if (n.targetTaskId != null) {
                          Navigator.of(context).pushNamed(
                            RouteNames.taskDetail,
                            arguments: n.targetTaskId,
                          );
                        }
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            n.read
                                ? Icons.notifications_none
                                : Icons.notifications_active,
                            color: n.read
                                ? theme.colorScheme.onSurfaceVariant
                                : theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  n.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: n.read
                                        ? FontWeight.w500
                                        : FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  n.message,
                                  style: theme.textTheme.bodySmall,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${n.type.label} · ${DemoConstants.formatDateTime(n.timestamp)} · ${n.read ? 'Read' : 'Unread'}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
