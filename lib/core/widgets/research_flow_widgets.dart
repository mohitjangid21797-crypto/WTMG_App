import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../data/models/app_user.dart';
import '../../data/models/project.dart';
import '../../data/models/task.dart';
import '../../data/models/task_status.dart';
import '../../data/models/work_list.dart';
import '../constants/app_colors.dart';
import '../constants/demo_constants.dart';
import '../navigation/route_names.dart';
import 'app_card.dart';
import 'editorial_hero_widgets.dart';
import 'status_chip.dart';

/// Resolves a clear, icon-paired state badge for a task so overdue, blocked,
/// due-soon, in-progress, and completed states are never shown by color alone.
class TaskStateCue {
  const TaskStateCue({
    required this.label,
    required this.color,
    required this.icon,
    this.isUrgent = false,
  });

  final String label;
  final Color color;
  final IconData icon;
  final bool isUrgent;

  static TaskStateCue fromTask(
    Task task,
    DateTime today, {
    bool isDark = true,
  }) {
    if (task.status == TaskStatus.done) {
      return TaskStateCue(
        label: 'Completed',
        color: AppColors.success(isDark),
        icon: Icons.check_circle_rounded,
      );
    }
    if (task.status == TaskStatus.blocked) {
      return TaskStateCue(
        label: 'Blocked',
        color: AppColors.danger(isDark),
        icon: Icons.block_rounded,
        isUrgent: true,
      );
    }
    if (task.isOverdue(today)) {
      return TaskStateCue(
        label: 'Overdue',
        color: AppColors.danger(isDark),
        icon: Icons.warning_amber_rounded,
        isUrgent: true,
      );
    }
    final dueDay = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);
    final refDay = DateTime(today.year, today.month, today.day);
    final diffDays = dueDay.difference(refDay).inDays;
    if (diffDays <= 2 && diffDays >= 0) {
      return TaskStateCue(
        label: diffDays == 0 ? 'Due Today' : 'Due Soon',
        color: AppColors.warning(isDark),
        icon: Icons.schedule_rounded,
        isUrgent: true,
      );
    }
    if (task.status == TaskStatus.inReview) {
      return TaskStateCue(
        label: 'In Review',
        color: AppColors.warning(isDark),
        icon: Icons.rate_review_outlined,
      );
    }
    if (task.status == TaskStatus.inProgress) {
      return TaskStateCue(
        label: 'In Progress',
        color: AppColors.accent(isDark),
        icon: Icons.play_circle_outline_rounded,
      );
    }
    return TaskStateCue(
      label: 'Queued',
      color: AppColors.mutedText(isDark),
      icon: Icons.radio_button_unchecked_rounded,
    );
  }
}

/// Interactive accessible circular status toggle button for quick task completion.
class TaskStatusToggle extends StatelessWidget {
  const TaskStatusToggle({
    super.key,
    required this.isDone,
    required this.cue,
    this.onTap,
  });

  final bool isDone;
  final TaskStateCue cue;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final fillColor = isDone ? AppColors.success(isDark) : cue.color;
    final fgColor = isDark ? AppColors.darkCanvas : Colors.white;

    return Tooltip(
      message: isDone ? 'Mark as active' : 'Mark completed',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: AnimatedContainer(
          duration: disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 160),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: fillColor.withAlpha(isDone ? 255 : (isDark ? 40 : 28)),
            shape: BoxShape.circle,
            border: Border.all(
              color: fillColor,
              width: 1.5,
            ),
          ),
          child: Icon(
            isDone ? Icons.check_rounded : cue.icon,
            size: 16.5,
            color: isDone ? fgColor : fillColor,
          ),
        ),
      ),
    );
  }
}

/// Spotlight card for the user's current highest-priority focus task on Home.
class CurrentFocusCard extends StatelessWidget {
  const CurrentFocusCard({
    super.key,
    required this.task,
    this.project,
    this.workList,
    required this.onOpenTask,
    this.onMarkDone,
  });

  final Task task;
  final Project? project;
  final WorkList? workList;
  final VoidCallback onOpenTask;
  final VoidCallback? onMarkDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final today = DemoConstants.demoReferenceToday;
    final cue = TaskStateCue.fromTask(task, today, isDark: isDark);
    final accent = AppColors.accent(isDark);
    final breadcrumb = [
      ?project?.name,
      ?workList?.name,
    ].join('  ›  ');

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkElevated : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: accent.withAlpha(isDark ? 120 : 95),
          width: 1.15,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(85),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : [
                BoxShadow(
                  color: AppColors.lightPrimaryInk.withAlpha(10),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onOpenTask,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.elevatedSurface(isDark),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: accent.withAlpha(110),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.center_focus_strong_rounded,
                                  size: 13,
                                  color: accent,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'CURRENT FOCUS',
                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatusChip(
                            label: cue.label,
                            color: cue.color,
                            icon: cue.icon,
                          ),
                        ],
                      ),
                    ),
                    if (onMarkDone != null && task.status != TaskStatus.done)
                      IconButton(
                        tooltip: 'Mark focus task done',
                        onPressed: onMarkDone,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.check_circle_outline_rounded,
                          color: accent,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (breadcrumb.isNotEmpty) ...[
                            Text(
                              breadcrumb,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: accent,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                          ],
                          Text(
                            task.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                              color: AppColors.primaryText(isDark),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Due ${DemoConstants.formatDate(task.dueDate)} · ${task.dueTimeLabel}'
                            '${task.dependencyIds.isNotEmpty ? ' · ${task.dependencyIds.length} linked' : ''}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                              fontFeatures: AppTheme.tabularFeatures,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 58,
                      height: 58,
                      child: CustomPaint(
                        painter: _MiniProgressRingPainter(
                          fraction: task.progress / 100.0,
                          trackColor: isDark
                              ? AppColors.canalDarkTrack
                              : AppColors.canalLightTint,
                          progressColor: cue.isUrgent ? cue.color : accent,
                        ),
                        child: Center(
                          child: Text(
                            '${task.progress}%',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: AppTheme.tabularFeatures,
                              color: AppColors.primaryText(isDark),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SegmentedProgressBar(
                        progress: task.progress,
                        segmentCount: 14,
                        height: 6.5,
                        activeColor: cue.isUrgent ? cue.color : accent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: onOpenTask,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      child: const Text('Open Focus'),
                    ),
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

/// Horizontal strip of dark-elevated / mist-light project cards matching Screen 2
/// of the dark reference: segmented canal-cyan progress bars, avatar stacks, and countdowns.
class ProjectMomentumStrip extends StatelessWidget {
  const ProjectMomentumStrip({
    super.key,
    required this.projects,
    required this.visibleTasks,
    required this.onOpenProject,
    this.usersById = const {},
  });

  final List<Project> projects;
  final List<Task> visibleTasks;
  final ValueChanged<Project> onOpenProject;
  final Map<String, AppUser> usersById;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final today = DemoConstants.demoReferenceToday;
    final accent = AppColors.accent(isDark);

    if (projects.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 198,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: projects.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final project = projects[index];
          final pTasks =
              visibleTasks.where((t) => t.projectId == project.id).toList();
          final blockedCount = pTasks
              .where((t) => t.status == TaskStatus.blocked)
              .length;
          final overdueCount = pTasks.where((t) => t.isOverdue(today)).length;

          final daysLeft = project.dueDate
              .difference(DateTime(today.year, today.month, today.day))
              .inDays;
          final dueText = daysLeft < 0
              ? '${daysLeft.abs()}d late'
              : (daysLeft == 0
                  ? 'Today'
                  : '$daysLeft day${daysLeft == 1 ? '' : 's'}');

          final members = project.members
              .map((m) => usersById[m.userId])
              .whereType<AppUser>()
              .toList();

          final isFeatured = index == 0;
          final cardSurface = isFeatured
              ? AppColors.elevatedSurface(isDark)
              : AppColors.surface(isDark);
          final borderCol = isFeatured
              ? accent.withAlpha(isDark ? 140 : 120)
              : theme.colorScheme.outlineVariant;
          final titleColor = AppColors.primaryText(isDark);
          final hasAttention = blockedCount > 0 || overdueCount > 0;
          final badgeLabel = hasAttention
              ? 'Attention'
              : (project.visibleToWholeGroup ? 'Group' : 'Restricted');
          final badgeColor = hasAttention
              ? AppColors.warning(isDark)
              : (project.visibleToWholeGroup
                  ? accent
                  : AppColors.violet(isDark));

          final cardWidth =
              math.min(266.0, math.max(220.0, MediaQuery.sizeOf(context).width - 48));
          return SizedBox(
            width: cardWidth,
            child: Container(
              decoration: BoxDecoration(
                color: cardSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: borderCol,
                  width: isFeatured ? 1.25 : 1,
                ),
                boxShadow: isDark
                    ? [
                        BoxShadow(
                          color: Colors.black.withAlpha(75),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: AppColors.lightPrimaryInk.withAlpha(8),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onOpenProject(project),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: badgeColor.withAlpha(isDark ? 36 : 22),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: badgeColor.withAlpha(80),
                                  width: 0.7,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    hasAttention
                                        ? Icons.warning_amber_rounded
                                        : (project.visibleToWholeGroup
                                            ? Icons.public_outlined
                                            : Icons.lock_outline),
                                    size: 11,
                                    color: badgeColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    badgeLabel,
                                    style: TextStyle(
                                      color: badgeColor,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.more_horiz_rounded,
                              size: 18,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          project.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: titleColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            height: 1.25,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DemoConstants.formatDate(project.dueDate),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                            fontFeatures: AppTheme.tabularFeatures,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Progress',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${project.progress}%',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: accent,
                                fontWeight: FontWeight.w800,
                                fontFeatures: AppTheme.tabularFeatures,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        SegmentedProgressBar(
                          progress: project.progress,
                          segmentCount: 12,
                          height: 6.5,
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Expanded(
                              child: members.isNotEmpty
                                  ? UserAvatarStack(
                                      users: members,
                                      maxVisible: 2,
                                      radius: 11,
                                      backgroundColor: cardSurface,
                                    )
                                  : Text(
                                      '${project.members.length} members',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                            ),
                            Icon(
                              Icons.task_alt_rounded,
                              size: 13,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${pTasks.length}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                                fontFeatures: AppTheme.tabularFeatures,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Icon(
                              Icons.hourglass_bottom_rounded,
                              size: 13,
                              color: daysLeft < 0
                                  ? AppColors.danger(isDark)
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              dueText,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontFeatures: AppTheme.tabularFeatures,
                                color: daysLeft < 0
                                    ? AppColors.danger(isDark)
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Chronological research stream cards with left semantic accent edge,
/// interactive completion toggle, metadata footer, and collaborator avatars.
class ResearchStreamTimeline extends StatelessWidget {
  const ResearchStreamTimeline({
    super.key,
    required this.tasks,
    required this.projectsById,
    required this.listsById,
    required this.usersById,
    required this.onTaskTap,
    this.onToggleTaskDone,
    this.showDateOnRail = false,
  });

  final List<Task> tasks;
  final Map<String, Project> projectsById;
  final Map<String, WorkList> listsById;
  final Map<String, AppUser> usersById;
  final ValueChanged<Task> onTaskTap;
  final ValueChanged<Task>? onToggleTaskDone;
  final bool showDateOnRail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final today = DemoConstants.demoReferenceToday;
    final accent = AppColors.accent(isDark);

    if (tasks.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        for (var i = 0; i < tasks.length; i++)
          Builder(
            builder: (context) {
              final task = tasks[i];
              final cue = TaskStateCue.fromTask(task, today, isDark: isDark);
              final project =
                  task.projectId != null ? projectsById[task.projectId] : null;
              final list = listsById[task.listId];
              final isDone = task.status == TaskStatus.done;
              final cardColor = AppColors.surface(isDark);
              final accentBarColor = cue.isUrgent
                  ? cue.color
                  : (isDone ? AppColors.success(isDark) : accent);

              final assignees = task.assigneeIds
                  .map((id) => usersById[id])
                  .whereType<AppUser>()
                  .toList();

              return Padding(
                padding: EdgeInsets.only(bottom: i == tasks.length - 1 ? 0 : 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: cue.isUrgent
                          ? cue.color.withAlpha(115)
                          : theme.colorScheme.outlineVariant,
                    ),
                    boxShadow: isDark
                        ? [
                            BoxShadow(
                              color: Colors.black.withAlpha(65),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: AppColors.lightPrimaryInk.withAlpha(8),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => onTaskTap(task),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(width: 4.5, color: accentBarColor),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  14,
                                  14,
                                  12,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      task.title,
                                                      style: theme
                                                          .textTheme.titleSmall
                                                          ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        fontSize: 15,
                                                        decoration: isDone
                                                            ? TextDecoration
                                                                .lineThrough
                                                            : null,
                                                        color: isDone
                                                            ? theme.colorScheme
                                                                .onSurfaceVariant
                                                            : AppColors
                                                                .primaryText(
                                                                isDark,
                                                              ),
                                                      ),
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  if (task.restricted) ...[
                                                    const SizedBox(width: 6),
                                                    Tooltip(
                                                      message:
                                                          'Restricted task',
                                                      child: Icon(
                                                        Icons
                                                            .lock_outline_rounded,
                                                        size: 15,
                                                        color: AppColors.warning(
                                                          isDark,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                              if (project != null ||
                                                  list != null) ...[
                                                const SizedBox(height: 3),
                                                Text(
                                                  [
                                                    ?project?.name,
                                                    ?list?.name,
                                                  ].join(' · '),
                                                  style: theme
                                                      .textTheme.bodySmall
                                                      ?.copyWith(
                                                    color: theme.colorScheme
                                                        .onSurfaceVariant,
                                                    fontSize: 12.5,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        TaskStatusToggle(
                                          isDone: isDone,
                                          cue: cue,
                                          onTap: onToggleTaskDone != null
                                              ? () => onToggleTaskDone!(task)
                                              : () => onTaskTap(task),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Divider(
                                      height: 1,
                                      color: theme.colorScheme.outlineVariant,
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      alignment: WrapAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          showDateOnRail
                                              ? '${DemoConstants.formatDate(task.dueDate)} · ${task.dueTimeLabel}'
                                              : 'Due ${task.dueTimeLabel}',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: cue.isUrgent
                                                ? cue.color
                                                : theme.colorScheme
                                                    .onSurfaceVariant,
                                            fontWeight: FontWeight.w600,
                                            fontFeatures:
                                                AppTheme.tabularFeatures,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            StatusChip(
                                              label: cue.label,
                                              color: cue.color,
                                              icon: cue.icon,
                                            ),
                                            if (assignees.isNotEmpty) ...[
                                              const SizedBox(width: 8),
                                              UserAvatarStack(
                                                users: assignees,
                                                maxVisible: 2,
                                                radius: 11,
                                                backgroundColor: cardColor,
                                              ),
                                            ],
                                          ],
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
                ),
              );
            },
          ),
      ],
    );
  }
}

/// Shows where a task sits in its broader Project -> List -> Task -> Downstream workflow.
class TaskWorkflowPathCard extends StatelessWidget {
  const TaskWorkflowPathCard({
    super.key,
    required this.task,
    this.project,
    this.workList,
    required this.downstreamCount,
  });

  final Task task;
  final Project? project;
  final WorkList? workList;
  final int downstreamCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final cue = TaskStateCue.fromTask(
      task,
      DemoConstants.demoReferenceToday,
      isDark: isDark,
    );

    Widget buildStepNode({
      required IconData icon,
      required String kind,
      required String title,
      required Color nodeAccent,
      bool isActive = false,
      VoidCallback? onTap,
    }) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.elevatedSurface(isDark)
                : AppColors.subtleSurface(isDark),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isActive ? accent : theme.colorScheme.outlineVariant,
              width: isActive ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: nodeAccent.withAlpha(32),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 16, color: nodeAccent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kind,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      title,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryText(isDark),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.route_outlined,
                size: 18,
                color: accent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Workflow Placement',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              StatusChip(
                label: '${task.progress}%',
                color: cue.color,
                icon: cue.icon,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (project != null) ...[
            buildStepNode(
              icon: Icons.workspaces_outline,
              kind: 'PROJECT',
              title: '${project!.name} (${project!.progress}%)',
              nodeAccent: accent,
              onTap: () => Navigator.of(context).pushNamed(
                RouteNames.projectDetail,
                arguments: project!.id,
              ),
            ),
            const _WorkflowConnectorArrow(),
          ],
          if (workList != null) ...[
            buildStepNode(
              icon: workList!.type == WorkListType.personal
                  ? Icons.lock_outline
                  : Icons.list_alt_rounded,
              kind: '${workList!.type.label.toUpperCase()} LIST',
              title: workList!.name,
              nodeAccent: AppColors.violet(isDark),
              onTap: () => Navigator.of(context).pushNamed(
                RouteNames.listDetail,
                arguments: workList!.id,
              ),
            ),
            const _WorkflowConnectorArrow(),
          ],
          buildStepNode(
            icon: cue.icon,
            kind: 'CURRENT TASK · ${cue.label.toUpperCase()}',
            title: task.title,
            nodeAccent: cue.color,
            isActive: true,
          ),
          if (downstreamCount > 0) ...[
            const _WorkflowConnectorArrow(),
            buildStepNode(
              icon: Icons.subdirectory_arrow_right_rounded,
              kind: 'UNBLOCKS',
              title:
                  '$downstreamCount downstream ${downstreamCount == 1 ? 'task' : 'tasks'} waiting on this milestone',
              nodeAccent: AppColors.warning(isDark),
            ),
          ],
        ],
      ),
    );
  }
}

class _WorkflowConnectorArrow extends StatelessWidget {
  const _WorkflowConnectorArrow();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 18,
      width: 48,
      child: CustomPaint(
        painter: _VerticalPathConnectorPainter(
          color: AppColors.accent(isDark),
        ),
      ),
    );
  }
}

/// Interactive relationship map showing Upstream Prerequisites -> Current Task -> Downstream Tasks.
class DependencyPathCard extends StatelessWidget {
  const DependencyPathCard({
    super.key,
    required this.task,
    required this.upstreamTasks,
    required this.downstreamTasks,
    required this.onLinkTap,
    required this.onOpenTask,
    required this.onRemoveDependency,
  });

  final Task task;
  final List<Task> upstreamTasks;
  final List<Task> downstreamTasks;
  final VoidCallback onLinkTap;
  final ValueChanged<String> onOpenTask;
  final ValueChanged<String> onRemoveDependency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final today = DemoConstants.demoReferenceToday;
    final accent = AppColors.accent(isDark);
    final currentCue = TaskStateCue.fromTask(task, today, isDark: isDark);

    Widget buildDepNode(
      Task dep, {
      required bool canUnlink,
      required String relationLabel,
    }) {
      final cue = TaskStateCue.fromTask(dep, today, isDark: isDark);
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.subtleSurface(isDark),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cue.color.withAlpha(95)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => onOpenTask(dep.id),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              children: [
                Icon(cue.icon, size: 17, color: cue.color),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$relationLabel · ${cue.label}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          color: cue.color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        dep.title,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (canUnlink)
                  IconButton(
                    tooltip: 'Unlink dependency',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.link_off_rounded, size: 17),
                    onPressed: () => onRemoveDependency(dep.id),
                  )
                else
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Dependency Flow (${upstreamTasks.length} upstream · ${downstreamTasks.length} downstream)',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onLinkTap,
              icon: const Icon(Icons.add_link_rounded, size: 18),
              label: const Text('Link'),
            ),
          ],
        ),
        if (upstreamTasks.isEmpty && downstreamTasks.isEmpty)
          Text(
            'No prerequisite or downstream tasks linked yet. Tap Link to connect related work.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else ...[
          const SizedBox(height: 8),
          if (upstreamTasks.isNotEmpty) ...[
            for (final dep in upstreamTasks)
              buildDepNode(
                dep,
                canUnlink: true,
                relationLabel: 'REQUIRES',
              ),
            const _WorkflowConnectorArrow(),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.elevatedSurface(isDark),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accent, width: 1.3),
            ),
            child: Row(
              children: [
                Icon(currentCue.icon, size: 18, color: currentCue.color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Current: ${task.title}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryText(isDark),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          if (downstreamTasks.isNotEmpty) ...[
            const _WorkflowConnectorArrow(),
            for (final next in downstreamTasks)
              buildDepNode(
                next,
                canUnlink: false,
                relationLabel: 'ENABLES',
              ),
          ],
        ],
      ],
    );
  }
}

/// Interactive Research Map showing a Project's connected People, Workstream Lists,
/// and Milestone Tasks linked by custom-painted curved paths.
class ProjectResearchMap extends StatelessWidget {
  const ProjectResearchMap({
    super.key,
    required this.project,
    required this.lists,
    required this.tasks,
    required this.usersById,
    required this.onOpenList,
    required this.onOpenTask,
    required this.onOpenMember,
    this.onOpenProject,
  });

  final Project project;
  final List<WorkList> lists;
  final List<Task> tasks;
  final Map<String, AppUser> usersById;
  final ValueChanged<WorkList> onOpenList;
  final ValueChanged<Task> onOpenTask;
  final ValueChanged<AppUser> onOpenMember;
  final VoidCallback? onOpenProject;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final today = DemoConstants.demoReferenceToday;
    final orderedTasks = List<Task>.from(tasks)
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final visibleFlowTasks = orderedTasks.take(5).toList();

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.elevatedSurface(isDark),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.hub_outlined,
                  size: 19,
                  color: accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Research Map',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'People, workstream lists, and task milestones',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              StatusChip(
                label: '${project.progress}%',
                color: project.progress >= 100
                    ? AppColors.success(isDark)
                    : accent,
                icon: Icons.track_changes_rounded,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Core Project Node
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: onOpenProject,
              child: Ink(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: AppColors.canalHeroGradient(isDark: isDark),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: accent.withAlpha(85),
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: CustomPaint(
                        painter: _MiniProgressRingPainter(
                          fraction: project.progress / 100.0,
                          trackColor: isDark
                              ? AppColors.canalDarkTrack
                              : Colors.white.withAlpha(55),
                          progressColor: isDark ? AppColors.canalDark : Colors.white,
                        ),
                        child: Center(
                          child: Text(
                            '${project.progress}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              fontFeatures: AppTheme.tabularFeatures,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${project.members.length} members · ${lists.length} lists · ${tasks.length} tasks',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white.withAlpha(205),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onOpenProject != null)
                      Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white.withAlpha(210),
                      ),
                  ],
                ),
              ),
            ),
          ),
          // Branching curved connector painter
          SizedBox(
            height: 28,
            child: CustomPaint(
              painter: _BranchSplitPainter(
                lineColor: accent.withAlpha(isDark ? 150 : 120),
                dotColor: accent,
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final twoCols = constraints.maxWidth >= 460;
              final teamPanel = _MapBranchBox(
                title: 'Team (${project.members.length})',
                icon: Icons.groups_outlined,
                isEmptyText: 'No members assigned',
                children: project.members.map((m) {
                  final user = usersById[m.userId];
                  if (user == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => onOpenMember(user),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: user.avatarColor,
                            foregroundColor: Colors.white,
                            child: Text(
                              user.initials,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              '${user.displayName} (${m.role.label})',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );

              final listsPanel = _MapBranchBox(
                title: 'Workstreams (${lists.length})',
                icon: Icons.list_alt_rounded,
                isEmptyText: 'No linked lists visible',
                children: lists.map((list) {
                  final count =
                      tasks.where((t) => t.listId == list.id).length;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => onOpenList(list),
                      child: Row(
                        children: [
                          Icon(
                            list.type == WorkListType.personal
                                ? Icons.lock_outline
                                : Icons.workspaces_outlined,
                            size: 14,
                            color: accent,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${list.name} ($count)',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );

              if (!twoCols) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    teamPanel,
                    const SizedBox(height: 10),
                    listsPanel,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: teamPanel),
                  const SizedBox(width: 10),
                  Expanded(child: listsPanel),
                ],
              );
            },
          ),
          if (visibleFlowTasks.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Connected Milestone Flow',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.primaryText(isDark),
              ),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < visibleFlowTasks.length; i++)
              Builder(
                builder: (context) {
                  final t = visibleFlowTasks[i];
                  final cue = TaskStateCue.fromTask(t, today, isDark: isDark);
                  final isLast = i == visibleFlowTasks.length - 1;
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: 24,
                          child: CustomPaint(
                            painter: _StreamNodeRailPainter(
                              isFirst: i == 0,
                              isLast: isLast,
                              nodeColor: cue.color,
                              railColor: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.canalLight.withAlpha(65),
                              isDone: t.status == TaskStatus.done,
                              isHighlight: t.status == TaskStatus.inProgress,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => onOpenTask(t),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.subtleSurface(isDark),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: cue.isUrgent
                                        ? cue.color.withAlpha(110)
                                        : theme.colorScheme.outlineVariant,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            t.title,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            '${DemoConstants.formatDate(t.dueDate)}'
                                            '${t.dependencyIds.isNotEmpty ? ' · ${t.dependencyIds.length} dep' : ''}',
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              fontSize: 10.5,
                                              color: theme
                                                  .colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    StatusChip(
                                      label: cue.label,
                                      color: cue.color,
                                      icon: cue.icon,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ],
      ),
    );
  }
}

class _MapBranchBox extends StatelessWidget {
  const _MapBranchBox({
    required this.title,
    required this.icon,
    required this.isEmptyText,
    required this.children,
  });

  final String title;
  final IconData icon;
  final String isEmptyText;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.subtleSurface(isDark),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 15,
                color: AppColors.accent(isDark),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryText(isDark),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (children.isEmpty)
            Text(
              isEmptyText,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else
            ...children,
        ],
      ),
    );
  }
}

class _MiniProgressRingPainter extends CustomPainter {
  const _MiniProgressRingPainter({
    required this.fraction,
    required this.trackColor,
    required this.progressColor,
  });

  final double fraction;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 4;
    const strokeWidth = 5.5;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    final sweep = (fraction.clamp(0.0, 1.0)) * 2 * math.pi;
    if (sweep > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweep,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MiniProgressRingPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}

class _StreamNodeRailPainter extends CustomPainter {
  const _StreamNodeRailPainter({
    required this.isFirst,
    required this.isLast,
    required this.nodeColor,
    required this.railColor,
    required this.isDone,
    required this.isHighlight,
  });

  final bool isFirst;
  final bool isLast;
  final Color nodeColor;
  final Color railColor;
  final bool isDone;
  final bool isHighlight;

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    const nodeY = 22.0;

    final railPaint = Paint()
      ..color = railColor
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    if (!isFirst) {
      canvas.drawLine(
        Offset(centerX, 0),
        Offset(centerX, nodeY - 8),
        railPaint,
      );
    }
    if (!isLast) {
      canvas.drawLine(
        Offset(centerX, nodeY + 8),
        Offset(centerX, size.height),
        railPaint,
      );
    }

    if (isHighlight) {
      canvas.drawCircle(
        Offset(centerX, nodeY),
        9.5,
        Paint()..color = nodeColor.withAlpha(46),
      );
    }

    if (isDone) {
      canvas.drawCircle(
        Offset(centerX, nodeY),
        6.5,
        Paint()..color = nodeColor,
      );
    } else {
      canvas.drawCircle(
        Offset(centerX, nodeY),
        6,
        Paint()..color = nodeColor,
      );
      canvas.drawCircle(
        Offset(centerX, nodeY),
        2.8,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StreamNodeRailPainter oldDelegate) =>
      oldDelegate.isFirst != isFirst ||
      oldDelegate.isLast != isLast ||
      oldDelegate.nodeColor != nodeColor ||
      oldDelegate.railColor != railColor ||
      oldDelegate.isDone != isDone ||
      oldDelegate.isHighlight != isHighlight;
}

class _VerticalPathConnectorPainter extends CustomPainter {
  const _VerticalPathConnectorPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(x, 0), Offset(x, size.height - 2), paint);
    final arrow = Path()
      ..moveTo(x - 4, size.height - 6)
      ..lineTo(x, size.height - 1)
      ..lineTo(x + 4, size.height - 6);
    canvas.drawPath(arrow, paint);
  }

  @override
  bool shouldRepaint(covariant _VerticalPathConnectorPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _BranchSplitPainter extends CustomPainter {
  const _BranchSplitPainter({
    required this.lineColor,
    required this.dotColor,
  });

  final Color lineColor;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final midX = size.width / 2;
    final leftX = size.width * 0.25;
    final rightX = size.width * 0.75;
    final h = size.height;

    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final leftCurve = Path()
      ..moveTo(midX, 0)
      ..cubicTo(midX, h * 0.55, leftX, h * 0.45, leftX, h);
    final rightCurve = Path()
      ..moveTo(midX, 0)
      ..cubicTo(midX, h * 0.55, rightX, h * 0.45, rightX, h);

    canvas.drawPath(leftCurve, paint);
    canvas.drawPath(rightCurve, paint);
    canvas.drawCircle(Offset(midX, 3), 3.5, Paint()..color = dotColor);
  }

  @override
  bool shouldRepaint(covariant _BranchSplitPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor || oldDelegate.dotColor != dotColor;
}

/// Custom-painted chronological span track with today marker and milestone endpoints.
class TimelineGanttTrack extends StatelessWidget {
  const TimelineGanttTrack({
    super.key,
    required this.leftFraction,
    required this.widthFraction,
    required this.progressFraction,
    required this.todayFraction,
  });

  final double leftFraction;
  final double widthFraction;
  final double progressFraction;
  final double? todayFraction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    return SizedBox(
      height: 22,
      child: CustomPaint(
        painter: _TimelineSpanTrackPainter(
          leftFraction: leftFraction,
          widthFraction: widthFraction,
          progressFraction: progressFraction,
          todayFraction: todayFraction,
          trackColor:
              isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
          spanColor: accent.withAlpha(isDark ? 72 : 55),
          progressColor: accent,
          todayColor: AppColors.warning(isDark),
        ),
      ),
    );
  }
}

class _TimelineSpanTrackPainter extends CustomPainter {
  const _TimelineSpanTrackPainter({
    required this.leftFraction,
    required this.widthFraction,
    required this.progressFraction,
    required this.todayFraction,
    required this.trackColor,
    required this.spanColor,
    required this.progressColor,
    required this.todayColor,
  });

  final double leftFraction;
  final double widthFraction;
  final double progressFraction;
  final double? todayFraction;
  final Color trackColor;
  final Color spanColor;
  final Color progressColor;
  final Color todayColor;

  @override
  void paint(Canvas canvas, Size size) {
    final trackRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 5, size.width, 12),
      const Radius.circular(6),
    );
    canvas.drawRRect(trackRect, Paint()..color = trackColor);

    final startX = (size.width * leftFraction).clamp(0.0, size.width - 16);
    final spanW =
        (size.width * widthFraction).clamp(16.0, size.width - startX);
    final spanRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(startX, 5, spanW, 12),
      const Radius.circular(6),
    );
    canvas.drawRRect(spanRect, Paint()..color = spanColor);

    final fillW = (spanW * progressFraction.clamp(0.04, 1.0));
    final fillRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(startX, 5, fillW, 12),
      const Radius.circular(6),
    );
    canvas.drawRRect(fillRect, Paint()..color = progressColor);

    if (todayFraction != null) {
      final tx = (size.width * todayFraction!).clamp(2.0, size.width - 2.0);
      canvas.drawLine(
        Offset(tx, 1),
        Offset(tx, size.height - 1),
        Paint()
          ..color = todayColor
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(Offset(tx, 3), 2.8, Paint()..color = todayColor);
    }
  }

  @override
  bool shouldRepaint(covariant _TimelineSpanTrackPainter oldDelegate) =>
      oldDelegate.leftFraction != leftFraction ||
      oldDelegate.widthFraction != widthFraction ||
      oldDelegate.progressFraction != progressFraction ||
      oldDelegate.todayFraction != todayFraction;
}
