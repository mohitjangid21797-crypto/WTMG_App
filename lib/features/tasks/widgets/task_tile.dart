import 'package:material_ui/material_ui.dart';
import '../../../app/app_theme.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/demo_constants.dart';
import '../../../core/navigation/route_names.dart';
import '../../../core/widgets/editorial_hero_widgets.dart';
import '../../../core/widgets/reference_cards.dart';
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
    final danger = AppColors.danger(isDark);
    final progressColor = AppColors.progress(isDark);

    final assignees = task.assigneeIds
        .map((id) => appState.userState.usersById[id])
        .whereType<AppUser>()
        .toList();

    final contextSubtitle = [
      ?list?.name,
      ?category?.name,
    ].join(' · ');

    final cardBg = AppColors.surface(isDark);
    final timeColor = isOverdue ? danger : AppColors.mutedText(isDark);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isOverdue
              ? danger.withAlpha(110)
              : AppColors.border(isDark),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : AppColors.navyPrimary)
                .withAlpha(isDark ? 65 : 10),
            blurRadius: 16,
            offset: const Offset(0, 5),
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
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () {
                        final nextStatus =
                            isDone ? TaskStatus.todo : TaskStatus.done;
                        appState.taskState.updateTaskStatus(
                          task.id,
                          nextStatus,
                          actorId: appState.userState.currentUser.id,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(right: 11),
                        child: Icon(
                          isDone
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 24,
                          color: isDone
                              ? progressColor
                              : AppColors.mutedText(isDark),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  task.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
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
                            const SizedBox(height: 2),
                            Text(
                              contextSubtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.mutedText(isDark),
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.more_vert_rounded,
                      size: 18,
                      color: AppColors.mutedText(isDark),
                    ),
                  ],
                ),
                if (task.progress > 0 && task.progress < 100) ...[
                  const SizedBox(height: 11),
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
                          color: AppColors.primaryText(isDark),
                          fontWeight: FontWeight.w800,
                          fontFeatures: AppTheme.tabularFeatures,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  SegmentedProgressBar(
                    progress: task.progress,
                    height: 6,
                  ),
                ],
                const SizedBox(height: 11),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          PriorityDotBadge(priority: task.priority),
                          StatusChip(
                            label: cue.label,
                            color: cue.color,
                            useDot: true,
                          ),
                          Text(
                            '${DemoConstants.formatDate(task.dueDate)} · ${task.dueTimeLabel}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: timeColor,
                              fontWeight: FontWeight.w600,
                              fontFeatures: AppTheme.tabularFeatures,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (assignees.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      UserAvatarStack(
                        users: assignees,
                        maxVisible: 3,
                        radius: 11.5,
                        backgroundColor: cardBg,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
