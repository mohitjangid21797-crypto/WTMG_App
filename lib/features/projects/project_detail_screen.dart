import 'package:flutter/material.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/demo/demo_data.dart';
import '../../data/models/project.dart';
import '../../state/app_state.dart';
import '../lists/widgets/list_card.dart';
import '../tasks/widgets/task_tile.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({
    super.key,
    required this.projectId,
  });

  final String projectId;

  Color _roleColor(ProjectMemberRole role, ThemeData theme) {
    switch (role) {
      case ProjectMemberRole.manager:
        return theme.colorScheme.primary;
      case ProjectMemberRole.member:
        return theme.colorScheme.secondary;
      case ProjectMemberRole.viewer:
        return theme.colorScheme.onSurfaceVariant;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final project = appState.listState.projectsById[projectId];
    final currentUser = appState.userState.currentUser;

    if (project == null || !DemoData.canViewProject(project, currentUser)) {
      return Scaffold(
        appBar: AppBar(title: const Text('Project')),
        body: const ContentWidth(
          child: AppCard(
            child: AppEmptyState(
              icon: Icons.lock_outline,
              title: 'Project not accessible',
              message:
                  'This demo project is hidden for the active simulated role.',
            ),
          ),
        ),
      );
    }

    final owner = appState.userState.usersById[project.ownerId];
    final relatedLists =
        appState.visibleLists.where((l) => l.projectId == project.id).toList();
    final relatedTasks =
        appState.visibleTasks.where((t) => t.projectId == project.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Details'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: DemoDataBadge(compact: true),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: (project.visibleToWholeGroup
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.tertiary)
                                .withAlpha(24),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            project.visibleToWholeGroup
                                ? Icons.public_outlined
                                : Icons.lock_outline,
                            color: project.visibleToWholeGroup
                                ? theme.colorScheme.primary
                                : theme.colorScheme.tertiary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                project.name,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              StatusChip(
                                label: project.visibleToWholeGroup
                                    ? 'Visible to whole group'
                                    : 'Restricted to project members',
                                color: project.visibleToWholeGroup
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.tertiary,
                                icon: project.visibleToWholeGroup
                                    ? Icons.public_outlined
                                    : Icons.lock_outline,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      project.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Overall progress',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${project.progress}%',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: project.progress / 100,
                        minHeight: 7,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        _MetaItem(
                          icon: Icons.play_arrow_outlined,
                          label:
                              'Start ${DemoConstants.formatDate(project.startDate)}',
                        ),
                        _MetaItem(
                          icon: Icons.event_outlined,
                          label:
                              'Due ${DemoConstants.formatDate(project.dueDate)}',
                        ),
                        if (owner != null)
                          _MetaItem(
                            icon: Icons.person_outline,
                            label: 'Lead: ${owner.displayName}',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppSectionHeader(
                title: 'Project Members & Roles',
                subtitle: '${project.members.length} demo assignments',
              ),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < project.members.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          indent: 64,
                          color: theme.colorScheme.outlineVariant,
                        ),
                      Builder(
                        builder: (context) {
                          final member = project.members[i];
                          final user = appState.userState.usersById[member.userId];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: user?.avatarColor ??
                                  theme.colorScheme.primary,
                              foregroundColor: Colors.white,
                              child: Text(user?.initials ?? 'U'),
                            ),
                            title: Text(
                              user?.displayName ?? member.userId,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              user?.academicRank.label ?? 'Member',
                            ),
                            trailing: StatusChip(
                              label: member.role.label,
                              color: _roleColor(member.role, theme),
                            ),
                            onTap: user == null
                                ? null
                                : () => Navigator.of(context).pushNamed(
                                      RouteNames.profile,
                                      arguments: user.id,
                                    ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppSectionHeader(
                title: 'Related Work Lists',
                subtitle: '${relatedLists.length} visible lists linked',
              ),
              if (relatedLists.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    icon: Icons.list_alt_outlined,
                    title: 'No linked lists visible',
                    message:
                        'Linked lists may be personal or restricted for the active demo user.',
                  ),
                )
              else
                ...relatedLists.map(
                  (list) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ListCard(workList: list),
                  ),
                ),
              const SizedBox(height: 20),
              AppSectionHeader(
                title: 'Project Tasks',
                subtitle: '${relatedTasks.length} visible tasks',
                trailing: TextButton.icon(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(RouteNames.timeline),
                  icon: const Icon(Icons.view_timeline_outlined, size: 18),
                  label: const Text('Timeline'),
                ),
              ),
              if (relatedTasks.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    icon: Icons.task_alt_outlined,
                    title: 'No visible tasks',
                    message:
                        'Restricted tasks remain hidden unless you are an owner, assignee, collaborator, reviewer, or watcher.',
                  ),
                )
              else
                ...relatedTasks.map(
                  (task) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TaskTile(task: task),
                  ),
                ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 5),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
