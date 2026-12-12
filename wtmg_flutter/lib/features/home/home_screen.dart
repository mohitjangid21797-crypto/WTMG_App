import 'package:flutter/material.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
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
        title: const Text('WTMG Home'),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: DemoDataBadge(compact: true),
          ),
          IconButton(
            tooltip: 'Search demo data',
            icon: const Icon(Icons.search),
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
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed(RouteNames.taskEdit),
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DemoRoleBanner(),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _MetricTile(
                    label: "Today's Tasks",
                    value: '${todaysTasks.length}',
                    color: theme.colorScheme.primary,
                  ),
                  _MetricTile(
                    label: 'Overdue',
                    value: '${overdueTasks.length}',
                    color: theme.colorScheme.error,
                  ),
                  _MetricTile(
                    label: 'Reviews Awaiting',
                    value: '${reviewsAwaiting.length}',
                    color: theme.colorScheme.tertiary,
                  ),
                  _MetricTile(
                    label: 'Visible Projects',
                    value: '${visibleProjects.length}',
                    color: theme.colorScheme.secondary,
                  ),
                ],
              ),
              if (currentUser.academicRank.isSeniorRole) ...[
                const SizedBox(height: 20),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppSectionHeader(
                        title: 'Group Overview (Senior Demo Role)',
                        subtitle:
                            'Shown for Professor / Group Head and Postdoctoral Researcher demo ranks. Restricted and personal items stay hidden.',
                      ),
                      Text(
                        '${appState.userState.users.length} research members · ${visibleTasks.where((t) => t.status == TaskStatus.done).length}/${visibleTasks.length} visible tasks completed · ${appState.visibleLists.length} accessible lists',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.of(context)
                                .pushNamed(RouteNames.reports),
                            child: const Text('Open Group Reports'),
                          ),
                          OutlinedButton(
                            onPressed: () => Navigator.of(context)
                                .pushNamed(RouteNames.team),
                            child: const Text('View Team Hierarchy'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              AppSectionHeader(
                title: "Today's Tasks (${DemoConstants.formatDate(today)})",
                trailing: TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(RouteNames.myTasks),
                  child: const Text('My Tasks'),
                ),
              ),
              if (todaysTasks.isEmpty)
                const AppEmptyState(
                  title: 'Nothing due today',
                  message: 'No visible tasks have a deadline set for today.',
                )
              else
                ...todaysTasks.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TaskTile(task: t),
                  ),
                ),
              const SizedBox(height: 16),
              const AppSectionHeader(title: 'Overdue Tasks'),
              if (overdueTasks.isEmpty)
                const AppEmptyState(
                  title: 'No overdue tasks',
                  message: 'All visible deadlines up to today are on track.',
                )
              else
                ...overdueTasks.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TaskTile(task: t),
                  ),
                ),
              const SizedBox(height: 16),
              const AppSectionHeader(title: 'Reviews Awaiting Action'),
              if (reviewsAwaiting.isEmpty)
                Text(
                  'No reviews awaiting action for this demo role.',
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
              const SizedBox(height: 16),
              const AppSectionHeader(title: 'Upcoming Deadlines'),
              ...upcomingTasks.map(
                (t) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TaskTile(task: t),
                ),
              ),
              const SizedBox(height: 16),
              AppSectionHeader(
                title: 'Project Summaries',
                trailing: TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(RouteNames.projects),
                  child: const Text('All Projects'),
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
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text('${p.progress}%'),
                          ],
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(value: p.progress / 100),
                        const SizedBox(height: 6),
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
              const SizedBox(height: 16),
              const AppSectionHeader(title: 'Recent Activity (Demo)'),
              AppCard(
                child: Column(
                  children: appState.taskState.recentActivity.take(4).map((c) {
                    final author = appState.userState.usersById[c.authorId];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: const Icon(Icons.history, size: 18),
                      title: Text(c.text),
                      subtitle: Text(
                        '${author?.displayName ?? c.authorId} · Task ${c.taskId} · ${DemoConstants.formatDateTime(c.createdAt)}',
                      ),
                      onTap: () => Navigator.of(context).pushNamed(
                        RouteNames.taskDetail,
                        arguments: c.taskId,
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 64),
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
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 160,
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
