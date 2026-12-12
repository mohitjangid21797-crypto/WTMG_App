import 'package:material_ui/material_ui.dart';
import '../../../core/constants/demo_constants.dart';
import '../../../core/navigation/route_names.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/task.dart';
import '../../../state/app_state.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    this.onTap,
  });

  final Task task;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final category = appState.listState.categoriesById[task.categoryId];
    final list = appState.listState.listsById[task.listId];
    final isOverdue = task.isOverdue(DemoConstants.demoReferenceToday);
    final firstAssignee = task.assigneeIds.isNotEmpty
        ? appState.userState.usersById[task.assigneeIds.first]
        : null;

    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap ??
          () => Navigator.of(context)
              .pushNamed(RouteNames.taskDetail, arguments: task.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (task.restricted) ...[
                const SizedBox(width: 8),
                Tooltip(
                  message: 'Restricted task — limited visibility',
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.lock_outline,
                      size: 14,
                      color: theme.colorScheme.onTertiaryContainer,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            [
              if (category != null) category.name,
              if (list != null) list.name,
              if (task.subtasks.isNotEmpty)
                '${task.subtasks.where((s) => s.completed).length}/${task.subtasks.length} subtasks',
            ].join(' · '),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              StatusChip.fromStatus(task.status),
              const SizedBox(width: 6),
              StatusChip.fromPriority(task.priority),
              const Spacer(),
              if (firstAssignee != null)
                CircleAvatar(
                  radius: 12,
                  backgroundColor: firstAssignee.avatarColor,
                  foregroundColor: Colors.white,
                  child: Text(
                    firstAssignee.initials,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: task.progress / 100,
              minHeight: 4,
              backgroundColor: theme.colorScheme.surfaceContainerLow,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.event_outlined,
                size: 14,
                color: isOverdue
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Due ${DemoConstants.formatDate(task.dueDate)} · ${task.dueTimeLabel}${isOverdue ? ' (Overdue)' : ''}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isOverdue
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: isOverdue ? FontWeight.w700 : FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${task.progress}%',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
