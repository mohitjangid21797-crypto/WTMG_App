import 'package:material_ui/material_ui.dart';
import '../../../app/app_theme.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/demo_constants.dart';
import '../../../core/constants/member_colors.dart';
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
    final personColor = MemberColors.colorForTask(task, isDark: isDark);
    final accentBarColor = cue.isUrgent
        ? cue.color
        : (isDone ? success : (task.assigneeIds.isNotEmpty ? personColor : accent));
    final timeColor = isOverdue ? danger : AppColors.mutedText(isDark);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: cue.isUrgent
              ? cue.color.withAlpha(isDark ? 120 : 95)
              : AppColors.border(isDark),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap ??
              () => Navigator.of(context)
                  .pushNamed(RouteNames.taskDetail, arguments: task.id),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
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
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  color: accentBarColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  task.title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.5,
                                    height: 1.25,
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
                                    size: 15,
                                    color: AppColors.warning(isDark),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (contextSubtitle.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: Text(
                                contextSubtitle,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.mutedText(isDark),
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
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
                        final nextStatus =
                            isDone ? TaskStatus.todo : TaskStatus.done;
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
                          fontWeight: FontWeight.w700,
                          fontFeatures: AppTheme.tabularFeatures,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  SegmentedProgressBar(
                    progress: task.progress,
                    segmentCount: 14,
                    height: 5,
                    activeColor: accentBarColor,
                  ),
                ],
                const SizedBox(height: 10),
                Divider(
                  height: 1,
                  color: AppColors.border(isDark).withAlpha(180),
                ),
                const SizedBox(height: 9),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 13,
                                color: timeColor,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '${DemoConstants.formatDate(task.dueDate)} · ${task.dueTimeLabel}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: timeColor,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: AppTheme.tabularFeatures,
                                  ),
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
                        users: assignees
                            .map(
                              (u) => u.copyWith(
                                avatarColor: MemberColors.colorForUserId(
                                  u.id,
                                  isDark: isDark,
                                ),
                              ),
                            )
                            .toList(),
                        maxVisible: 2,
                        radius: 10.5,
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
