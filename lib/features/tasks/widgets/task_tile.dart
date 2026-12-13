import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/demo_constants.dart';
import '../../../core/navigation/route_names.dart';
import '../../../core/widgets/editorial_hero_widgets.dart';
import '../../../core/widgets/research_flow_widgets.dart';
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
    this.usePeachTone = false,
  });

  final Task task;
  final VoidCallback? onTap;
  final bool usePeachTone;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final category = appState.listState.categoriesById[task.categoryId];
    final list = appState.listState.listsById[task.listId];
    final today = DemoConstants.demoReferenceToday;
    final isOverdue = task.isOverdue(today);
    final isDone = task.status == TaskStatus.done;
    final cue = TaskStateCue.fromTask(task, today);

    final assignees = task.assigneeIds
        .map((id) => appState.userState.usersById[id])
        .whereType<AppUser>()
        .toList();

    final subtitleLine = task.description.trim().isNotEmpty
        ? task.description.trim()
        : [
            ?category?.name,
            ?list?.name,
          ].join(' · ');

    final cardBg = usePeachTone
        ? (isDark ? AppColors.darkSurfaceSubtle : AppColors.peachCard)
        : theme.colorScheme.surface;

    final timeColor = isOverdue
        ? AppColors.dangerRed
        : theme.colorScheme.onSurfaceVariant;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isOverdue
              ? AppColors.dangerRed.withAlpha(115)
              : theme.colorScheme.outlineVariant.withAlpha(isDark ? 200 : 145),
          width: 1,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(60),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ]
            : [
                BoxShadow(
                  color: AppColors.charcoalInk.withAlpha(8),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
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
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 4, color: cue.color),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: isOverdue
                                    ? AppColors.dangerRed.withAlpha(28)
                                    : (isDark
                                        ? AppColors.cyanSoft
                                        : AppColors.peachCard),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                category?.iconData ?? Icons.assignment_outlined,
                                size: 19,
                                color: isOverdue
                                    ? AppColors.dangerRed
                                    : (isDark
                                        ? AppColors.cyanPrimary
                                        : AppColors.cyanDeep),
                              ),
                            ),
                            const SizedBox(width: 12),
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
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                            height: 1.28,
                                            decoration: isDone
                                                ? TextDecoration.lineThrough
                                                : null,
                                            color: isDone
                                                ? theme.colorScheme
                                                    .onSurfaceVariant
                                                : (isDark
                                                    ? Colors.white
                                                    : AppColors.charcoalInk),
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (task.restricted) ...[
                                        const SizedBox(width: 6),
                                        const Tooltip(
                                          message: 'Restricted task',
                                          child: Icon(
                                            Icons.lock_outline_rounded,
                                            size: 16,
                                            color: AppColors.warningAmber,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${DemoConstants.formatDate(task.dueDate)} · ${task.dueTimeLabel}'
                                    '${list != null ? ' · ${list.name}' : ''}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: timeColor,
                                      fontWeight: isOverdue
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (subtitleLine.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            subtitleLine,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        if (task.progress > 0 && task.progress < 100) ...[
                          const SizedBox(height: 10),
                          SegmentedProgressBar(
                            progress: task.progress,
                            segmentCount: 14,
                            height: 6,
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (assignees.isNotEmpty) ...[
                              UserAvatarStack(
                                users: assignees,
                                maxVisible: 3,
                                radius: 11,
                                backgroundColor: cardBg,
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  StatusChip(
                                    label: cue.label,
                                    color: cue.color,
                                    icon: cue.icon,
                                  ),
                                  StatusChip.fromPriority(task.priority),
                                  if (task.dependencyIds.isNotEmpty)
                                    StatusChip(
                                      label: '${task.dependencyIds.length} dep',
                                      color: AppColors.violetAccent,
                                      icon: Icons.account_tree_outlined,
                                    ),
                                  if (task.subtasks.isNotEmpty)
                                    StatusChip(
                                      label:
                                          '${task.subtasks.where((s) => s.completed).length}/${task.subtasks.length}',
                                      color: AppColors.darkMutedText,
                                      icon: Icons.checklist_rounded,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
