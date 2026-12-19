import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/editorial_hero_widgets.dart';
import '../../core/widgets/reference_cards.dart';
import '../../core/widgets/research_flow_widgets.dart';
import '../../data/models/app_user.dart';
import '../../data/models/project.dart';
import '../../data/models/task.dart';
import '../../data/models/task_priority.dart';
import '../../data/models/task_status.dart';
import '../../state/app_state.dart';
import '../tasks/widgets/task_tile.dart';
import 'widgets/demo_role_banner.dart';

enum _HomeBentoFilter {
  all('All'),
  today('Today Task'),
  upcoming('Upcoming Task'),
  overdue('Overdue'),
  reviews('Reviews');

  const _HomeBentoFilter(this.label);
  final String label;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onViewTasksTap,
    this.onViewListsProjectsTap,
    this.onQuickCreateTap,
  });

  final VoidCallback? onViewTasksTap;
  final VoidCallback? onViewListsProjectsTap;
  final VoidCallback? onQuickCreateTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime? _selectedDate;
  _HomeBentoFilter _bentoFilter = _HomeBentoFilter.all;
  bool _bannerDismissed = false;

  static const List<String> _shortWeekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<EditorialDayOption> _buildWeekDays(DateTime today, List<Task> tasks) {
    return List.generate(7, (i) {
      final d = today.add(Duration(days: i - 1));
      final hasTasks = tasks.any((t) => _sameDay(t.dueDate, d));
      return EditorialDayOption(
        date: d,
        dayNumber: d.day.toString().padLeft(2, '0'),
        weekdayShort: _shortWeekdays[d.weekday - 1],
        hasTasks: hasTasks,
      );
    });
  }

  Task? _pickCurrentFocusTask(List<Task> visibleTasks, DateTime today) {
    final active =
        visibleTasks.where((t) => t.status != TaskStatus.done).toList();
    if (active.isEmpty) return null;

    int score(Task t) {
      var s = 0;
      if (t.status == TaskStatus.inProgress) s += 40;
      if (t.isOverdue(today)) s += 30;
      if (t.isDueToday(today)) s += 25;
      if (t.status == TaskStatus.blocked) s += 15;
      switch (t.priority) {
        case TaskPriority.urgent:
          s += 20;
        case TaskPriority.high:
          s += 14;
        case TaskPriority.medium:
          s += 8;
        case TaskPriority.low:
          s += 2;
      }
      return s;
    }

    active.sort((a, b) {
      final diff = score(b).compareTo(score(a));
      if (diff != 0) return diff;
      return a.dueDate.compareTo(b.dueDate);
    });
    return active.first;
  }

  List<AppUser> _projectMembers(Project p, Map<String, AppUser> usersById) {
    final out = <AppUser>[];
    final seen = <String>{};
    for (final m in p.members) {
      final u = usersById[m.userId];
      if (u != null && seen.add(u.id)) out.add(u);
    }
    if (out.isEmpty) {
      final owner = usersById[p.ownerId];
      if (owner != null) out.add(owner);
    }
    return out;
  }

  String _taskFooterLabel(AppState appState, Task task) {
    final list = appState.listState.listsById[task.listId];
    if (list != null && list.name.trim().isNotEmpty) return list.name;
    if (task.projectId != null) {
      final proj = appState.listState.projectsById[task.projectId];
      if (proj != null && proj.name.trim().isNotEmpty) return proj.name;
    }
    final cat = appState.listState.categoriesById[task.categoryId];
    if (cat != null && cat.name.trim().isNotEmpty) return cat.name;
    return DemoConstants.formatDate(task.dueDate);
  }

  Widget _buildTwoColumnBento(List<Widget> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 12));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: items[i]),
            const SizedBox(width: 12),
            Expanded(
              child: i + 1 < items.length
                  ? items[i + 1]
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final today = DemoConstants.demoReferenceToday;
    final currentUser = appState.userState.currentUser;
    final visibleTasks = appState.visibleTasks;
    final visibleProjects = appState.visibleProjects;

    final todaysDueTasks = visibleTasks
        .where((t) => t.isDueToday(today) && t.status != TaskStatus.done)
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    final upcomingTasks = visibleTasks
        .where(
          (t) =>
              t.status != TaskStatus.done &&
              !t.isDueToday(today) &&
              !t.isOverdue(today),
        )
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    final todaysTasks = visibleTasks
        .where(
          (t) => _selectedDate != null
              ? _sameDay(t.dueDate, _selectedDate!)
              : (t.isDueToday(today) && t.status != TaskStatus.done),
        )
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    final activeTasksCount =
        visibleTasks.where((t) => t.status != TaskStatus.done).length;
    final headerCount =
        todaysDueTasks.isNotEmpty ? todaysDueTasks.length : activeTasksCount;

    final overdueTasks =
        visibleTasks.where((t) => t.isOverdue(today)).toList();
    final blockedTasks = visibleTasks
        .where((t) => t.status == TaskStatus.blocked)
        .toList();
    final reviewsAwaiting = visibleTasks
        .where(
          (t) =>
              t.reviewDecision == ReviewDecision.pending &&
              (t.reviewerIds.contains(currentUser.id) ||
                  t.status == TaskStatus.inReview),
        )
        .toList();

    final doneCount =
        visibleTasks.where((t) => t.status == TaskStatus.done).length;
    final overdueOrBlockedCount = visibleTasks
        .where((t) => t.isOverdue(today) || t.status == TaskStatus.blocked)
        .length;
    final reviewOrDueCount = visibleTasks
        .where(
          (t) =>
              t.status != TaskStatus.done &&
              !t.isOverdue(today) &&
              t.status != TaskStatus.blocked &&
              (t.status == TaskStatus.inReview || t.isDueToday(today)),
        )
        .length;
    final activeSteadyCount = (visibleTasks.length -
            doneCount -
            overdueOrBlockedCount -
            reviewOrDueCount)
        .clamp(0, visibleTasks.length);

    final completionPct = visibleTasks.isEmpty
        ? 0
        : ((doneCount / visibleTasks.length) * 100).round();

    final focusTask = _pickCurrentFocusTask(visibleTasks, today);

    final streamTasks = todaysTasks.isNotEmpty
        ? todaysTasks
        : (visibleTasks.where((t) => t.status != TaskStatus.done).toList()
              ..sort((a, b) => a.dueDate.compareTo(b.dueDate)))
            .take(4)
            .toList();

    final allMembers = appState.userState.users;
    final dayCollaborators = <AppUser>[];
    final seenIds = <String>{};
    for (final t in streamTasks) {
      for (final uid in [...t.assigneeIds, ...t.collaboratorIds]) {
        final u = appState.userState.usersById[uid];
        if (u != null && seenIds.add(u.id)) {
          dayCollaborators.add(u);
        }
      }
    }
    if (dayCollaborators.isEmpty) {
      dayCollaborators.addAll(allMembers.take(5));
    }

    final accent = AppColors.accent(isDark);
    final unread = appState.notificationState.unreadCount;

    final List<Task> filteredBentoTasks;
    switch (_bentoFilter) {
      case _HomeBentoFilter.all:
        filteredBentoTasks = visibleTasks
            .where((t) => t.status != TaskStatus.done)
            .take(4)
            .toList();
      case _HomeBentoFilter.today:
        filteredBentoTasks = todaysDueTasks;
      case _HomeBentoFilter.upcoming:
        filteredBentoTasks = upcomingTasks;
      case _HomeBentoFilter.overdue:
        filteredBentoTasks = overdueTasks;
      case _HomeBentoFilter.reviews:
        filteredBentoTasks = reviewsAwaiting;
    }

    final filterItems = [
      (
        _HomeBentoFilter.all,
        visibleProjects.length + activeTasksCount,
      ),
      (
        _HomeBentoFilter.today,
        todaysDueTasks.length,
      ),
      (
        _HomeBentoFilter.upcoming,
        upcomingTasks.length,
      ),
      (
        _HomeBentoFilter.overdue,
        overdueTasks.length,
      ),
      (
        _HomeBentoFilter.reviews,
        reviewsAwaiting.length,
      ),
    ];

    final quickDestinations = [
      (
        'Search',
        Icons.search_rounded,
        () => Navigator.of(context).pushNamed(RouteNames.search),
      ),
      (
        'Tasks',
        Icons.checklist_rounded,
        widget.onViewTasksTap ??
            () => Navigator.of(context).pushNamed(RouteNames.myTasks),
      ),
      (
        'Schedule',
        Icons.calendar_month_outlined,
        () => Navigator.of(context).pushNamed(RouteNames.calendar),
      ),
      (
        'Projects',
        Icons.workspaces_outline,
        widget.onViewListsProjectsTap ??
            () => Navigator.of(context).pushNamed(RouteNames.projects),
      ),
      (
        'Insights',
        Icons.bar_chart_rounded,
        () => Navigator.of(context).pushNamed(RouteNames.reports),
      ),
      (
        'Team',
        Icons.groups_outlined,
        () => Navigator.of(context).pushNamed(RouteNames.team),
      ),
    ];

    final headlineTitle = visibleProjects.isNotEmpty
        ? '${visibleProjects.length} ${visibleProjects.length == 1 ? 'Project' : 'Projects'}'
        : '$activeTasksCount ${activeTasksCount == 1 ? 'Task' : 'Tasks'}';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 820;

                    final bentoCards = <Widget>[
                      if (_bentoFilter == _HomeBentoFilter.all)
                        ...visibleProjects.take(isWide ? 4 : 2).map(
                              (p) => CompactProjectProgressCard(
                                project: p,
                                members: _projectMembers(
                                  p,
                                  appState.userState.usersById,
                                ),
                                compact: true,
                                onTap: () => Navigator.of(context).pushNamed(
                                  RouteNames.projectDetail,
                                  arguments: p.id,
                                ),
                              ),
                            ),
                      ...filteredBentoTasks.take(isWide ? 4 : 2).map(
                            (t) => CompactMeetingTaskCard(
                              task: t,
                              footerLabel: _taskFooterLabel(appState, t),
                              onTap: () => Navigator.of(context).pushNamed(
                                RouteNames.taskDetail,
                                arguments: t.id,
                              ),
                            ),
                          ),
                    ];

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Reference Screen 1 Top Header
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: () =>
                                        Navigator.of(context).pushNamed(
                                      RouteNames.profile,
                                      arguments: currentUser.id,
                                    ),
                                    child: Text(
                                      'Hello ${currentUser.displayName}',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: AppColors.mutedText(isDark),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'You Have',
                                    style:
                                        theme.textTheme.titleLarge?.copyWith(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: -0.4,
                                      color: AppColors.primaryText(isDark),
                                      height: 1.15,
                                    ),
                                  ),
                                  Text(
                                    headlineTitle,
                                    style:
                                        theme.textTheme.displaySmall?.copyWith(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -1.0,
                                      color: AppColors.primaryText(isDark),
                                      height: 1.12,
                                      fontFeatures: AppTheme.tabularFeatures,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircularIconBadgeButton(
                                    tooltip: 'Create new',
                                    icon: Icons.add_rounded,
                                    onTap: widget.onQuickCreateTap ??
                                        () => Navigator.of(context)
                                            .pushNamed(RouteNames.taskEdit),
                                  ),
                                  const SizedBox(width: 8),
                                  CircularIconBadgeButton(
                                    tooltip: 'Notifications',
                                    icon: Icons.notifications_none_rounded,
                                    showDot: unread > 0,
                                    onTap: () => Navigator.of(context)
                                        .pushNamed(RouteNames.notifications),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Overlapping Team Stack + "Add Members" button
                        Row(
                          children: [
                            Expanded(
                              child: allMembers.isNotEmpty
                                  ? UserAvatarStack(
                                      users: allMembers,
                                      maxVisible: 4,
                                      radius: 17,
                                      backgroundColor:
                                          AppColors.canvas(isDark),
                                    )
                                  : Text(
                                      'No team members yet',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: AppColors.mutedText(isDark),
                                      ),
                                    ),
                            ),
                            InkWell(
                              borderRadius: BorderRadius.circular(99),
                              onTap: () => Navigator.of(context)
                                  .pushNamed(RouteNames.team),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Add Members',
                                      style:
                                          theme.textTheme.labelLarge?.copyWith(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryText(isDark),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        color: AppColors.surface(isDark),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.border(isDark),
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.add_rounded,
                                        size: 17,
                                        color: AppColors.primaryText(isDark),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (!_bannerDismissed) ...[
                          const SizedBox(height: 14),
                          AnnouncementPillBanner(
                            message:
                                'You have $headerCount ${headerCount == 1 ? 'task' : 'tasks'} today',
                            onTap: widget.onViewTasksTap ??
                                () => Navigator.of(context)
                                    .pushNamed(RouteNames.myTasks),
                            onDismiss: () =>
                                setState(() => _bannerDismissed = true),
                          ),
                        ],
                        const SizedBox(height: 18),

                        // Horizontal Filter Pills with Counts
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (var i = 0; i < filterItems.length; i++) ...[
                                if (i > 0) const SizedBox(width: 8),
                                FilterCountPill(
                                  label: filterItems[i].$1.label,
                                  count: filterItems[i].$2,
                                  selected: _bentoFilter == filterItems[i].$1,
                                  onTap: () => setState(
                                    () => _bentoFilter = filterItems[i].$1,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // 2-Column Bento Cards Grid (Screen 1 Exact Match)
                        if (bentoCards.isEmpty)
                          AppCard(
                            showShadow: true,
                            child: AppEmptyState(
                              icon: Icons.check_circle_outline_rounded,
                              title: 'No items in ${_bentoFilter.label}',
                              message:
                                  'Create a new research task or switch filters above.',
                              action: FilledButton.icon(
                                onPressed: () => Navigator.of(context)
                                    .pushNamed(RouteNames.taskEdit),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('Create Task'),
                              ),
                            ),
                          )
                        else
                          _buildTwoColumnBento(bentoCards),

                        const SizedBox(height: 20),
                        const DemoRoleBanner(),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: quickDestinations.map((dest) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ActionChip(
                                  avatar: Icon(
                                    dest.$2,
                                    size: 16,
                                    color: accent,
                                  ),
                                  label: Text(dest.$1),
                                  onPressed: dest.$3,
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 22),
                        AppSectionHeader(
                          title: _selectedDate == null
                              ? 'Ongoing Task'
                              : 'Tasks on ${DemoConstants.formatDate(_selectedDate!)}',
                          seeAllLabel: 'See All',
                          onSeeAllTap: widget.onViewTasksTap ??
                              () => Navigator.of(context)
                                  .pushNamed(RouteNames.myTasks),
                        ),
                        if (streamTasks.isEmpty)
                          AppCard(
                            showShadow: true,
                            child: AppEmptyState(
                              icon: Icons.check_circle_outline_rounded,
                              title: 'Nothing due on this day',
                              message:
                                  'Create a new research task or select another day below.',
                              action: FilledButton.icon(
                                onPressed: () => Navigator.of(context)
                                    .pushNamed(RouteNames.taskEdit),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('Create Task'),
                              ),
                            ),
                          )
                        else
                          ResearchStreamTimeline(
                            tasks: streamTasks,
                            projectsById: appState.listState.projectsById,
                            listsById: appState.listState.listsById,
                            usersById: appState.userState.usersById,
                            showDateOnRail: todaysDueTasks.isEmpty,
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

                        const SizedBox(height: 20),
                        TealCalendarHeaderCard(
                          headerTitle: _selectedDate == null
                              ? 'This Week'
                              : DemoConstants.formatDate(_selectedDate!),
                          subtitle: '${todaysTasks.length} tasks scheduled',
                          days: _buildWeekDays(today, visibleTasks),
                          selectedDate: _selectedDate,
                          showAllDayOption: true,
                          onSelectDate: (d) =>
                              setState(() => _selectedDate = d),
                          extraChild: dayCollaborators.isEmpty
                              ? null
                              : Row(
                                  children: [
                                    Text(
                                      'Active team',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: AppColors.mutedText(isDark),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: UserAvatarStack(
                                        users: dayCollaborators,
                                        maxVisible: 4,
                                        radius: 12.5,
                                        backgroundColor:
                                            AppColors.surface(isDark),
                                      ),
                                    ),
                                    TextButton.icon(
                                      onPressed: () => Navigator.of(context)
                                          .pushNamed(RouteNames.calendar),
                                      icon: const Icon(
                                        Icons.calendar_month_outlined,
                                        size: 16,
                                      ),
                                      label: const Text('Schedule'),
                                    ),
                                  ],
                                ),
                        ),
                        const SizedBox(height: 18),
                        TealProgressHeroCard(
                          headline: completionPct >= 75
                              ? 'Track Daily Research Milestones'
                              : '$doneCount of ${visibleTasks.length} research tasks complete',
                          subtitle:
                              '${todaysTasks.length} scheduled · ${overdueTasks.length} overdue · ${reviewsAwaiting.length} reviews · ${blockedTasks.length} blocked',
                          buttonLabel: 'Create New Task',
                          onButtonTap: () => Navigator.of(context)
                              .pushNamed(RouteNames.taskEdit),
                          progressPercent: completionPct,
                        ),
                        if (visibleTasks.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          AppCard(
                            showShadow: true,
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Workload Breakdown',
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${visibleTasks.length} total',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: AppColors.mutedText(isDark),
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: AppTheme.tabularFeatures,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                WorkloadGauge(
                                  doneCount: doneCount,
                                  activeCount: activeSteadyCount,
                                  reviewCount: reviewOrDueCount,
                                  overdueCount: overdueOrBlockedCount,
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (focusTask != null) ...[
                          const SizedBox(height: 18),
                          CurrentFocusCard(
                            task: focusTask,
                            project: focusTask.projectId != null
                                ? appState.listState
                                    .projectsById[focusTask.projectId]
                                : null,
                            workList:
                                appState.listState.listsById[focusTask.listId],
                            onOpenTask: () => Navigator.of(context).pushNamed(
                              RouteNames.taskDetail,
                              arguments: focusTask.id,
                            ),
                            onMarkDone: () =>
                                appState.taskState.updateTaskStatus(
                              focusTask.id,
                              TaskStatus.done,
                              actorId: currentUser.id,
                            ),
                          ),
                        ],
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
                                  '${appState.userState.users.length} active members · $doneCount of ${visibleTasks.length} visible tasks completed · ${appState.visibleLists.length} accessible lists',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.mutedText(isDark),
                                    fontFeatures: AppTheme.tabularFeatures,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: () => Navigator.of(context)
                                          .pushNamed(RouteNames.reports),
                                      icon: const Icon(
                                        Icons.bar_chart_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Group Reports'),
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: () => Navigator.of(context)
                                          .pushNamed(RouteNames.team),
                                      icon: const Icon(
                                        Icons.groups_outlined,
                                        size: 18,
                                      ),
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
                                  title:
                                      'Overdue Tasks (${overdueTasks.length})',
                                  emptyText:
                                      'All caught up — no overdue tasks.',
                                  tasks: overdueTasks,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildTaskSection(
                                  context,
                                  title:
                                      'Reviews Awaiting (${reviewsAwaiting.length})',
                                  emptyText:
                                      'No reviews awaiting your action.',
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
                          const SizedBox(height: 20),
                          _buildTaskSection(
                            context,
                            title:
                                'Reviews Awaiting Action (${reviewsAwaiting.length})',
                            emptyText: 'No reviews awaiting your action.',
                            tasks: reviewsAwaiting,
                          ),
                        ],
                        const SizedBox(height: 20),
                        const AppSectionHeader(title: 'Recent Activity'),
                        AppCard(
                          showShadow: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: appState.taskState.recentActivity.isEmpty
                              ? const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  child: Text(
                                    'No recent comments or task activity yet.',
                                  ),
                                )
                              : Column(
                                  children: [
                                    for (var i = 0;
                                        i <
                                            appState.taskState.recentActivity
                                                .take(4)
                                                .length;
                                        i++) ...[
                                      if (i > 0)
                                        Divider(
                                          height: 1,
                                          color: AppColors.border(isDark),
                                        ),
                                      Builder(
                                        builder: (context) {
                                          final c = appState
                                              .taskState.recentActivity[i];
                                          final author = appState
                                              .userState.usersById[c.authorId];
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
                                            onTap: () => Navigator.of(context)
                                                .pushNamed(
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
                  },
                ),
              ),
            ),
          ),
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
