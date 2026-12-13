import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/app_notification.dart';
import '../../state/app_state.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  IconData _iconForType(DemoNotificationType type) {
    switch (type) {
      case DemoNotificationType.assignment:
        return Icons.assignment_ind_outlined;
      case DemoNotificationType.review:
        return Icons.rate_review_outlined;
      case DemoNotificationType.deadline:
        return Icons.event_outlined;
      case DemoNotificationType.comment:
        return Icons.comment_outlined;
      case DemoNotificationType.demoNotice:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final items = appState.notificationState.notifications;
    final unread = appState.notificationState.unreadCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: appState.notificationState.markAllRead,
              child: const Text('Mark all read'),
            ),
          IconButton(
            tooltip: 'Notification settings',
            icon: const Icon(Icons.tune_rounded),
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
                backgroundColor:
                    isDark ? AppColors.darkPeachCard : AppColors.peachCard,
                borderColor: isDark
                    ? AppColors.darkBorder
                    : AppColors.peachRingTint,
                showShadow: false,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.notifications_none_rounded,
                      size: 18,
                      color: AppColors.amberDeep,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Workspace inbox for task assignments, review decisions, and activity updates.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (items.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    icon: Icons.notifications_off_outlined,
                    title: 'No notifications yet',
                    message:
                        'Task updates, assignments, and review alerts will appear here.',
                  ),
                )
              else
                ...items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      backgroundColor: item.read
                          ? null
                          : (isDark
                              ? AppColors.darkPeachCard
                              : AppColors.peachCard),
                      borderColor: item.read
                          ? null
                          : (isDark
                              ? AppColors.amberAccent.withAlpha(90)
                              : AppColors.peachRingTint),
                      onTap: () {
                        appState.notificationState.markRead(item.id);
                        if (item.targetTaskId != null) {
                          Navigator.of(context).pushNamed(
                            RouteNames.taskDetail,
                            arguments: item.targetTaskId,
                          );
                        }
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: item.read
                                  ? (isDark
                                      ? AppColors.darkSurfaceSubtle
                                      : AppColors.peachCard)
                                  : (isDark
                                      ? AppColors.darkSurface
                                      : Colors.white),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _iconForType(item.type),
                              size: 20,
                              color: item.read
                                  ? (isDark
                                      ? AppColors.amberAccent
                                      : AppColors.tealDeep)
                                  : AppColors.amberDeep,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: item.read
                                              ? FontWeight.w600
                                              : FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    if (!item.read)
                                      Container(
                                        width: 9,
                                        height: 9,
                                        decoration: const BoxDecoration(
                                          color: AppColors.amberAccent,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.message,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    StatusChip(
                                      label: item.type.label,
                                      color: isDark
                                          ? AppColors.amberAccent
                                          : AppColors.tealDeep,
                                    ),
                                    Text(
                                      DemoConstants.formatDateTime(
                                        item.timestamp,
                                      ),
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
