import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../data/models/app_user.dart';
import '../../data/models/task.dart';
import '../../data/models/task_priority.dart';
import '../../data/models/task_status.dart';
import '../constants/app_colors.dart';
import '../constants/demo_constants.dart';
import 'editorial_hero_widgets.dart';

/// Pure white floating card container matching the reference tablet dashboard.
BoxDecoration dashboardCardDecoration({
  required bool isDark,
  double radius = 22,
  Color? color,
  Color? borderColor,
  bool showShadow = true,
}) {
  return BoxDecoration(
    color: color ?? AppColors.surface(isDark),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: borderColor ??
          (isDark
              ? AppColors.darkBorder
              : AppColors.lightBorder.withAlpha(220)),
      width: 1,
    ),
    boxShadow: showShadow
        ? (isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(70),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : [
                BoxShadow(
                  color: const Color(0xFF14294A).withAlpha(11),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: const Color(0xFF141922).withAlpha(4),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ])
        : null,
  );
}

/// Top-left hero widget: "Projects Timeline" card containing the upcoming count,
/// signature electric-blue "Progress" pill-bar mini card, dotted timeline grid
/// with clickable day pills, task capsule bars, avatar stack, and "+ Add New Task".
class ProjectsTimelineCard extends StatelessWidget {
  const ProjectsTimelineCard({
    super.key,
    required this.tasks,
    required this.usersById,
    required this.teamMembers,
    required this.referenceToday,
    required this.selectedDate,
    required this.onSelectDate,
    required this.onAddTask,
    required this.onOpenTask,
    required this.onOpenAllTasks,
  });

  final List<Task> tasks;
  final Map<String, AppUser> usersById;
  final List<AppUser> teamMembers;
  final DateTime referenceToday;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDate;
  final VoidCallback onAddTask;
  final ValueChanged<Task> onOpenTask;
  final VoidCallback onOpenAllTasks;

  static const List<String> _weekdayInitials = [
    'M', 'T', 'W', 'T', 'F', 'S', 'S',
  ];

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryInk = AppColors.primaryText(isDark);
    final muted = AppColors.mutedText(isDark);
    final blue = AppColors.accent(isDark);

    final activeTasks =
        tasks.where((t) => t.status != TaskStatus.done).toList();
    final upcomingCount = activeTasks.length;
    final total = math.max(tasks.length, 1);
    final inReviewCount =
        tasks.where((t) => t.status == TaskStatus.inReview).length;
    final inProgressCount =
        tasks.where((t) => t.status == TaskStatus.inProgress).length;
    final completeCount =
        tasks.where((t) => t.status == TaskStatus.done).length;

    final inReviewFrac = (inReviewCount / total).clamp(0.28, 0.92);
    final inProgressFrac = (inProgressCount / total).clamp(0.36, 0.94);
    final completeFrac = (completeCount / total).clamp(0.32, 0.92);

    // 10-day window centered around referenceToday
    final dayOptions = List.generate(10, (i) {
      return DateTime(
        referenceToday.year,
        referenceToday.month,
        referenceToday.day + (i - 4),
      );
    });

    // Pick up to 4 timeline tasks prioritized by selected day & active status
    final orderedTasks = List<Task>.from(tasks)
      ..sort((a, b) {
        final aSel = _sameDay(a.dueDate, selectedDate) ? 0 : 1;
        final bSel = _sameDay(b.dueDate, selectedDate) ? 0 : 1;
        if (aSel != bSel) return aSel.compareTo(bSel);
        final aActive = a.status == TaskStatus.inProgress ? 0 : 1;
        final bActive = b.status == TaskStatus.inProgress ? 0 : 1;
        if (aActive != bActive) return aActive.compareTo(bActive);
        return a.dueDate.compareTo(b.dueDate);
      });
    final timelineTasks = orderedTasks.take(4).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: dashboardCardDecoration(isDark: isDark, radius: 24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 560;
          final header = Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                'Projects Timeline',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: primaryInk,
                  letterSpacing: -0.25,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (teamMembers.isNotEmpty) ...[
                    UserAvatarStack(
                      users: teamMembers,
                      maxVisible: 4,
                      radius: 13,
                      backgroundColor: AppColors.surface(isDark),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Material(
                    color: blue,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: onAddTask,
                      borderRadius: BorderRadius.circular(999),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 9,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_rounded,
                              size: 16,
                              color: isDark
                                  ? AppColors.darkCanvas
                                  : Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Add New Task',
                              style: TextStyle(
                                color: isDark
                                    ? AppColors.darkCanvas
                                    : Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );

          final leftProgressPanel = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: onOpenAllTasks,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$upcomingCount',
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: primaryInk,
                                height: 1.05,
                                fontFeatures: AppTheme.tabularFeatures,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Upcoming Tasks',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.north_east_rounded,
                        size: 18,
                        color: primaryInk,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Signature Electric Blue Progress Mini Card
              Container(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                decoration: BoxDecoration(
                  color: blue,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: blue.withAlpha(isDark ? 65 : 58),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Progress',
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.darkCanvas
                                  : Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: onOpenAllTasks,
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withAlpha(42),
                            ),
                            child: Icon(
                              Icons.north_east_rounded,
                              size: 14,
                              color: isDark
                                  ? AppColors.darkCanvas
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _DashedPillProgressRow(
                      label: 'In Review',
                      fraction: inReviewFrac,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    _DashedPillProgressRow(
                      label: 'In Progress',
                      fraction: inProgressFrac,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    _DashedPillProgressRow(
                      label: 'Complete',
                      fraction: completeFrac,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkCanvas : Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Done',
                          style: TextStyle(
                            color: isDark ? AppColors.darkCanvas : Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: (isDark
                                      ? AppColors.darkCanvas
                                      : Colors.white)
                                  .withAlpha(200),
                              width: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'In Progress',
                            style: TextStyle(
                              color: (isDark
                                      ? AppColors.darkCanvas
                                      : Colors.white)
                                  .withAlpha(220),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );

          final timelineMatrix = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Day selector row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final d in dayOptions)
                      Builder(
                        builder: (context) {
                          final selected = _sameDay(d, selectedDate);
                          final label =
                              '${d.day}${_weekdayInitials[d.weekday - 1]}';
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: InkWell(
                              onTap: () => onSelectDate(d),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: selected ? blue : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: selected
                                        ? (isDark
                                            ? AppColors.darkCanvas
                                            : Colors.white)
                                        : muted,
                                    fontFeatures: AppTheme.tabularFeatures,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Dotted grid canvas with horizontal task pill bars
              SizedBox(
                height: 204,
                child: CustomPaint(
                  painter: _DottedTimelineGridPainter(
                    dotColor: isDark
                        ? AppColors.darkBorder
                        : const Color(0xFFDDE5F0),
                    lineColor: blue.withAlpha(isDark ? 120 : 85),
                    highlightFraction: _computeDayFraction(
                      dayOptions,
                      selectedDate,
                    ),
                  ),
                  child: timelineTasks.isEmpty
                      ? Center(
                          child: Text(
                            'No tasks scheduled for this view',
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                        )
                      : LayoutBuilder(
                          builder: (context, gridConstraints) {
                            const alignments = [0.76, 0.22, 0.62, 0.04];
                            final rowCount = math.max(timelineTasks.length, 4);
                            final rowHeight =
                                (gridConstraints.maxHeight - 8) / rowCount;
                            return Stack(
                              children: [
                                for (var i = 0; i < timelineTasks.length; i++)
                                  Builder(
                                    builder: (context) {
                                      final t = timelineTasks[i];
                                      final isFeatured = i == 1 ||
                                          (timelineTasks.length == 1 && i == 0);
                                      final barW = math
                                          .min(
                                            gridConstraints.maxWidth * 0.56,
                                            214.0,
                                          )
                                          .clamp(146.0, gridConstraints.maxWidth);
                                      final maxLeft =
                                          (gridConstraints.maxWidth - barW)
                                              .clamp(0.0, double.infinity);
                                      final left = maxLeft *
                                          alignments[i % alignments.length];
                                      final assignee = t.assigneeIds.isNotEmpty
                                          ? usersById[t.assigneeIds.first]
                                          : null;

                                      return Positioned(
                                        left: left,
                                        top: i * rowHeight + 6,
                                        width: barW,
                                        child: _TimelineTaskPill(
                                          task: t,
                                          assignee: assignee,
                                          isFeaturedBlue: isFeatured,
                                          isDark: isDark,
                                          onTap: () => onOpenTask(t),
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            );
                          },
                        ),
                ),
              ),
            ],
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: 16),
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 178, child: leftProgressPanel),
                    const SizedBox(width: 18),
                    Expanded(child: timelineMatrix),
                  ],
                )
              else ...[
                leftProgressPanel,
                const SizedBox(height: 16),
                timelineMatrix,
              ],
            ],
          );
        },
      ),
    );
  }

  double _computeDayFraction(List<DateTime> days, DateTime selected) {
    for (var i = 0; i < days.length; i++) {
      if (_sameDay(days[i], selected)) {
        return (i + 0.5) / days.length;
      }
    }
    return 0.45;
  }
}

class _DashedPillProgressRow extends StatelessWidget {
  const _DashedPillProgressRow({
    required this.label,
    required this.fraction,
    required this.isDark,
  });

  final String label;
  final double fraction;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      child: CustomPaint(
        painter: _DashedRoundedBorderPainter(
          color: (isDark ? AppColors.darkCanvas : Colors.white).withAlpha(115),
          radius: 999,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final fillW = (constraints.maxWidth * fraction.clamp(0.45, 0.96))
                .clamp(76.0, constraints.maxWidth);
            return Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: fillW,
                height: 30,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCanvas : Colors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.darkPrimaryInk
                        : AppColors.obsidianInk,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TimelineTaskPill extends StatelessWidget {
  const _TimelineTaskPill({
    required this.task,
    required this.assignee,
    required this.isFeaturedBlue,
    required this.isDark,
    required this.onTap,
  });

  final Task task;
  final AppUser? assignee;
  final bool isFeaturedBlue;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final blue = AppColors.accent(isDark);
    final pct = task.progress.clamp(0, 100);
    final fg = isFeaturedBlue
        ? (isDark ? AppColors.darkCanvas : Colors.white)
        : AppColors.primaryText(isDark);
    final subFg = isFeaturedBlue
        ? (isDark ? AppColors.darkCanvas : Colors.white).withAlpha(210)
        : AppColors.mutedText(isDark);

    final inner = Material(
      color: isFeaturedBlue ? blue : AppColors.surface(isDark),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(5, 5, 6, 5),
          child: Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: assignee?.avatarColor ??
                    (isFeaturedBlue ? Colors.white.withAlpha(70) : blue),
                foregroundColor: Colors.white,
                child: Text(
                  assignee?.initials ?? 'W',
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: fg,
                        height: 1.15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      DemoConstants.formatDate(task.dueDate),
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
                        color: subFg,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              if (isFeaturedBlue)
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCanvas : Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    task.status == TaskStatus.done
                        ? Icons.check_rounded
                        : Icons.radio_button_checked_rounded,
                    size: 13,
                    color: AppColors.emeraldGreen,
                  ),
                )
              else
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.obsidianInk,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$pct%',
                    style: const TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      fontFeatures: AppTheme.tabularFeatures,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (isFeaturedBlue) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: blue.withAlpha(isDark ? 65 : 55),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: inner,
      );
    }

    return CustomPaint(
      painter: _DashedRoundedBorderPainter(
        color: isDark ? AppColors.darkBorder : const Color(0xFFD5DEE9),
        radius: 999,
      ),
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: inner,
      ),
    );
  }
}

class _DottedTimelineGridPainter extends CustomPainter {
  const _DottedTimelineGridPainter({
    required this.dotColor,
    required this.lineColor,
    required this.highlightFraction,
  });

  final Color dotColor;
  final Color lineColor;
  final double highlightFraction;

  @override
  void paint(Canvas canvas, Size size) {
    const stepX = 16.0;
    const stepY = 16.0;
    final paint = Paint()..color = dotColor;
    for (var y = 6.0; y < size.height; y += stepY) {
      for (var x = 6.0; x < size.width; x += stepX) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
    final lx = size.width * highlightFraction.clamp(0.1, 0.9);
    canvas.drawLine(
      Offset(lx, 0),
      Offset(lx, size.height),
      Paint()
        ..color = lineColor
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant _DottedTimelineGridPainter oldDelegate) =>
      oldDelegate.dotColor != dotColor ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.highlightFraction != highlightFraction;
}

class _DashedRoundedBorderPainter extends CustomPainter {
  const _DashedRoundedBorderPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    const dashLen = 4.0;
    const gapLen = 3.2;
    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final end = math.min(dist + dashLen, metric.length);
        canvas.drawPath(metric.extractPath(dist, end), paint);
        dist += dashLen + gapLen;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// Top-right card: "Task Status" displaying bold overall completion % and
/// 3 rounded 3D-feel priority bars (High = Blue, Medium = Emerald, Low = Amber).
class TaskStatusCard extends StatelessWidget {
  const TaskStatusCard({
    super.key,
    required this.tasks,
    required this.onMoreTap,
  });

  final List<Task> tasks;
  final VoidCallback onMoreTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryInk = AppColors.primaryText(isDark);
    final muted = AppColors.mutedText(isDark);

    final total = tasks.length;
    final done = tasks.where((t) => t.status == TaskStatus.done).length;
    final overallPct = total == 0 ? 0 : ((done / total) * 100).round();

    int sharePct(bool Function(Task t) predicate) {
      if (total == 0) return 0;
      final count = tasks.where(predicate).length;
      if (count == 0) return 0;
      return ((count / total) * 100).round();
    }

    final highPct = sharePct(
      (t) => t.priority == TaskPriority.high || t.priority == TaskPriority.urgent,
    );
    final medPct = sharePct((t) => t.priority == TaskPriority.medium);
    final lowPct = sharePct((t) => t.priority == TaskPriority.low);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: dashboardCardDecoration(isDark: isDark, radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Task Status',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: primaryInk,
                    letterSpacing: -0.25,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'View task reports',
                visualDensity: VisualDensity.compact,
                onPressed: onMoreTap,
                icon: Icon(Icons.more_vert_rounded, size: 19, color: muted),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$overallPct%',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: primaryInk,
              letterSpacing: -1.0,
              height: 1.05,
              fontFeatures: AppTheme.tabularFeatures,
            ),
          ),
          const SizedBox(height: 18),
          _CylinderBarRow(
            label: 'High Priority',
            percentage: highPct,
            startColor: AppColors.electricBlue,
            endColor: AppColors.electricBlueLight,
            capColor: const Color(0xFF0A62C4),
            isDark: isDark,
          ),
          const SizedBox(height: 14),
          _CylinderBarRow(
            label: 'Medium Priority',
            percentage: medPct,
            startColor: AppColors.emeraldGreen,
            endColor: AppColors.emeraldGreenLight,
            capColor: const Color(0xFF0FA775),
            isDark: isDark,
          ),
          const SizedBox(height: 14),
          _CylinderBarRow(
            label: 'Low Priority',
            percentage: lowPct,
            startColor: AppColors.warmAmber,
            endColor: AppColors.warmAmberLight,
            capColor: const Color(0xFFD1A00F),
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

class _CylinderBarRow extends StatelessWidget {
  const _CylinderBarRow({
    required this.label,
    required this.percentage,
    required this.startColor,
    required this.endColor,
    required this.capColor,
    required this.isDark,
  });

  final String label;
  final int percentage;
  final Color startColor;
  final Color endColor;
  final Color capColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final clamped = percentage.clamp(0, 100);
    final visualFrac = clamped == 0 ? 0.22 : (clamped / 100.0).clamp(0.28, 0.98);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.mutedText(isDark),
          ),
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, constraints) {
            final barW = (constraints.maxWidth * visualFrac)
                .clamp(64.0, constraints.maxWidth);
            return Container(
              height: 30,
              width: barW,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [startColor, endColor],
                ),
                boxShadow: [
                  BoxShadow(
                    color: startColor.withAlpha(isDark ? 55 : 44),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '$clamped%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        fontFeatures: AppTheme.tabularFeatures,
                      ),
                    ),
                  ),
                  Container(
                    width: 10,
                    height: 30,
                    decoration: BoxDecoration(
                      color: capColor.withAlpha(110),
                      borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(999),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Bottom-left card: "Project Progress" with split Electric-Blue + Emerald-Green
/// semi-circular arch gauge and 3-column summary counts below.
class ProjectProgressArchCard extends StatelessWidget {
  const ProjectProgressArchCard({
    super.key,
    required this.percentage,
    required this.doneCount,
    required this.inProgressCount,
    required this.remainingCount,
    required this.onMoreTap,
  });

  final int percentage;
  final int doneCount;
  final int inProgressCount;
  final int remainingCount;
  final VoidCallback onMoreTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryInk = AppColors.primaryText(isDark);
    final muted = AppColors.mutedText(isDark);
    final clamped = percentage.clamp(0, 100);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: dashboardCardDecoration(isDark: isDark, radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Project Progress',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: primaryInk,
                    letterSpacing: -0.25,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Open projects',
                visualDensity: VisualDensity.compact,
                onPressed: onMoreTap,
                icon: Icon(Icons.more_vert_rounded, size: 19, color: muted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: SizedBox(
              width: 210,
              height: 132,
              child: CustomPaint(
                painter: _SplitArchGaugePainter(
                  fraction: clamped / 100.0,
                  trackColor: isDark
                      ? AppColors.darkSurfaceSubtle
                      : const Color(0xFFEDF1F7),
                ),
                child: Align(
                  alignment: const Alignment(0, 0.56),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$clamped%',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: primaryInk,
                          letterSpacing: -0.8,
                          height: 1.05,
                          fontFeatures: AppTheme.tabularFeatures,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Project Completed',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ArchStatCol(
                  value: doneCount,
                  label: 'Done',
                  dotColor: AppColors.electricBlue,
                  isDark: isDark,
                ),
              ),
              Expanded(
                child: _ArchStatCol(
                  value: inProgressCount,
                  label: 'Our Progress',
                  dotColor: AppColors.emeraldGreen,
                  isDark: isDark,
                ),
              ),
              Expanded(
                child: _ArchStatCol(
                  value: remainingCount,
                  label: 'Still Working',
                  dotColor: muted,
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ArchStatCol extends StatelessWidget {
  const _ArchStatCol({
    required this.value,
    required this.label,
    required this.dotColor,
    required this.isDark,
  });

  final int value;
  final String label;
  final Color dotColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryText(isDark),
            fontFeatures: AppTheme.tabularFeatures,
          ),
        ),
        const SizedBox(height: 3),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedText(isDark),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SplitArchGaugePainter extends CustomPainter {
  const _SplitArchGaugePainter({
    required this.fraction,
    required this.trackColor,
  });

  final double fraction;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeW = 24.0;
    final radius = (math.min(size.width, size.height * 1.65) - strokeW) / 2;
    final center = Offset(size.width / 2, size.height - 14);
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      rect,
      math.pi * 0.94,
      math.pi * 1.12,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round,
    );

    final clamped = fraction.clamp(0.06, 1.0);
    final totalSweep = math.pi * 1.12 * clamped;
    final blueSweep = totalSweep * 0.62;
    final greenSweep = totalSweep - blueSweep;

    if (greenSweep > 0.02) {
      canvas.drawArc(
        rect,
        math.pi * 0.94 + blueSweep,
        greenSweep,
        false,
        Paint()
          ..color = AppColors.emeraldGreen
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeW
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.drawArc(
      rect,
      math.pi * 0.94,
      blueSweep,
      false,
      Paint()
        ..color = AppColors.electricBlue
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SplitArchGaugePainter oldDelegate) =>
      oldDelegate.fraction != fraction || oldDelegate.trackColor != trackColor;
}

/// Bottom-middle card: "Today's Activity List" with circular icon badges,
/// highlighted electric-blue active row, and emerald checkmark toggle rings.
class TodayActivityListCard extends StatelessWidget {
  const TodayActivityListCard({
    super.key,
    required this.tasks,
    required this.onTaskTap,
    required this.onToggleDone,
    required this.onMoreTap,
  });

  final List<Task> tasks;
  final ValueChanged<Task> onTaskTap;
  final ValueChanged<Task> onToggleDone;
  final VoidCallback onMoreTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryInk = AppColors.primaryText(isDark);
    final muted = AppColors.mutedText(isDark);
    final blue = AppColors.accent(isDark);
    final green = AppColors.emeraldGreen;

    final shown = tasks.take(4).toList();
    final icons = [
      Icons.article_outlined,
      Icons.forum_outlined,
      Icons.assignment_outlined,
      Icons.layers_outlined,
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: dashboardCardDecoration(isDark: isDark, radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  "Today's Activity List",
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: primaryInk,
                    letterSpacing: -0.25,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Open all tasks',
                visualDensity: VisualDensity.compact,
                onPressed: onMoreTap,
                icon: Icon(Icons.more_vert_rounded, size: 19, color: muted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'All caught up — no tasks scheduled for today.',
                style: TextStyle(color: muted, fontSize: 12.5),
                textAlign: TextAlign.center,
              ),
            )
          else
            for (var i = 0; i < shown.length; i++)
              Builder(
                builder: (context) {
                  final task = shown[i];
                  final isDone = task.status == TaskStatus.done;
                  final isHighlighted =
                      task.status == TaskStatus.inProgress || i == 1;
                  return Padding(
                    padding: EdgeInsets.only(bottom: i == shown.length - 1 ? 0 : 8),
                    child: InkWell(
                      onTap: () => onTaskTap(task),
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: isHighlighted
                                    ? blue
                                    : (isDark
                                        ? AppColors.darkSurfaceSubtle
                                        : const Color(0xFFF1F4F9)),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                icons[i % icons.length],
                                size: 17,
                                color: isHighlighted
                                    ? (isDark
                                        ? AppColors.darkCanvas
                                        : Colors.white)
                                    : primaryInk,
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task.title,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: isDone ? muted : primaryInk,
                                      decoration: isDone
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    task.description.trim().isNotEmpty
                                        ? task.description
                                        : 'Due ${DemoConstants.formatDate(task.dueDate)} · ${task.dueTimeLabel}',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: muted,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Tooltip(
                              message: isDone ? 'Mark active' : 'Mark complete',
                              child: InkWell(
                                onTap: () => onToggleDone(task),
                                customBorder: const CircleBorder(),
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: (isDone || isHighlighted)
                                        ? green
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: (isDone || isHighlighted)
                                          ? green
                                          : AppColors.border(isDark),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: (isDone || isHighlighted)
                                      ? Icon(
                                          isDone
                                              ? Icons.check_rounded
                                              : Icons.circle,
                                          size: isDone ? 14 : 7,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
        ],
      ),
    );
  }
}

/// Bottom-right top card: "Team Insights" with fine vertical bar sparkline
/// and overlapping real team member avatars.
class TeamInsightsCard extends StatelessWidget {
  const TeamInsightsCard({
    super.key,
    required this.tasks,
    required this.members,
    required this.onTap,
  });

  final List<Task> tasks;
  final List<AppUser> members;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryInk = AppColors.primaryText(isDark);

    // Derive 28 fine vertical bar heights deterministically from real tasks.
    const barCount = 28;
    final heights = List<double>.generate(barCount, (i) {
      if (tasks.isEmpty) return (i % 5 + 1) * 0.14;
      final t = tasks[i % tasks.length];
      final base = ((t.progress + (i * 19)) % 85) + 15;
      return (base / 100.0).clamp(0.16, 1.0);
    });

    return Container(
      decoration: dashboardCardDecoration(isDark: isDark, radius: 24),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Team Insights',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: primaryInk,
                    letterSpacing: -0.25,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 36,
                  child: CustomPaint(
                    painter: _SparkBarsPainter(
                      heights: heights,
                      activeColor: AppColors.accent(isDark),
                      inactiveColor: isDark
                          ? AppColors.darkBorder
                          : const Color(0xFFE7ECF3),
                      activeCount: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (members.isNotEmpty)
                  UserAvatarStack(
                    users: members,
                    maxVisible: 4,
                    radius: 13.5,
                    backgroundColor: AppColors.surface(isDark),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SparkBarsPainter extends CustomPainter {
  const _SparkBarsPainter({
    required this.heights,
    required this.activeColor,
    required this.inactiveColor,
    required this.activeCount,
  });

  final List<double> heights;
  final Color activeColor;
  final Color inactiveColor;
  final int activeCount;

  @override
  void paint(Canvas canvas, Size size) {
    if (heights.isEmpty) return;
    final slotW = size.width / heights.length;
    final barW = (slotW * 0.52).clamp(2.0, 5.0);
    for (var i = 0; i < heights.length; i++) {
      final h = (heights[i] * size.height).clamp(4.0, size.height);
      final x = i * slotW + (slotW - barW) / 2;
      final y = size.height - h;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barW, h),
          const Radius.circular(2),
        ),
        Paint()..color = i < activeCount ? activeColor : inactiveColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SparkBarsPainter oldDelegate) =>
      oldDelegate.heights != heights ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.inactiveColor != inactiveColor;
}

/// Bottom-right bottom card: Interactive client-side "Time Tracker" stopwatch
/// tied to the current focus task with Start/Pause electric-blue circle button.
class TimeTrackerCard extends StatefulWidget {
  const TimeTrackerCard({
    super.key,
    required this.focusTaskTitle,
  });

  final String focusTaskTitle;

  @override
  State<TimeTrackerCard> createState() => _TimeTrackerCardState();
}

class _TimeTrackerCardState extends State<TimeTrackerCard> {
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _running = false;

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      setState(() => _running = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _elapsedSeconds++);
      });
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _elapsedSeconds = 0;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(int totalSeconds) {
    final h = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryInk = AppColors.primaryText(isDark);
    final muted = AppColors.mutedText(isDark);
    final blue = AppColors.accent(isDark);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: dashboardCardDecoration(isDark: isDark, radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Time Tracker',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: primaryInk,
                    letterSpacing: -0.25,
                  ),
                ),
              ),
              if (_elapsedSeconds > 0)
                IconButton(
                  tooltip: 'Reset timer',
                  visualDensity: VisualDensity.compact,
                  onPressed: _resetTimer,
                  icon: Icon(Icons.refresh_rounded, size: 18, color: muted),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatDuration(_elapsedSeconds),
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: primaryInk,
                        letterSpacing: -0.6,
                        height: 1.05,
                        fontFeatures: AppTheme.tabularFeatures,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.focusTaskTitle,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: muted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Tooltip(
                message: _running ? 'Pause focus timer' : 'Start focus timer',
                child: Material(
                  color: blue,
                  shape: const CircleBorder(),
                  elevation: 0,
                  child: InkWell(
                    onTap: _toggleTimer,
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: blue.withAlpha(isDark ? 70 : 60),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Icon(
                        _running
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: isDark ? AppColors.darkCanvas : Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
