import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/editorial_hero_widgets.dart';
import '../../core/widgets/research_flow_widgets.dart';
import '../../data/models/task.dart';
import '../../data/models/task_priority.dart';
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
  DateTime? _selectedDate;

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

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final today = DemoConstants.demoReferenceToday;
    final currentUser = appState.userState.currentUser;
    final visibleTasks = appState.visibleTasks;
    final visibleProjects = appState.visibleProjects;

    final todaysTasks = visibleTasks
        .where(
          (t) => _selectedDate != null
              ? _sameDay(t.dueDate, _selectedDate!)
              : (t.isDueToday(today) && t.status != TaskStatus.done),
        )
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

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

    final quickDestinations = [
      (
        'Tasks',
        Icons.checklist_rounded,
        widget.onViewTasksTap ??
            () => Navigator.of(context).pushNamed(RouteNames.myTasks),
      ),
      (
        'Calendar',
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

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EditorialTopBar(
                    leadingLine: "Let's become",
                    accentLine: 'more Productive',
                    subtitle:
                        '${currentUser.displayName} · ${appState.userState.groupDetails.groupName} · WTMG',
                    avatarInitials: currentUser.initials,
                    avatarColor: currentUser.avatarColor,
                    unreadCount: appState.notificationState.unreadCount,
                    onAvatarTap: () => Navigator.of(context).pushNamed(
                      RouteNames.profile,
                      arguments: currentUser.id,
                    ),
                    onSearchTap: () =>
                        Navigator.of(context).pushNamed(RouteNames.search),
                    onNotificationsTap: () => Navigator.of(context)
                        .pushNamed(RouteNames.notifications),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 820;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TealProgressHeroCard(
                              headline: completionPct >= 75
                                  ? 'Research Pulse: plan almost complete'
                                  : '$doneCount of ${visibleTasks.length} research tasks complete',
                              subtitle:
                                  '${todaysTasks.length} due today · ${overdueTasks.length} overdue · ${reviewsAwaiting.length} reviews · ${blockedTasks.length} blocked',
                              buttonLabel: 'Create New Task',
                              onButtonTap: () => Navigator.of(context)
                                  .pushNamed(RouteNames.taskEdit),
                              progressPercent: completionPct,
                            ),
                            const SizedBox(height: 12),
                            // Quick flow navigation strip to Calendar, Insights, Tasks, Projects, Team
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
                                        color: isDark
                                            ? AppColors.amberAccent
                                            : AppColors.tealDeep,
                                      ),
                                      label: Text(dest.$1),
                                      onPressed: dest.$3,
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const DemoRoleBanner(),
                            if (focusTask != null) ...[
                              const SizedBox(height: 16),
                              CurrentFocusCard(
                                task: focusTask,
                                project: focusTask.projectId != null
                                    ? appState.listState
                                        .projectsById[focusTask.projectId]
                                    : null,
                                workList: appState
                                    .listState.listsById[focusTask.listId],
                                onOpenTask: () =>
                                    Navigator.of(context).pushNamed(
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
                            if (visibleProjects.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              AppSectionHeader(
                                title: 'Project Momentum',
                                subtitle:
                                    'Active research currents & next bottlenecks',
                                trailing: TextButton(
                                  onPressed: widget.onViewListsProjectsTap ??
                                      () => Navigator.of(context)
                                          .pushNamed(RouteNames.projects),
                                  child: const Text('All projects'),
                                ),
                              ),
                              ProjectMomentumStrip(
                                projects: visibleProjects,
                                visibleTasks: visibleTasks,
                                onOpenProject: (project) =>
                                    Navigator.of(context).pushNamed(
                                  RouteNames.projectDetail,
                                  arguments: project.id,
                                ),
                              ),
                            ],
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
                              ctaLabel: 'Open Full Calendar',
                              onCtaTap: () => Navigator.of(context)
                                  .pushNamed(RouteNames.calendar),
                            ),
                            const SizedBox(height: 20),
                            AppSectionHeader(
                              title: _selectedDate == null
                                  ? "Today's Tasks"
                                  : 'Tasks on ${DemoConstants.formatDate(_selectedDate!)}',
                              subtitle:
                                  'Connected chronological research stream',
                              trailing: TextButton(
                                onPressed: widget.onViewTasksTap ??
                                    () => Navigator.of(context)
                                        .pushNamed(RouteNames.myTasks),
                                child: const Text('View all'),
                              ),
                            ),
                            if (streamTasks.isEmpty)
                              AppCard(
                                showShadow: true,
                                child: AppEmptyState(
                                  icon: Icons.check_circle_outline_rounded,
                                  title: 'Nothing due on this day',
                                  message:
                                      'Create a new research task or select another day above.',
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
                                showDateOnRail: todaysTasks.isEmpty,
                                onTaskTap: (t) =>
                                    Navigator.of(context).pushNamed(
                                  RouteNames.taskDetail,
                                  arguments: t.id,
                                ),
                              ),
                            if (currentUser.academicRank.isSeniorRole) ...[
                              const SizedBox(height: 20),
                              AppCard(
                                showShadow: true,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Group Overview',
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${appState.userState.users.length} active members · $doneCount of ${visibleTasks.length} visible tasks completed · ${appState.visibleLists.length} accessible lists',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        OutlinedButton.icon(
                                          onPressed: () =>
                                              Navigator.of(context)
                                                  .pushNamed(RouteNames.reports),
                                          icon: const Icon(
                                            Icons.bar_chart_rounded,
                                            size: 18,
                                          ),
                                          label: const Text('Group Reports'),
                                        ),
                                        OutlinedButton.icon(
                                          onPressed: () =>
                                              Navigator.of(context)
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
                                      padding: EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      child: Text(
                                        'No recent comments or task activity yet.',
                                      ),
                                    )
                                  : Column(
                                      children: [
                                        for (var i = 0;
                                            i <
                                                appState
                                                    .taskState.recentActivity
                                                    .take(4)
                                                    .length;
                                            i++) ...[
                                          if (i > 0)
                                            Divider(
                                              height: 1,
                                              color: theme
                                                  .colorScheme.outlineVariant,
                                            ),
                                          Builder(
                                            builder: (context) {
                                              final c = appState
                                                  .taskState.recentActivity[i];
                                              final author = appState
                                                  .userState
                                                  .usersById[c.authorId];
                                              return ListTile(
                                                contentPadding: EdgeInsets.zero,
                                                dense: true,
                                                leading: CircleAvatar(
                                                  radius: 17,
                                                  backgroundColor:
                                                      author?.avatarColor ??
                                                          AppColors.tealDeep,
                                                  foregroundColor: Colors.white,
                                                  child: Text(
                                                    author?.initials ?? 'U',
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                                title: Text(
                                                  c.text,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                subtitle: Text(
                                                  '${author?.displayName ?? c.authorId} · ${DemoConstants.formatDateTime(c.createdAt)}',
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                onTap: () =>
                                                    Navigator.of(context)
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
                ],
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
