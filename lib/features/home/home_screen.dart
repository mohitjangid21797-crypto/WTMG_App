import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/editorial_hero_widgets.dart';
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
        .toList();
    final overdueTasks =
        visibleTasks.where((t) => t.isOverdue(today)).toList();
    final upcomingTasks = visibleTasks
        .where(
          (t) =>
              !t.isOverdue(today) &&
              !t.isDueToday(today) &&
              t.status != TaskStatus.done,
        )
        .take(4)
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

    final primarySectionTitle = _selectedDate == null
        ? "Today's Schedule"
        : 'Schedule · ${DemoConstants.formatDate(_selectedDate!)}';

    final scheduleItems = todaysTasks.isNotEmpty
        ? todaysTasks
        : visibleTasks.take(3).toList();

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
                        'WTMG · ${DemoConstants.formatDate(_selectedDate ?? today)}',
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
                                  ? "Great, your plan is almost done!"
                                  : '$doneCount of ${visibleTasks.length} research tasks complete',
                              subtitle:
                                  '${todaysTasks.length} due today · ${overdueTasks.length} overdue · ${reviewsAwaiting.length} reviews',
                              buttonLabel: 'View Task',
                              onButtonTap: widget.onViewTasksTap ??
                                  () => Navigator.of(context)
                                      .pushNamed(RouteNames.myTasks),
                              progressPercent: completionPct,
                            ),
                            const SizedBox(height: 14),
                            const DemoRoleBanner(),
                            const SizedBox(height: 18),
                            AppSectionHeader(
                              title: primarySectionTitle,
                              trailing: TextButton(
                                onPressed: widget.onViewTasksTap ??
                                    () => Navigator.of(context)
                                        .pushNamed(RouteNames.myTasks),
                                child: const Text('See all'),
                              ),
                            ),
                            // 2-column Bento grid inspired by Screen 1
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: BentoScheduleCard(
                                      tone: BentoTone.white,
                                      icon: Icons.today_outlined,
                                      badgeText: '${todaysTasks.length}',
                                      title: scheduleItems.isNotEmpty
                                          ? scheduleItems[0].title
                                          : 'Due Today',
                                      subtitle: scheduleItems.isNotEmpty
                                          ? '${DemoConstants.formatDate(scheduleItems[0].dueDate)} · ${scheduleItems[0].dueTimeLabel}'
                                          : 'All caught up today',
                                      onTap: scheduleItems.isNotEmpty
                                          ? () => Navigator.of(context)
                                              .pushNamed(
                                                RouteNames.taskDetail,
                                                arguments: scheduleItems[0].id,
                                              )
                                          : () => Navigator.of(context)
                                              .pushNamed(RouteNames.taskEdit),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: BentoScheduleCard(
                                      tone: BentoTone.peach,
                                      icon: Icons.rate_review_outlined,
                                      badgeText: '${reviewsAwaiting.length}',
                                      title: scheduleItems.length > 1
                                          ? scheduleItems[1].title
                                          : 'Reviews Awaiting',
                                      subtitle: scheduleItems.length > 1
                                          ? '${DemoConstants.formatDate(scheduleItems[1].dueDate)} · ${scheduleItems[1].dueTimeLabel}'
                                          : '${reviewsAwaiting.length} pending reviews',
                                      onTap: scheduleItems.length > 1
                                          ? () => Navigator.of(context)
                                              .pushNamed(
                                                RouteNames.taskDetail,
                                                arguments: scheduleItems[1].id,
                                              )
                                          : widget.onViewTasksTap ??
                                              () => Navigator.of(context)
                                                  .pushNamed(RouteNames.myTasks),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: BentoScheduleCard(
                                      tone: BentoTone.peach,
                                      icon: overdueTasks.isEmpty
                                          ? Icons.verified_outlined
                                          : Icons.schedule_rounded,
                                      badgeText: '${overdueTasks.length}',
                                      title: overdueTasks.isEmpty
                                          ? 'On Track'
                                          : 'Overdue Tasks',
                                      subtitle: overdueTasks.isEmpty
                                          ? 'No overdue deadlines'
                                          : '${overdueTasks.length} need immediate attention',
                                      onTap: widget.onViewTasksTap ??
                                          () => Navigator.of(context)
                                              .pushNamed(RouteNames.myTasks),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: BentoScheduleCard(
                                      tone: BentoTone.teal,
                                      icon: Icons.workspaces_outline,
                                      title: 'Click to view more',
                                      subtitle:
                                          '+${visibleTasks.length} tasks · ${visibleProjects.length} projects',
                                      onTap: widget.onViewListsProjectsTap ??
                                          () => Navigator.of(context)
                                              .pushNamed(RouteNames.projects),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (currentUser.academicRank.isSeniorRole) ...[
                              const SizedBox(height: 18),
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
                              ctaLabel: 'Create New Task',
                              onCtaTap: () => Navigator.of(context)
                                  .pushNamed(RouteNames.taskEdit),
                            ),
                            const SizedBox(height: 18),
                            AppSectionHeader(
                              title: _selectedDate == null
                                  ? "Today's Tasks"
                                  : 'Tasks on ${DemoConstants.formatDate(_selectedDate!)}',
                              trailing: TextButton(
                                onPressed: widget.onViewTasksTap ??
                                    () => Navigator.of(context)
                                        .pushNamed(RouteNames.myTasks),
                                child: const Text('View all'),
                              ),
                            ),
                            if (todaysTasks.isEmpty)
                              AppCard(
                                showShadow: true,
                                child: AppEmptyState(
                                  icon: Icons.check_circle_outline_rounded,
                                  title: 'Nothing due on this day',
                                  message:
                                      'Tap Create New Task or select another day above.',
                                  action: FilledButton.icon(
                                    onPressed: () => Navigator.of(context)
                                        .pushNamed(RouteNames.taskEdit),
                                    icon: const Icon(Icons.add_rounded, size: 18),
                                    label: const Text('Create Task'),
                                  ),
                                ),
                              )
                            else
                              Column(
                                children: [
                                  for (var i = 0; i < todaysTasks.length; i++) ...[
                                    if (i == 1) const WarmTimeRule(),
                                    Padding(
                                      padding: EdgeInsets.only(
                                        bottom:
                                            i == todaysTasks.length - 1 ? 0 : 12,
                                      ),
                                      child: TaskTile(
                                        task: todaysTasks[i],
                                        usePeachTone: i.isEven,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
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
                            const SizedBox(height: 22),
                            _buildTaskSection(
                              context,
                              title: 'Upcoming Deadlines',
                              emptyText: 'No upcoming tasks scheduled.',
                              tasks: upcomingTasks,
                            ),
                            const SizedBox(height: 22),
                            AppSectionHeader(
                              title: 'Project Summaries',
                              trailing: TextButton(
                                onPressed: widget.onViewListsProjectsTap ??
                                    () => Navigator.of(context)
                                        .pushNamed(RouteNames.projects),
                                child: const Text('All projects'),
                              ),
                            ),
                            if (visibleProjects.isEmpty)
                              AppCard(
                                child: AppEmptyState(
                                  icon: Icons.workspaces_outline,
                                  title: 'No projects yet',
                                  message:
                                      'Create a research project to group lists and milestones.',
                                  action: OutlinedButton.icon(
                                    onPressed: () => Navigator.of(context)
                                        .pushNamed(RouteNames.projects),
                                    icon: const Icon(Icons.add_rounded, size: 18),
                                    label: const Text('Open Projects'),
                                  ),
                                ),
                              )
                            else
                              ...List.generate(visibleProjects.length, (i) {
                                final p = visibleProjects[i];
                                final usePeach = i.isOdd;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: AppCard(
                                    backgroundColor: usePeach
                                        ? (isDark
                                            ? AppColors.darkPeachCard
                                            : AppColors.peachCard)
                                        : null,
                                    showShadow: true,
                                    onTap: () => Navigator.of(context)
                                        .pushNamed(
                                      RouteNames.projectDetail,
                                      arguments: p.id,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                p.name,
                                                style: theme
                                                    .textTheme.titleSmall
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              '${p.progress}%',
                                              style: theme
                                                  .textTheme.labelLarge
                                                  ?.copyWith(
                                                color: AppColors.amberDeep,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          child: LinearProgressIndicator(
                                            value: p.progress / 100,
                                            minHeight: 5.5,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '${p.visibilityLabel} · Due ${DemoConstants.formatDate(p.dueDate)}',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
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
