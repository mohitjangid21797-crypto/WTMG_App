import 'package:flutter/material.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../state/app_state.dart';
import 'widgets/project_card.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  String _scopeFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final visibleProjects = appState.visibleProjects;
    final currentUser = appState.userState.currentUser;

    final filtered = visibleProjects.where((p) {
      if (_scopeFilter == 'group') return p.visibleToWholeGroup;
      if (_scopeFilter == 'restricted') return !p.visibleToWholeGroup;
      if (_scopeFilter == 'mine') {
        return p.ownerId == currentUser.id ||
            p.members.any((m) => m.userId == currentUser.id);
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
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
                backgroundColor:
                    theme.colorScheme.primaryContainer.withAlpha(42),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Showing ${visibleProjects.length} projects accessible to ${currentUser.displayName}. Projects assign member, manager, or viewer roles independently of academic rank.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text('All visible (${visibleProjects.length})'),
                      selected: _scopeFilter == 'all',
                      onSelected: (_) => setState(() => _scopeFilter = 'all'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('My memberships'),
                      selected: _scopeFilter == 'mine',
                      onSelected: (_) => setState(() => _scopeFilter = 'mine'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Whole group'),
                      selected: _scopeFilter == 'group',
                      onSelected: (_) => setState(() => _scopeFilter = 'group'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Member-only'),
                      selected: _scopeFilter == 'restricted',
                      onSelected: (_) =>
                          setState(() => _scopeFilter = 'restricted'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppSectionHeader(
                title: 'Research Projects',
                subtitle: '${filtered.length} matching in demo view',
              ),
              if (filtered.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    icon: Icons.workspaces_outline,
                    title: 'No matching projects',
                    message:
                        'Try changing the scope filter or switching demo role on Home.',
                  ),
                )
              else
                ...filtered.map(
                  (project) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ProjectCard(project: project),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
