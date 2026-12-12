import 'package:flutter/material.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../state/app_state.dart';
import '../lists/widgets/list_card.dart';
import '../tasks/widgets/task_tile.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({
    super.key,
    required this.projectId,
  });

  final String projectId;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final project = appState.listState.projectsById[projectId];

    if (project == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Project Details')),
        body: const AppEmptyState(
          title: 'Project not found',
          message: 'This demo project could not be located.',
        ),
      );
    }

    final relatedLists = appState.visibleLists
        .where((l) => l.projectId == project.id)
        .toList();
    final relatedTasks = appState.visibleTasks
        .where((t) => t.projectId == project.id)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(project.name),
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
                      children: [
                        Icon(
                          project.visibleToWholeGroup
                              ? Icons.public_outlined
                              : Icons.lock_outline,
                          size: 18,
                          color: project.visibleToWholeGroup
                              ? theme.colorScheme.primary
                              : theme.colorScheme.tertiary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          project.visibleToWholeGroup
                              ? 'Visible to whole group'
                              : 'Restricted to project members',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: project.visibleToWholeGroup
                                ? theme.colorScheme.primary
                                : theme.colorScheme.tertiary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(project.description, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(value: project.progress / 100),
                    const SizedBox(height: 8),
                    Text(
                      'Progress: ${project.progress}% · ${DemoConstants.formatDate(project.startDate)} to ${DemoConstants.formatDate(project.dueDate)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const AppSectionHeader(title: 'Demo Members & Roles'),
              AppCard(
                child: Column(
                  children: project.members.map((m) {
                    final user = appState.userState.usersById[m.userId];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor:
                            user?.avatarColor ?? theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        child: Text(user?.initials ?? 'U'),
                      ),
                      title: Text(user?.displayName ?? m.userId),
                      subtitle: Text(user?.academicRank.label ?? ''),
                      trailing: Chip(
                        label: Text(m.role.label),
                        visualDensity: VisualDensity.compact,
                      ),
                      onTap: () => Navigator.of(context)
                          .pushNamed(RouteNames.profile, arguments: m.userId),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              AppSectionHeader(
                title: 'Related Lists (${relatedLists.length})',
              ),
              if (relatedLists.isEmpty)
                Text(
                  'No visible lists linked to this project.',
                  style: theme.textTheme.bodySmall,
                )
              else
                ...relatedLists.map(
                  (l) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ListCard(workList: l),
                  ),
                ),
              const SizedBox(height: 16),
              AppSectionHeader(
                title: 'Project Tasks (${relatedTasks.length})',
              ),
              if (relatedTasks.isEmpty)
                const AppEmptyState(
                  title: 'No visible tasks',
                  message: 'Tasks may be restricted or not yet created.',
                )
              else
                ...relatedTasks.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TaskTile(task: t),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
