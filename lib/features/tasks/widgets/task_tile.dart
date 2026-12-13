import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/demo_constants.dart';
import '../../../core/navigation/route_names.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/app_user.dart';
import '../../../data/models/task.dart';
import '../../../data/models/task_status.dart';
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
    final isDark = theme.brightness == Brightness.dark;
    final category = appState.listState.categoriesById[task.categoryId];
    final list = appState.listState.listsById[task.listId];
    final isOverdue = task.isOverdue(DemoConstants.demoReferenceToday);
    final isDone = task.status == TaskStatus.done;

    final assignees = task.assigneeIds
        .map((id) => appState.userState.usersById[id])
        .whereType<AppUser>()
        .toList();

    final subtitleLine = task.description.trim().isNotEmpty
        ? task.description.trim()
        : [
            if (category != null) category.name,
            if (list != null) list.name,
          ].join(' · ');

    final metaParts = <String>[
      if (category != null) category.name,
      if (list != null) list.name,
      if (task.subtasks.isNotEmpty)
        '${task.subtasks.where((s) => s.completed).length}/${task.subtasks.length} subtasks',
      '${task.progress}%',
    ];

    Widget buildLeftVisual() {
      if (assignees.length > 1) {
        final shown = assignees.take(3).toList();
        return SizedBox(
          width: 54,
          height: 54,
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final u in shown)
                Container(
                  padding: const EdgeInsets.all(1),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : Colors.white,
                      width: 1,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 11,
                    backgroundColor: u.avatarColor,
                    foregroundColor: Colors.white,
                    child: Text(
                      u.initials,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceSubtle
                      : AppColors.azureSoftFill,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  assignees.length > 3 ? Icons.group_outlined : Icons.add,
                  size: 13,
                  color: AppColors.azurePrimary,
                ),
              ),
            ],
          ),
        );
      }

      final iconData = category?.iconData ?? Icons.assignment_outlined;
      return Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          gradient: isDark ? null : AppColors.iconCircleGradient,
          color: isDark ? AppColors.darkSurfaceSubtle : null,
          shape: BoxShape.circle,
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: AppColors.azurePrimary.withAlpha(42),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Icon(
          iconData,
          size: 23,
          color: isDark ? AppColors.azurePrimary : Colors.white,
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isOverdue
              ? AppColors.dangerRed.withAlpha(90)
              : theme.colorScheme.outlineVariant.withAlpha(isDark ? 210 : 155),
          width: 1,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.charcoalInk.withAlpha(13),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: AppColors.charcoalInk.withAlpha(5),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap ??
              () => Navigator.of(context)
                  .pushNamed(RouteNames.taskDetail, arguments: task.id),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildLeftVisual(),
                    const SizedBox(width: 14),
                    Expanded(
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
                                    fontSize: 15,
                                    height: 1.3,
                                    decoration: isDone
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: isDone
                                        ? theme.colorScheme.onSurfaceVariant
                                        : theme.colorScheme.onSurface,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (task.restricted) ...[
                                const SizedBox(width: 6),
                                Tooltip(
                                  message: 'Restricted task',
                                  child: Icon(
                                    Icons.lock_outline_rounded,
                                    size: 15,
                                    color: theme.colorScheme.tertiary,
                                  ),
                                ),
                              ],
                              if (assignees.length == 1) ...[
                                const SizedBox(width: 6),
                                CircleAvatar(
                                  radius: 11,
                                  backgroundColor: assignees.first.avatarColor,
                                  foregroundColor: Colors.white,
                                  child: Text(
                                    assignees.first.initials,
                                    style: const TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (subtitleLine.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              subtitleLine,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              StatusChip.fromStatus(task.status),
                              StatusChip.fromPriority(task.priority),
                            ],
                          ),
                          if (task.progress > 0 && task.progress < 100) ...[
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: task.progress / 100,
                                minHeight: 4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 10, 10),
                      child: Text(
                        metaParts.join(' · '),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isOverdue
                          ? AppColors.dangerRed
                          : AppColors.charcoalInk,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        bottomRight: Radius.circular(18),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 11,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${DemoConstants.formatDate(task.dueDate)} · ${task.dueTimeLabel}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
