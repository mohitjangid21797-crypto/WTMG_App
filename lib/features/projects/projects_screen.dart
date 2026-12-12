import 'package:material_ui/material_ui.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../data/models/project.dart';
import '../../state/app_state.dart';
import 'widgets/project_card.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  String _scopeFilter = 'all';

  Future<void> _showCreateProjectDialog(BuildContext context) async {
    final appState = AppStateScope.of(context);
    final currentUser = appState.userState.currentUser;
    final nameController = TextEditingController();
    final descController = TextEditingController();
    var visibleToWholeGroup = true;
    var dueDate = DateTime.now().add(const Duration(days: 30));
    final memberRoles = <String, ProjectMemberRole>{
      currentUser.id: ProjectMemberRole.manager,
    };

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Create Project'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Project Name',
                      hintText: 'e.g., Watershed Sediment Study',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: visibleToWholeGroup,
                    title: const Text('Visible to whole group'),
                    subtitle: const Text(
                      'Turn off to restrict access to assigned members only.',
                    ),
                    onChanged: (v) =>
                        setDialogState(() => visibleToWholeGroup = v),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: dueDate,
                        firstDate: DateTime(DateTime.now().year - 1),
                        lastDate: DateTime(DateTime.now().year + 5),
                      );
                      if (picked != null && ctx.mounted) {
                        setDialogState(() => dueDate = picked);
                      }
                    },
                    icon: const Icon(Icons.event_outlined, size: 18),
                    label: Text(
                      'Target Due: ${dueDate.year}-${dueDate.month.toString().padLeft(2, '0')}-${dueDate.day.toString().padLeft(2, '0')}',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Assign Members',
                    style: Theme.of(ctx).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  ...appState.userState.users.map((u) {
                    final assignedRole = memberRoles[u.id];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Expanded(child: Text(u.displayName)),
                          DropdownButton<ProjectMemberRole?>(
                            value: assignedRole,
                            items: [
                              const DropdownMenuItem<ProjectMemberRole?>(
                                value: null,
                                child: Text('Not assigned'),
                              ),
                              ...ProjectMemberRole.values.map(
                                (r) => DropdownMenuItem<ProjectMemberRole?>(
                                  value: r,
                                  child: Text(r.label),
                                ),
                              ),
                            ],
                            onChanged: (role) {
                              setDialogState(() {
                                if (role == null) {
                                  memberRoles.remove(u.id);
                                } else {
                                  memberRoles[u.id] = role;
                                }
                              });
                            },
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );

    if (created == true && nameController.text.trim().isNotEmpty) {
      final members = memberRoles.entries
          .map((e) => ProjectMemberAssignment(userId: e.key, role: e.value))
          .toList();
      appState.listState.addProject(
        Project(
          id: 'prj-${DateTime.now().millisecondsSinceEpoch % 100000}',
          name: nameController.text.trim(),
          description: descController.text.trim(),
          ownerId: currentUser.id,
          visibleToWholeGroup: visibleToWholeGroup,
          visibilityLabel: visibleToWholeGroup
              ? 'Visible to whole group'
              : 'Restricted to project members',
          startDate: DateTime.now(),
          dueDate: dueDate,
          progress: 0,
          members: members,
        ),
      );
    }

    nameController.dispose();
    descController.dispose();
  }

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
        actions: [
          IconButton(
            tooltip: 'Create project',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showCreateProjectDialog(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateProjectDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Project'),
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
                subtitle: '${filtered.length} matching projects',
              ),
              if (filtered.isEmpty)
                AppCard(
                  child: AppEmptyState(
                    icon: Icons.workspaces_outline,
                    title: 'No matching projects',
                    message:
                        'Create a research project or try changing the scope filter.',
                    action: FilledButton.icon(
                      onPressed: () => _showCreateProjectDialog(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('New Project'),
                    ),
                  ),
                )
              else
                ...filtered.map(
                  (project) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ProjectCard(project: project),
                  ),
                ),
              const SizedBox(height: 72),
            ],
          ),
        ),
      ),
    );
  }
}
