import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/constants/member_colors.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/dashboard_widgets.dart';
import '../../core/widgets/weekly_calendar_card.dart';
import '../../data/models/task.dart';
import '../../data/models/task_status.dart';
import '../../state/app_state.dart';
import '../tasks/widgets/task_tile.dart';
import 'widgets/demo_role_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onViewTasksTap,
    this.onViewListsProjectsTap,
    this.onAddTaskTap,
  });

  final VoidCallback? onViewTasksTap;
  final VoidCallback? onViewListsProjectsTap;
  final VoidCallback? onAddTaskTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _selectedDate;
  bool _initializedDate = false;

  @override
  void initState() {
    super.initState();
    final today = DemoConstants.demoReferenceToday;
    _selectedDate = DateTime(today.year, today.month, today.day);
    _initializedDate = true;
  }

  @override
  Widget build(BuildContext context) {
    if (!_initializedDate) {
      final today = DemoConstants.demoReferenceToday;
      _selectedDate = DateTime(today.year, today.month, today.day);
      _initializedDate = true;
    }

    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final today = DemoConstants.demoReferenceToday;
    final currentUser = appState.userState.currentUser;
    final visibleTasks = appState.visibleTasks;
    final teamMembers = appState.userState.users;

    final totalCount = visibleTasks.length;
    final doneCount =
        visibleTasks.where((t) => t.status == TaskStatus.done).length;
    final inProgressCount =
        visibleTasks.where((t) => t.status == TaskStatus.inProgress).length;
    final remainingCount =
        (totalCount - doneCount - inProgressCount).clamp(0, totalCount);
    final completionPct =
        totalCount == 0 ? 0 : ((doneCount / totalCount) * 100).round();

    final overdueTasks =
        visibleTasks.where((t) => t.isOverdue(today)).toList();
    final reviewsAwaiting = visibleTasks
        .where(
          (t) =>
              t.reviewDecision == ReviewDecision.pending &&
              (t.reviewerIds.contains(currentUser.id) ||
                  t.status == TaskStatus.inReview),
        )
        .toList();

    final todaysTasks = visibleTasks
        .where(
          (t) =>
              t.dueDate.year == _selectedDate.year &&
              t.dueDate.month == _selectedDate.month &&
              t.dueDate.day == _selectedDate.day,
        )
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    final activityListTasks = todaysTasks.isNotEmpty
        ? todaysTasks
        : (List<Task>.from(visibleTasks)
              ..sort((a, b) {
                final aActive = a.status == TaskStatus.inProgress ? 0 : 1;
                final bActive = b.status == TaskStatus.inProgress ? 0 : 1;
                if (aActive != bActive) return aActive.compareTo(bActive);
                return a.dueDate.compareTo(b.dueDate);
              }));

    final focusTaskTitle = activityListTasks.isNotEmpty
        ? 'On Going · ${activityListTasks.first.title}'
        : 'Ready to start a focus session';

    final accent = AppColors.accent(isDark);
    final primaryInk = AppColors.primaryText(isDark);
    final muted = AppColors.mutedText(isDark);
    final unread = appState.notificationState.unreadCount;

    void openAddTask() {
      if (widget.onAddTaskTap != null) {
        widget.onAddTaskTap!();
      } else {
        Navigator.of(context).pushNamed(RouteNames.taskEdit);
      }
    }

    void toggleTaskDone(Task t) {
      final next =
          t.status == TaskStatus.done ? TaskStatus.todo : TaskStatus.done;
      appState.taskState.updateTaskStatus(
        t.id,
        next,
        actorId: currentUser.id,
      );
    }

    Widget buildMobileTopHeader() {
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                Icons.workspaces_rounded,
                size: 18,
                color: AppColors.onAccent(isDark),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dashboard',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 19,
                      color: primaryInk,
                      height: 1.15,
                    ),
                  ),
                  Text(
                    currentUser.displayName,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: muted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Schedule',
              visualDensity: VisualDensity.compact,
              onPressed: () =>
                  Navigator.of(context).pushNamed(RouteNames.calendar),
              icon: Icon(
                Icons.calendar_month_outlined,
                size: 20,
                color: primaryInk,
              ),
            ),
            IconButton(
              tooltip: 'Notifications',
              visualDensity: VisualDensity.compact,
              onPressed: () =>
                  Navigator.of(context).pushNamed(RouteNames.notifications),
              icon: Badge(
                isLabelVisible: unread > 0,
                smallSize: 7,
                backgroundColor: AppColors.emeraldGreenLight,
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 21,
                  color: primaryInk,
                ),
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () => Navigator.of(context).pushNamed(
                RouteNames.profile,
                arguments: currentUser.id,
              ),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: MemberColors.colorForUserId(
                  currentUser.id,
                  isDark: isDark,
                ),
                foregroundColor: Colors.white,
                child: Text(
                  currentUser.initials,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget buildBelowFoldDetails(bool isWide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 18),
          const DemoRoleBanner(),
          if (currentUser.academicRank.isSeniorRole) ...[
            const SizedBox(height: 16),
            AppCard(
              showShadow: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Group Overview',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${teamMembers.length} active members · $doneCount of $totalCount visible tasks completed · ${appState.visibleLists.length} accessible lists',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: muted,
                      fontFeatures: AppTheme.tabularFeatures,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () =>
                            Navigator.of(context).pushNamed(RouteNames.reports),
                        icon: const Icon(Icons.bar_chart_rounded, size: 17),
                        label: const Text('Group Reports'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            Navigator.of(context).pushNamed(RouteNames.team),
                        icon: const Icon(Icons.groups_outlined, size: 17),
                        label: const Text('Team Hierarchy'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildTaskSection(
                    context,
                    title: 'Overdue Tasks (${overdueTasks.length})',
                    emptyText: 'All caught up — no overdue tasks.',
                    tasks: overdueTasks,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTaskSection(
                    context,
                    title: 'Reviews Awaiting (${reviewsAwaiting.length})',
                    emptyText: 'No reviews awaiting your action.',
                    tasks: reviewsAwaiting,
                  ),
                ),
              ],
            )
          else ...[
            _buildTaskSection(
              context,
              title: 'Overdue Tasks (${overdueTasks.length})',
              emptyText: 'All caught up — no overdue tasks.',
              tasks: overdueTasks,
            ),
            const SizedBox(height: 18),
            _buildTaskSection(
              context,
              title: 'Reviews Awaiting Action (${reviewsAwaiting.length})',
              emptyText: 'No reviews awaiting your action.',
              tasks: reviewsAwaiting,
            ),
          ],
          const SizedBox(height: 20),
          const AppSectionHeader(title: 'Recent Activity'),
          AppCard(
            showShadow: false,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: appState.taskState.recentActivity.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('No recent comments or task activity yet.'),
                  )
                : Column(
                    children: [
                      for (var i = 0;
                          i < appState.taskState.recentActivity.take(4).length;
                          i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1,
                            color: AppColors.border(isDark),
                          ),
                        Builder(
                          builder: (context) {
                            final c = appState.taskState.recentActivity[i];
                            final author =
                                appState.userState.usersById[c.authorId];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              leading: CircleAvatar(
                                radius: 16,
                                backgroundColor: MemberColors.colorForUserId(
                                  c.authorId,
                                  isDark: isDark,
                                ),
                                foregroundColor: Colors.white,
                                child: Text(
                                  author?.initials ?? 'U',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              title: Text(
                                c.text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                '${author?.displayName ?? c.authorId} · ${DemoConstants.formatDateTime(c.createdAt)}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () => Navigator.of(context).pushNamed(
                                RouteNames.taskDetail,
                                arguments: c.taskId,
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 760;
            final isTopRowSplit = constraints.maxWidth >= 920;
            final isBottomRowTriple = constraints.maxWidth >= 1000;

            final timelineCard = ProjectsTimelineCard(
              tasks: visibleTasks,
              usersById: appState.userState.usersById,
              teamMembers: teamMembers,
              referenceToday: today,
              selectedDate: _selectedDate,
              onSelectDate: (d) => setState(() => _selectedDate = d),
              onAddTask: openAddTask,
              onOpenTask: (t) => Navigator.of(context).pushNamed(
                RouteNames.taskDetail,
                arguments: t.id,
              ),
              onOpenAllTasks: widget.onViewTasksTap ??
                  () => Navigator.of(context).pushNamed(RouteNames.myTasks),
            );

            final taskStatusCard = TaskStatusCard(
              tasks: visibleTasks,
              onMoreTap: () =>
                  Navigator.of(context).pushNamed(RouteNames.reports),
            );

            final archCard = ProjectProgressArchCard(
              percentage: completionPct,
              doneCount: doneCount,
              inProgressCount: inProgressCount,
              remainingCount: remainingCount,
              onMoreTap: widget.onViewListsProjectsTap ??
                  () => Navigator.of(context).pushNamed(RouteNames.projects),
            );

            final activityCard = TodayActivityListCard(
              tasks: activityListTasks,
              onTaskTap: (t) => Navigator.of(context).pushNamed(
                RouteNames.taskDetail,
                arguments: t.id,
              ),
              onToggleDone: toggleTaskDone,
              onMoreTap: widget.onViewTasksTap ??
                  () => Navigator.of(context).pushNamed(RouteNames.myTasks),
            );

            final insightsAndTimerColumn = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TeamInsightsCard(
                  tasks: visibleTasks,
                  members: teamMembers,
                  onTap: () =>
                      Navigator.of(context).pushNamed(RouteNames.team),
                ),
                const SizedBox(height: 16),
                TimeTrackerCard(focusTaskTitle: focusTaskTitle),
              ],
            );

            final isTinyPhone = constraints.maxWidth < 360;
            final horizPad = isTinyPhone ? 12.0 : (isCompact ? 16.0 : 22.0);
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizPad,
                isCompact ? 14 : 20,
                horizPad,
                isCompact ? 96 : 28,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1320),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isCompact) buildMobileTopHeader(),
                      // Row 1: Projects Timeline + Task Status
                      if (isTopRowSplit)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 19, child: timelineCard),
                            const SizedBox(width: 16),
                            Expanded(flex: 9, child: taskStatusCard),
                          ],
                        )
                      else ...[
                        timelineCard,
                        const SizedBox(height: 16),
                        taskStatusCard,
                      ],
                      const SizedBox(height: 16),
                      // Row 2: Project Progress + Today's Activity List + (Team Insights + Time Tracker)
                      if (isBottomRowTriple)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 10, child: archCard),
                            const SizedBox(width: 16),
                            Expanded(flex: 12, child: activityCard),
                            const SizedBox(width: 16),
                            Expanded(flex: 10, child: insightsAndTimerColumn),
                          ],
                        )
                      else ...[
                        archCard,
                        const SizedBox(height: 16),
                        activityCard,
                        const SizedBox(height: 16),
                        insightsAndTimerColumn,
                      ],
                      const SizedBox(height: 16),
                      WeeklyCalendarCard(
                        tasks: visibleTasks,
                        usersById: appState.userState.usersById,
                        teamMembers: teamMembers,
                        selectedDate: _selectedDate,
                        initialWeekAnchor: today,
                        onSelectDate: (d) {
                          if (d != null) {
                            setState(() => _selectedDate = d);
                          }
                        },
                        onOpenTask: (t) => Navigator.of(context).pushNamed(
                          RouteNames.taskDetail,
                          arguments: t.id,
                        ),
                        onToggleTaskDone: toggleTaskDone,
                      ),
                      buildBelowFoldDetails(constraints.maxWidth >= 820),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTaskSection(
    BuildContext context, {
    required String title,
    required String emptyText,
    required List<Task> tasks,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: title),
        if (tasks.isEmpty)
          AppCard(child: Text(emptyText))
        else
          ...List.generate(
            tasks.length,
            (i) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TaskTile(
                task: tasks[i],
                usePeachTone: i.isOdd,
              ),
            ),
          ),
      ],
    );
  }
}
