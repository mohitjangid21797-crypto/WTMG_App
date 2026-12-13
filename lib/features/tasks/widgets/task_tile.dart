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

    final contextSubtitle = [
      ?list?.name,
      ?category?.name,
    ].join(' · ');

    final cardBg = usePeachTone
        ? (isDark ? AppColors.darkPeachCard : AppColors.iceBlueSoft)
        : (isDark ? AppColors.darkSurface : Colors.white);

    final accentBarColor = cue.isUrgent
        ? cue.color
        : (isDone ? AppColors.successGreen : AppColors.royalBlue);

    final timeColor = isOverdue
        ? AppColors.dangerRed
        : theme.colorScheme.onSurfaceVariant;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isOverdue
              ? AppColors.dangerRed.withAlpha(115)
              : (usePeachTone
                  ? AppColors.royalBlue.withAlpha(110)
                  : theme.colorScheme.outlineVariant),
          width: 1,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(55),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: AppColors.charcoalInk.withAlpha(8),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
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
                          crossAxisAlignment: CrossAxisAlignment.center,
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
                                  if (contextSubtitle.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      contextSubtitle,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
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
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: isDone
                                    ? AppColors.successGreen
                                    : accentBarColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isDone ? Icons.check_rounded : cue.icon,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        if (task.progress > 0 && task.progress < 100) ...[
                          const SizedBox(height: 10),
                          SegmentedProgressBar(
                            progress: task.progress,
                            height: 6,
                          ),
                        ],
                        const SizedBox(height: 12),
                        Divider(
                          height: 1,
                          color: theme.colorScheme.outlineVariant,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${DemoConstants.formatDate(task.dueDate)} · ${task.dueTimeLabel}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: timeColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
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
                                          color: AppColors.slateLabel,
                                          icon: Icons.checklist_rounded,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (assignees.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              UserAvatarStack(
                                users: assignees,
                                maxVisible: 3,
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
