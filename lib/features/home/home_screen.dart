import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../data/models/task.dart';
import '../../data/models/task_status.dart';
import '../../state/app_state.dart';
import '../tasks/widgets/task_tile.dart';
import 'widgets/demo_role_banner.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final today = DemoConstants.demoReferenceToday;
    final currentUser = appState.userState.currentUser;
    final visibleTasks = appState.visibleTasks;
    final visibleProjects = appState.visibleProjects;

    final todaysTasks = visibleTasks
        .where((t) => t.isDueToday(today) && t.status != TaskStatus.done)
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('WTMG'),
        actions: [
          IconButton(
            tooltip: 'Search workspace',
            icon: const Icon(Icons.search_rounded),
            onPressed: () =>
                Navigator.of(context).pushNamed(RouteNames.search),
          ),
          IconButton(
            tooltip: 'Notifications',
            icon: Badge(
              isLabelVisible: appState.notificationState.unreadCount > 0,
              label: Text('${appState.notificationState.unreadCount}'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () =>
                Navigator.of(context).pushNamed(RouteNames.notifications),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed(RouteNames.taskEdit),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Task'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DemoRoleBanner(),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 680 ? 4 : 2;
                  return GridView.count(
                    crossAxisCount: columns,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: columns == 4 ? 1.7 : 1.9,
                    children: [
                      _MetricTile(
                        label: 'Due Today',
                        value: '${todaysTasks.length}',
                        icon: Icons.today_outlined,
                        color: theme.colorScheme.primary,
                        onTap: () => Navigator.of(context)
                            .pushNamed(RouteNames.myTasks),
                      ),
                      _MetricTile(
                        label: 'Overdue',
                        value: '${overdueTasks.length}',
                        icon: Icons.schedule_rounded,
                        color: overdueTasks.isEmpty
                            ? AppColors.successGreen
                            : theme.colorScheme.error,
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
                    ],
                  );
                },
              ),
              if (currentUser.academicRank.isSeniorRole) ...[
                const SizedBox(height: 20),
                AppCard(
                  backgroundColor: theme.colorScheme.primaryContainer
                      .withAlpha(45),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppSectionHeader(
                        title: 'Group Overview',
                        subtitle:
                            'Senior rank summary · Restricted & personal items remain hidden.',
                      ),
                      Text(
                        '${appState.userState.users.length} active members · ${visibleTasks.where((t) => t.status == TaskStatus.done).length} of ${visibleTasks.length} visible tasks done · ${appState.visibleLists.length} accessible lists',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => Navigator.of(context)
                                .pushNamed(RouteNames.reports),
                            icon: const Icon(Icons.bar_chart_rounded, size: 18),
                            label: const Text('Group Reports'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => Navigator.of(context)
                                .pushNamed(RouteNames.team),
                            icon: const Icon(Icons.groups_outlined, size: 18),
                            label: const Text('Team Hierarchy'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              AppSectionHeader(
                title: "Today's Tasks",
                subtitle: DemoConstants.formatDate(today),
                trailing: TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(RouteNames.myTasks),
                  child: const Text('View all'),
                ),
              ),
              if (todaysTasks.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    title: 'Nothing due today',
                    message: 'No visible tasks have a deadline set for today.',
                  ),
                )
              else
                ...todaysTasks.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TaskTile(task: t),
                  ),
                ),
              const SizedBox(height: 20),
              const AppSectionHeader(title: 'Overdue Tasks'),
              if (overdueTasks.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    title: 'All caught up',
                    message: 'No overdue tasks in your visible workspace.',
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
              const AppSectionHeader(title: 'Reviews Awaiting Action'),
              if (reviewsAwaiting.isEmpty)
                Text(
                  'No reviews awaiting action right now.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else
                ...reviewsAwaiting.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TaskTile(task: t),
                  ),
                ),
              const SizedBox(height: 20),
              const AppSectionHeader(title: 'Upcoming Deadlines'),
              if (upcomingTasks.isEmpty)
                Text(
                  'No upcoming tasks scheduled.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else
                ...upcomingTasks.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TaskTile(task: t),
                  ),
                ),
              const SizedBox(height: 20),
              AppSectionHeader(
                title: 'Project Summaries',
                trailing: TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(RouteNames.projects),
                  child: const Text('All projects'),
                ),
              ),
              if (visibleProjects.isEmpty)
                AppCard(
                  child: AppEmptyState(
                    icon: Icons.workspaces_outline,
                    title: 'No projects yet',
                    message: 'Create a research project to group lists, members, and milestones.',
                    action: OutlinedButton.icon(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(RouteNames.projects),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Open Projects'),
                    ),
                  ),
                ),
              ...visibleProjects.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    onTap: () => Navigator.of(context)
                        .pushNamed(RouteNames.projectDetail, arguments: p.id),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                p.name,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${p.progress}%',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: p.progress / 100,
                            minHeight: 6,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${p.visibilityLabel} · Due ${DemoConstants.formatDate(p.dueDate)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const AppSectionHeader(title: 'Recent Activity'),
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: appState.taskState.recentActivity.isEmpty
                    ? Text(
                        'No recent comments or task activity yet.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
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
                                color: theme.colorScheme.outlineVariant,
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
                                    radius: 15,
                                    backgroundColor: author?.avatarColor ??
                                        theme.colorScheme.primary,
                                    foregroundColor: Colors.white,
                                    child: Text(
                                      author?.initials ?? 'U',
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  ),
                                  title: Text(
                                    c.text,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    '${author?.displayName ?? c.authorId} · ${DemoConstants.formatDateTime(c.createdAt)}',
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
              const SizedBox(height: 80),
            ],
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
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              Icon(icon, size: 20, color: color),
            ],
          ),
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
