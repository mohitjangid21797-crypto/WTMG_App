import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/dashboard_widgets.dart';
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
  });

  final VoidCallback? onViewTasksTap;
  final VoidCallback? onViewListsProjectsTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _selectedDate;
  late DateTime _focusedMonth;
  bool _initializedDates = false;

  static const _fullWeekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const _fullMonths = [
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

  @override
  void initState() {
    super.initState();
    final today = DemoConstants.demoReferenceToday;
    _selectedDate = DateTime(today.year, today.month, today.day);
    _focusedMonth = DateTime(today.year, today.month, 1);
    _initializedDates = true;
  }

  String _formatDatePill(DateTime d) =>
      '${d.day} ${_fullMonths[d.month - 1]} ${d.year}';

  String _formatUpcomingDate(DateTime d) =>
      '${_fullWeekdays[d.weekday - 1]}, ${d.day} ${_fullMonths[d.month - 1]}, ${d.year}';

  @override
  Widget build(BuildContext context) {
    if (!_initializedDates) {
      final today = DemoConstants.demoReferenceToday;
      _selectedDate = DateTime(today.year, today.month, today.day);
      _focusedMonth = DateTime(today.year, today.month, 1);
      _initializedDates = true;
    }

    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final today = DemoConstants.demoReferenceToday;
    final currentUser = appState.userState.currentUser;
    final visibleTasks = appState.visibleTasks;
    final visibleProjects = appState.visibleProjects;

    final totalCount = visibleTasks.length;
    final inProgressCount =
        visibleTasks.where((t) => t.status == TaskStatus.inProgress).length;
    final pendingCount = visibleTasks
        .where(
          (t) =>
              t.status == TaskStatus.todo ||
              t.status == TaskStatus.inReview ||
              t.status == TaskStatus.blocked,
        )
        .length;
    final completedCount =
        visibleTasks.where((t) => t.status == TaskStatus.done).length;

    final completionPct =
        totalCount == 0 ? 0 : ((completedCount / totalCount) * 100).round();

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

    final taskDates = <String>{
      for (final t in visibleTasks)
        '${t.dueDate.year}-${t.dueDate.month}-${t.dueDate.day}',
    };

    final selectedDayTasks = visibleTasks
        .where(
          (t) =>
              t.dueDate.year == _selectedDate.year &&
              t.dueDate.month == _selectedDate.month &&
              t.dueDate.day == _selectedDate.day,
        )
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    final upcomingTasks = selectedDayTasks.isNotEmpty
        ? selectedDayTasks
        : (visibleTasks.where((t) => t.status != TaskStatus.done).toList()
              ..sort((a, b) => a.dueDate.compareTo(b.dueDate)))
            .take(4)
            .toList();

    final accent = AppColors.accent(isDark);
    final primaryInk = AppColors.primaryText(isDark);
    final muted = AppColors.mutedText(isDark);
    final unread = appState.notificationState.unreadCount;

    final kpiItems = [
      DashboardKpiData(
        count: totalCount,
        label: 'Total Task',
        icon: Icons.task_alt_rounded,
        gradient: AppColors.kpiIndigoGradient,
        accentColor: AppColors.kpiIndigoEnd,
        onTap: widget.onViewTasksTap ??
            () => Navigator.of(context).pushNamed(RouteNames.myTasks),
      ),
      DashboardKpiData(
        count: inProgressCount,
        label: 'InProgress',
        icon: Icons.timelapse_rounded,
        gradient: AppColors.kpiTealGradient,
        accentColor: AppColors.kpiTealEnd,
        onTap: widget.onViewTasksTap ??
            () => Navigator.of(context).pushNamed(RouteNames.myTasks),
      ),
      DashboardKpiData(
        count: pendingCount,
        label: 'Pending',
        icon: Icons.alarm_rounded,
        gradient: AppColors.kpiCoralGradient,
        accentColor: AppColors.kpiCoralEnd,
        onTap: widget.onViewTasksTap ??
            () => Navigator.of(context).pushNamed(RouteNames.myTasks),
      ),
      DashboardKpiData(
        count: completedCount,
        label: 'completed',
        icon: Icons.verified_outlined,
        gradient: AppColors.kpiMintGradient,
        accentColor: AppColors.kpiMintEnd,
        onTap: widget.onViewTasksTap ??
            () => Navigator.of(context).pushNamed(RouteNames.myTasks),
      ),
    ];

    final workProgressProjects = visibleProjects.take(2).toList();

    Widget buildHeaderBar(bool isCompact) {
      final datePill = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurfaceSubtle : const Color(0xFFECEEF3),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border(isDark)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_today_outlined, size: 15, color: muted),
            const SizedBox(width: 7),
            Text(
              _formatDatePill(_selectedDate),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: primaryInk,
                fontFeatures: AppTheme.tabularFeatures,
              ),
            ),
          ],
        ),
      );

      final searchField = Material(
        color: AppColors.surface(isDark),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: () => Navigator.of(context).pushNamed(RouteNames.search),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark
                    ? AppColors.darkBorder
                    : AppColors.lightBorder.withAlpha(200),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, size: 18, color: muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Search',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: muted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      final bellButton = Tooltip(
        message: 'Notifications',
        child: InkWell(
          onTap: () =>
              Navigator.of(context).pushNamed(RouteNames.notifications),
          customBorder: const CircleBorder(),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.surface(isDark),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border(isDark)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.notifications_none_rounded,
                  size: 19,
                  color: primaryInk,
                ),
                if (unread > 0)
                  Positioned(
                    top: 8,
                    right: 9,
                    child: Container(
                      width: 7.5,
                      height: 7.5,
                      decoration: BoxDecoration(
                        color: AppColors.danger(isDark),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );

      if (isCompact) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dashboard',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: primaryInk,
                          letterSpacing: -0.4,
                        ),
                      ),
                      Text(
                        _formatDatePill(_selectedDate),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
                bellButton,
              ],
            ),
            const SizedBox(height: 12),
            searchField,
          ],
        );
      }

      return Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dashboard',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  color: primaryInk,
                  letterSpacing: -0.4,
                ),
              ),
              Text(
                _formatDatePill(_selectedDate),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: muted,
                ),
              ),
            ],
          ),
          const SizedBox(width: 24),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: searchField,
            ),
          ),
          const Spacer(),
          datePill,
          const SizedBox(width: 10),
          bellButton,
        ],
      );
    }

    Widget buildMainColumn(bool isSideBySideCharts) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashboardWelcomeCard(
            eyebrow: 'Welcome To',
            title: 'Your Task Management Area',
            summary:
                'Hello ${currentUser.displayName}. You have $totalCount visible tasks across ${visibleProjects.length} active projects with $completionPct% completed.',
            buttonLabel: 'Create New Task',
            onButtonTap: () =>
                Navigator.of(context).pushNamed(RouteNames.taskEdit),
          ),
          const SizedBox(height: 16),
          DashboardKpiRow(items: kpiItems),
          const SizedBox(height: 22),
          if (isSideBySideCharts)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: TotalWorkLineChartCard(
                    tasks: visibleTasks,
                    referenceToday: today,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 5,
                  child: TaskPercentageRingCard(
                    totalCount: totalCount,
                    runningCount: inProgressCount,
                    pendingCount: pendingCount,
                    onTap: widget.onViewTasksTap ??
                        () => Navigator.of(context)
                            .pushNamed(RouteNames.myTasks),
                  ),
                ),
              ],
            )
          else ...[
            TotalWorkLineChartCard(
              tasks: visibleTasks,
              referenceToday: today,
            ),
            const SizedBox(height: 18),
            TaskPercentageRingCard(
              totalCount: totalCount,
              runningCount: inProgressCount,
              pendingCount: pendingCount,
              onTap: widget.onViewTasksTap ??
                  () => Navigator.of(context).pushNamed(RouteNames.myTasks),
            ),
          ],
          const SizedBox(height: 22),
          if (isSideBySideCharts)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 7,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Work Progress',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: primaryInk,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: widget.onViewListsProjectsTap ??
                                () => Navigator.of(context)
                                    .pushNamed(RouteNames.projects),
                            child: const Text(
                              'See All',
                              style: TextStyle(fontSize: 11.5),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (workProgressProjects.isEmpty)
                        AppCard(
                          child: Text(
                            'No active projects yet. Create one from Projects.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: muted,
                            ),
                          ),
                        )
                      else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0;
                                i < workProgressProjects.length;
                                i++) ...[
                              Expanded(
                                child: WorkProgressCard(
                                  project: workProgressProjects[i],
                                  onTap: () => Navigator.of(context).pushNamed(
                                    RouteNames.projectDetail,
                                    arguments: workProgressProjects[i].id,
                                  ),
                                ),
                              ),
                              if (i < workProgressProjects.length - 1)
                                const SizedBox(width: 12),
                            ],
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 4,
                  child: WorkingStatusDonutCard(
                    percentage: completionPct,
                    subtitle: 'Tasks Complete',
                    onTap: () =>
                        Navigator.of(context).pushNamed(RouteNames.reports),
                  ),
                ),
              ],
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Work Progress',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: primaryInk,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: widget.onViewListsProjectsTap ??
                      () => Navigator.of(context)
                          .pushNamed(RouteNames.projects),
                  child: const Text('See All'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (workProgressProjects.isEmpty)
              AppCard(
                child: Text(
                  'No active projects yet.',
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              )
            else
              Column(
                children: [
                  for (var i = 0; i < workProgressProjects.length; i++) ...[
                    WorkProgressCard(
                      project: workProgressProjects[i],
                      onTap: () => Navigator.of(context).pushNamed(
                        RouteNames.projectDetail,
                        arguments: workProgressProjects[i].id,
                      ),
                    ),
                    if (i < workProgressProjects.length - 1)
                      const SizedBox(height: 12),
                  ],
                ],
              ),
            const SizedBox(height: 18),
            WorkingStatusDonutCard(
              percentage: completionPct,
              subtitle: 'Tasks Complete',
              onTap: () => Navigator.of(context).pushNamed(RouteNames.reports),
            ),
          ],
          const SizedBox(height: 18),
          const DemoRoleBanner(),
        ],
      );
    }

    Widget buildRightPanel() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashboardCalendarPanel(
            focusedMonth: _focusedMonth,
            selectedDate: _selectedDate,
            taskDates: taskDates,
            onPrevMonth: () => setState(() {
              _focusedMonth =
                  DateTime(_focusedMonth.year, _focusedMonth.month - 1, 1);
            }),
            onNextMonth: () => setState(() {
              _focusedMonth =
                  DateTime(_focusedMonth.year, _focusedMonth.month + 1, 1);
            }),
            onSelectDate: (d) => setState(() {
              _selectedDate = d;
              _focusedMonth = DateTime(d.year, d.month, 1);
            }),
          ),
          const SizedBox(height: 22),
          UpcomingScheduleRail(
            dateLabel: _formatUpcomingDate(_selectedDate),
            tasks: upcomingTasks,
            onTaskTap: (t) => Navigator.of(context).pushNamed(
              RouteNames.taskDetail,
              arguments: t.id,
            ),
            onMoreTap: () =>
                Navigator.of(context).pushNamed(RouteNames.calendar),
          ),
        ],
      );
    }

    Widget buildBelowFoldDetails(bool isWide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (currentUser.academicRank.isSeniorRole) ...[
            const SizedBox(height: 20),
            AppCard(
              showShadow: true,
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
                    '${appState.userState.users.length} active members · $completedCount of $totalCount visible tasks completed · ${appState.visibleLists.length} accessible lists',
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
                        icon: const Icon(Icons.bar_chart_rounded, size: 18),
                        label: const Text('Group Reports'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            Navigator.of(context).pushNamed(RouteNames.team),
                        icon: const Icon(Icons.groups_outlined, size: 18),
                        label: const Text('Team Hierarchy'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 22),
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
            showShadow: true,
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
                                radius: 17,
                                backgroundColor:
                                    author?.avatarColor ?? accent,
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
          builder: (context, outerConstraints) {
            final isCompact = outerConstraints.maxWidth < 680;
            final showSidePanel = outerConstraints.maxWidth >= 980;
            final sideBySideCharts = outerConstraints.maxWidth >= 700;

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isCompact ? 16 : 24,
                isCompact ? 14 : 20,
                isCompact ? 16 : 24,
                isCompact ? 96 : 28,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1320),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      buildHeaderBar(isCompact),
                      const SizedBox(height: 18),
                      if (showSidePanel)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: buildMainColumn(sideBySideCharts),
                            ),
                            const SizedBox(width: 22),
                            SizedBox(
                              width: 296,
                              child: buildRightPanel(),
                            ),
                          ],
                        )
                      else ...[
                        buildMainColumn(sideBySideCharts),
                        const SizedBox(height: 22),
                        buildRightPanel(),
                      ],
                      buildBelowFoldDetails(outerConstraints.maxWidth >= 820),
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
