import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/demo_constants.dart';
import '../../../core/navigation/route_names.dart';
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
        ? (isDark ? AppColors.darkPeachCard : AppColors.peachCard)
        : theme.colorScheme.surface;

    Widget buildAvatarStack() {
      if (assignees.isEmpty) return const SizedBox.shrink();
      final shown = assignees.take(3).toList();
      final width = 28.0 + (shown.length - 1) * 18.0;
      return SizedBox(
        width: width,
        height: 28,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (var i = 0; i < shown.length; i++)
              Positioned(
                left: i * 18.0,
                child: Container(
                  padding: const EdgeInsets.all(1.6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: cardBg,
                  ),
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: shown[i].avatarColor,
                    foregroundColor: Colors.white,
                    child: Text(
                      shown[i].initials,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    final timeColor = isOverdue
        ? AppColors.dangerRed
        : theme.colorScheme.onSurfaceVariant;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isOverdue
              ? AppColors.dangerRed.withAlpha(95)
              : (usePeachTone && !isDark
                  ? AppColors.peachRingTint
                  : theme.colorScheme.outlineVariant
                      .withAlpha(isDark ? 190 : 140)),
          width: 1,
        ),
        boxShadow: isDark
            ? null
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
          child: Stack(
            children: [
              if (usePeachTone && !isDark)
                Positioned(
                  right: -18,
                  bottom: -22,
                  child: Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.peachRingTint.withAlpha(170),
                        width: 10,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: usePeachTone
                                ? (isDark
                                    ? AppColors.amberAccent.withAlpha(32)
                                    : Colors.white.withAlpha(200))
                                : (isDark
                                    ? AppColors.darkSurfaceSubtle
                                    : AppColors.peachCard),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            category?.iconData ?? Icons.assignment_outlined,
                            size: 20,
                            color: isOverdue
                                ? AppColors.dangerRed
                                : (isDark
                                    ? AppColors.amberAccent
                                    : AppColors.tealDeep),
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
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                        height: 1.28,
                                        decoration: isDone
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color: isDone
                                            ? theme
                                                .colorScheme.onSurfaceVariant
                                            : (isDark
                                                ? Colors.white
                                                : AppColors.tealDeep),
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
                                        color: AppColors.amberDeep,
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
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: task.progress / 100,
                          minHeight: 4.5,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (assignees.isNotEmpty) ...[
                          buildAvatarStack(),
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
                                  color: AppColors.indigoAccent,
                                  icon: Icons.account_tree_outlined,
                                ),
                              if (task.subtasks.isNotEmpty)
                                StatusChip(
                                  label:
                                      '${task.subtasks.where((s) => s.completed).length}/${task.subtasks.length}',
                                  color: AppColors.slateLabel,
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
            ],
          ),
        ),
      ),
    );
  }
}
