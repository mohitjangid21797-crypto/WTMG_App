import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/azure_curved_layout.dart';
import '../../data/models/task.dart';
import '../../data/models/task_status.dart';
import '../../state/app_state.dart';
import '../tasks/widgets/task_tile.dart';
import 'widgets/demo_role_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime? _selectedDate;

  static const List<String> _shortWeekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<AzureDayTile> _buildWeekDays(DateTime today, List<Task> tasks) {
    return List.generate(7, (i) {
      final d = today.add(Duration(days: i - 1));
      final hasTasks = tasks.any((t) => _sameDay(t.dueDate, d));
      return AzureDayTile(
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
    final today = DemoConstants.demoReferenceToday;
    final currentUser = appState.userState.currentUser;
    final visibleTasks = appState.visibleTasks;
    final visibleProjects = appState.visibleProjects;

    final todaysTasks = visibleTasks
        .where((t) => _selectedDate != null
            ? _sameDay(t.dueDate, _selectedDate!)
            : (t.isDueToday(today) && t.status != TaskStatus.done))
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

    final primarySectionTitle = _selectedDate == null
        ? "Today's Tasks"
        : 'Tasks · ${DemoConstants.formatDate(_selectedDate!)}';

    Widget buildSheetHeader(String title, {Widget? trailing}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      );
    }

    Widget buildTimelineTasks(List<Task> tasks) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 12, top: 6, bottom: 6),
              child: Column(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withAlpha(110),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 4,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      width: 2,
                      color: Colors.white.withAlpha(85),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  for (var i = 0; i < tasks.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i == tasks.length - 1 ? 0 : 12,
                      ),
                      child: TaskTile(task: tasks[i]),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AzureCurvedTopHeader(
                    title: 'WTMG',
                    subtitle: _selectedDate == null
                        ? 'Today'
                        : DemoConstants.formatDate(_selectedDate!),
                    dateLabel: DemoConstants.formatDate(today),
                    avatarInitials: currentUser.initials,
                    avatarColor: currentUser.avatarColor,
                    onAvatarTap: () => Navigator.of(context).pushNamed(
                      RouteNames.profile,
                      arguments: currentUser.id,
                    ),
                    onAddTap: () =>
                        Navigator.of(context).pushNamed(RouteNames.taskEdit),
                    addTooltip: 'New Task',
                    leadingAction: IconButton(
                      tooltip: 'Search workspace',
                      icon: const Icon(Icons.search_rounded),
                      onPressed: () =>
                          Navigator.of(context).pushNamed(RouteNames.search),
                    ),
                    secondaryAction: IconButton(
                      tooltip: 'Notifications',
                      icon: Badge(
                        isLabelVisible:
                            appState.notificationState.unreadCount > 0,
                        label:
                            Text('${appState.notificationState.unreadCount}'),
                        child: const Icon(Icons.notifications_outlined),
                      ),
                      onPressed: () => Navigator.of(context)
                          .pushNamed(RouteNames.notifications),
                    ),
                    bottomChild: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AzureDateStrip(
                          days: _buildWeekDays(today, visibleTasks),
                          selectedDate: _selectedDate,
                          onSelect: (d) => setState(() => _selectedDate = d),
                        ),
                        const SizedBox(height: 14),
                        const DemoRoleBanner(),
                      ],
                    ),
                  ),
                  AzureCurvedSheet(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 820;
                        final isFourCols = constraints.maxWidth >= 600;
                        final metricTiles = [
                          _MetricTile(
                            label: 'Due Today',
                            value: '${todaysTasks.length}',
                            icon: Icons.today_outlined,
                            color: AppColors.azurePrimary,
                            onTap: () => Navigator.of(context)
                                .pushNamed(RouteNames.myTasks),
                          ),
                          _MetricTile(
                            label: 'Overdue',
                            value: '${overdueTasks.length}',
                            icon: Icons.schedule_rounded,
                            color: overdueTasks.isEmpty
                                ? AppColors.successGreen
                                : AppColors.dangerRed,
                            onTap: () => Navigator.of(context)
                                .pushNamed(RouteNames.myTasks),
                          ),
                          _MetricTile(
                            label: 'Reviews',
                            value: '${reviewsAwaiting.length}',
                            icon: Icons.rate_review_outlined,
                            color: AppColors.warningAmber,
                            onTap: () => Navigator.of(context)
                                .pushNamed(RouteNames.myTasks),
                          ),
                          _MetricTile(
                            label: 'Projects',
                            value: '${visibleProjects.length}',
                            icon: Icons.workspaces_outline,
                            color: AppColors.secondaryTeal,
                            onTap: () => Navigator.of(context)
                                .pushNamed(RouteNames.projects),
                          ),
                        ];

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (isFourCols)
                              IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    for (var i = 0; i < 4; i++) ...[
                                      if (i > 0) const SizedBox(width: 10),
                                      Expanded(child: metricTiles[i]),
                                    ],
                                  ],
                                ),
                              )
                            else ...[
                              IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(child: metricTiles[0]),
                                    const SizedBox(width: 10),
                                    Expanded(child: metricTiles[1]),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(child: metricTiles[2]),
                                    const SizedBox(width: 10),
                                    Expanded(child: metricTiles[3]),
                                  ],
                                ),
                              ),
                            ],
                            if (currentUser.academicRank.isSeniorRole) ...[
                              const SizedBox(height: 16),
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
                                      '${appState.userState.users.length} active members · ${visibleTasks.where((t) => t.status == TaskStatus.done).length} of ${visibleTasks.length} visible tasks completed · ${appState.visibleLists.length} accessible lists',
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
                            buildSheetHeader(
                              primarySectionTitle,
                              trailing: TextButton(
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => Navigator.of(context)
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
                                      'Tap New Task or choose another date above.',
                                  action: FilledButton.icon(
                                    onPressed: () => Navigator.of(context)
                                        .pushNamed(RouteNames.taskEdit),
                                    icon: const Icon(Icons.add_rounded, size: 18),
                                    label: const Text('Create Task'),
                                  ),
                                ),
                              )
                            else
                              buildTimelineTasks(todaysTasks),
                            const SizedBox(height: 22),
                            if (isWide)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        buildSheetHeader(
                                          'Overdue Tasks (${overdueTasks.length})',
                                        ),
                                        if (overdueTasks.isEmpty)
                                          const AppCard(
                                            child: Text(
                                              'All caught up — no overdue tasks.',
                                            ),
                                          )
                                        else
                                          ...overdueTasks.map(
                                            (t) => Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 10,
                                              ),
                                              child: TaskTile(task: t),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        buildSheetHeader(
                                          'Reviews Awaiting Action (${reviewsAwaiting.length})',
                                        ),
                                        if (reviewsAwaiting.isEmpty)
                                          const AppCard(
                                            child: Text(
                                              'No reviews awaiting your action.',
                                            ),
                                          )
                                        else
                                          ...reviewsAwaiting.map(
                                            (t) => Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 10,
                                              ),
                                              child: TaskTile(task: t),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            else ...[
                              buildSheetHeader(
                                'Overdue Tasks (${overdueTasks.length})',
                              ),
                              if (overdueTasks.isEmpty)
                                const AppCard(
                                  child: Text(
                                    'All caught up — no overdue tasks.',
                                  ),
                                )
                              else
                                ...overdueTasks.map(
                                  (t) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: TaskTile(task: t),
                                  ),
                                ),
                              const SizedBox(height: 20),
                              buildSheetHeader(
                                'Reviews Awaiting Action (${reviewsAwaiting.length})',
                              ),
                              if (reviewsAwaiting.isEmpty)
                                const AppCard(
                                  child: Text(
                                    'No reviews awaiting your action.',
                                  ),
                                )
                              else
                                ...reviewsAwaiting.map(
                                  (t) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: TaskTile(task: t),
                                  ),
                                ),
                            ],
                            const SizedBox(height: 22),
                            buildSheetHeader('Upcoming Deadlines'),
                            if (upcomingTasks.isEmpty)
                              const AppCard(
                                child: Text('No upcoming tasks scheduled.'),
                              )
                            else
                              ...upcomingTasks.map(
                                (t) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: TaskTile(task: t),
                                ),
                              ),
                            const SizedBox(height: 22),
                            buildSheetHeader(
                              'Project Summaries',
                              trailing: TextButton(
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => Navigator.of(context)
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
                              ...visibleProjects.map(
                                (p) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: AppCard(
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
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              '${p.progress}%',
                                              style: theme
                                                  .textTheme.labelLarge
                                                  ?.copyWith(
                                                color: AppColors.azurePrimary,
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
                                            minHeight: 5,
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
                                ),
                              ),
                            const SizedBox(height: 20),
                            buildSheetHeader('Recent Activity'),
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
                                                  radius: 16,
                                                  backgroundColor:
                                                      author?.avatarColor ??
                                                          AppColors
                                                              .azurePrimary,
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
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(14),
      showShadow: true,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  value,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withAlpha(24),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: color.withAlpha(42), width: 0.9),
                ),
                child: Icon(icon, size: 17, color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
