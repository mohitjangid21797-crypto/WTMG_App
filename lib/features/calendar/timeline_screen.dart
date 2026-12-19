import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/editorial_hero_widgets.dart';
import '../../core/widgets/reference_cards.dart';
import '../../core/widgets/research_flow_widgets.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/app_user.dart';
import '../../data/models/task_status.dart';
import '../../state/app_state.dart';

class TimelineScreen extends StatelessWidget {
  const TimelineScreen({super.key});

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _fullWeekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentUser = appState.userState.currentUser;
    final projects = appState.visibleProjects;
    final tasks = List.of(appState.visibleTasks)
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    final now = DemoConstants.demoReferenceToday;
    var windowStart = DateTime(now.year, now.month - 1, 1);
    var windowEnd = DateTime(now.year, now.month + 5, 1);
    for (final p in projects) {
      if (p.startDate.isBefore(windowStart)) {
        windowStart = p.startDate.subtract(const Duration(days: 7));
      }
      if (p.dueDate.isAfter(windowEnd)) {
        windowEnd = p.dueDate.add(const Duration(days: 7));
      }
    }
    final totalSpanDays =
        windowEnd.difference(windowStart).inDays.clamp(1, 3650);
    final todayOffset = now.difference(windowStart).inDays;
    final todayFraction = (todayOffset >= 0 && todayOffset <= totalSpanDays)
        ? todayOffset / totalSpanDays
        : null;

    final yearShort = (now.year % 100).toString().padLeft(2, '0');
    final dateLine1 = '${_monthNames[now.month - 1]}, $yearShort';
    final dateLine2 =
        '${now.day.toString().padLeft(2, '0')}, ${_fullWeekdays[now.weekday - 1]}';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Screen 2 Centered Header
                Row(
                  children: [
                    CircularIconBadgeButton(
                      tooltip: 'Back',
                      icon: Icons.chevron_left_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        'Timeline',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    CircularIconBadgeButton(
                      tooltip: 'Notifications',
                      icon: Icons.notifications_none_rounded,
                      showDot: appState.notificationState.unreadCount > 0,
                      onTap: () => Navigator.of(context)
                          .pushNamed(RouteNames.notifications),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dateLine1,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.w500,
                              height: 1.12,
                              letterSpacing: -0.6,
                            ),
                          ),
                          Text(
                            dateLine2,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              height: 1.14,
                              letterSpacing: -0.6,
                              fontFeatures: AppTheme.tabularFeatures,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CircularIconBadgeButton(
                      tooltip: 'Open Schedule',
                      icon: Icons.calendar_today_outlined,
                      iconSize: 18,
                      onTap: () => Navigator.of(context)
                          .pushNamed(RouteNames.calendar),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (projects.isEmpty)
                  const AppCard(
                    child: AppEmptyState(
                      icon: Icons.view_timeline_outlined,
                      title: 'No visible projects',
                      message:
                          'Create a project to track milestones on the timeline.',
                    ),
                  )
                else
                  ...projects.map((p) {
                    final startOffset = p.startDate
                        .difference(windowStart)
                        .inDays
                        .clamp(0, totalSpanDays);
                    final endOffset = p.dueDate
                        .difference(windowStart)
                        .inDays
                        .clamp(startOffset + 1, totalSpanDays);
                    final leftFraction = startOffset / totalSpanDays;
                    final widthFraction =
                        ((endOffset - startOffset) / totalSpanDays).clamp(
                      0.08,
                      1.0,
                    );

                    final pTasks =
                        tasks.where((t) => t.projectId == p.id).toList();
                    final urgentCount = pTasks
                        .where(
                          (t) =>
                              t.status == TaskStatus.blocked ||
                              t.isOverdue(now),
                        )
                        .length;
                    final members = p.members
                        .map((m) => appState.userState.usersById[m.userId])
                        .whereType<AppUser>()
                        .toList();

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AppCard(
                        onTap: () => Navigator.of(context).pushNamed(
                          RouteNames.projectDetail,
                          arguments: p.id,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    p.name,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (urgentCount > 0) ...[
                                  StatusChip(
                                    label: '$urgentCount attention',
                                    color: AppColors.danger(isDark),
                                    useDot: true,
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Icon(
                                  Icons.more_vert_rounded,
                                  size: 18,
                                  color: AppColors.primaryText(isDark),
                                ),
                              ],
                            ),
                            if (p.description.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                p.description,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.mutedText(isDark),
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            const SizedBox(height: 10),
                            if (members.isNotEmpty) ...[
                              UserAvatarStack(
                                users: members,
                                maxVisible: 3,
                                radius: 12,
                                backgroundColor: AppColors.surface(isDark),
                              ),
                              const SizedBox(height: 10),
                            ],
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Progress',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.mutedText(isDark),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${p.progress}%',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.primaryText(isDark),
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: AppTheme.tabularFeatures,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            SegmentedProgressBar(
                              progress: p.progress,
                              height: 6,
                            ),
                            const SizedBox(height: 10),
                            TimelineGanttTrack(
                              leftFraction: leftFraction,
                              widthFraction: widthFraction,
                              progressFraction: p.progress / 100.0,
                              todayFraction: todayFraction,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${DemoConstants.formatDate(p.startDate)} → ${DemoConstants.formatDate(p.dueDate)} · ${pTasks.length} tasks',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.mutedText(isDark),
                                fontFeatures: AppTheme.tabularFeatures,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 20),
                const AppSectionHeader(
                  title: 'Chronological Task Windows',
                  subtitle: 'Connected milestone flow · Tap any item to inspect',
                ),
                if (tasks.isEmpty)
                  const AppCard(
                    child: AppEmptyState(
                      icon: Icons.schedule_outlined,
                      title: 'No visible tasks',
                      message:
                          'Create tasks to see their scheduled windows here.',
                    ),
                  )
                else
                  ResearchStreamTimeline(
                    tasks: tasks,
                    projectsById: appState.listState.projectsById,
                    listsById: appState.listState.listsById,
                    usersById: appState.userState.usersById,
                    showDateOnRail: true,
                    onTaskTap: (t) => Navigator.of(context).pushNamed(
                      RouteNames.taskDetail,
                      arguments: t.id,
                    ),
                    onToggleTaskDone: (t) {
                      final nextStatus = t.status == TaskStatus.done
                          ? TaskStatus.todo
                          : TaskStatus.done;
                      appState.taskState.updateTaskStatus(
                        t.id,
                        nextStatus,
                        actorId: currentUser.id,
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
