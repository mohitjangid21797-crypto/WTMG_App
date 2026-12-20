import 'package:material_ui/material_ui.dart';
import '../../../app/app_theme.dart';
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
    final cue = TaskStateCue.fromTask(task, today, isDark: isDark);
    final accent = AppColors.accent(isDark);
    final danger = AppColors.danger(isDark);
    final success = AppColors.success(isDark);

    final assignees = task.assigneeIds
        .map((id) => appState.userState.usersById[id])
        .whereType<AppUser>()
        .toList();

    final contextSubtitle = [
      ?list?.name,
      ?category?.name,
    ].join(' · ');

    final cardBg = usePeachTone && isDark
        ? AppColors.darkSurfaceSubtle
        : AppColors.surface(isDark);
    final accentBarColor = cue.isUrgent
        ? cue.color
        : (isDone ? success : (usePeachTone ? AppColors.violet(isDark) : accent));
    final timeColor = isOverdue ? danger : AppColors.mutedText(isDark);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: cue.isUrgent
              ? cue.color.withAlpha(115)
              : (isDark
                  ? AppColors.border(isDark)
                  : AppColors.lightBorder.withAlpha(220)),
          width: 1,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(70),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : [
                BoxShadow(
                  color: const Color(0xFF14294A).withAlpha(10),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: const Color(0xFF141922).withAlpha(4),
                  blurRadius: 3,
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
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 4.5, color: accentBarColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          task.title,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                            height: 1.26,
                                            decoration: isDone
                                                ? TextDecoration.lineThrough
                                                : null,
                                            color: isDone
                                                ? AppColors.mutedText(isDark)
                                                : AppColors.primaryText(isDark),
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
                                            size: 16,
                                            color: AppColors.warning(isDark),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  if (contextSubtitle.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      contextSubtitle,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: AppColors.mutedText(isDark),
                                        fontSize: 12.5,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            TaskStatusToggle(
                              isDone: isDone,
                              cue: cue,
                              onTap: () {
                                final nextStatus = isDone
                                    ? TaskStatus.todo
                                    : TaskStatus.done;
                                appState.taskState.updateTaskStatus(
                                  task.id,
                                  nextStatus,
                                  actorId: appState.userState.currentUser.id,
                                );
                              },
                            ),
                          ],
                        ),
                        if (task.progress > 0 && task.progress < 100) ...[
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Progress',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.mutedText(isDark),
                                  fontSize: 11,
                                ),
                              ),
                              Text(
                                '${task.progress}%',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: accentBarColor,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: AppTheme.tabularFeatures,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          SegmentedProgressBar(
                            progress: task.progress,
                            segmentCount: 14,
                            height: 5.5,
                            activeColor: accentBarColor,
                          ),
                        ],
                        const SizedBox(height: 10),
                        Divider(
                          height: 1,
                          color: AppColors.border(isDark),
                        ),
                        const SizedBox(height: 9),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.schedule_rounded,
                                        size: 13.5,
                                        color: timeColor,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${DemoConstants.formatDate(task.dueDate)} · ${task.dueTimeLabel}',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: timeColor,
                                          fontWeight: FontWeight.w600,
                                          fontFeatures:
                                              AppTheme.tabularFeatures,
                                        ),
                                      ),
                                    ],
                                  ),
                                  StatusChip(
                                    label: cue.label,
                                    color: cue.color,
                                    icon: cue.icon,
                                  ),
                                  StatusChip.fromPriority(task.priority),
                                  if (task.subtasks.isNotEmpty)
                                    StatusChip(
                                      label:
                                          '${task.subtasks.where((s) => s.completed).length}/${task.subtasks.length}',
                                      color: AppColors.mutedText(isDark),
                                      icon: Icons.checklist_rounded,
                                    ),
                                ],
                              ),
                            ),
                            if (assignees.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              UserAvatarStack(
                                users: assignees,
                                maxVisible: 2,
                                radius: 11,
                                backgroundColor: cardBg,
                              ),
                            ],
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
