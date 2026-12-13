import 'package:material_ui/material_ui.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/azure_curved_layout.dart';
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
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          title: const Text('Create Project'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SizedBox(
              width: double.maxFinite,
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
                            Expanded(
                              child: Text(
                                u.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 145),
                              child: DropdownButton<ProjectMemberRole?>(
                                value: assignedRole,
                                isExpanded: true,
                                items: [
                                  const DropdownMenuItem<ProjectMemberRole?>(
                                    value: null,
                                    child: Text(
                                      'Not assigned',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  ...ProjectMemberRole.values.map(
                                    (r) => DropdownMenuItem<ProjectMemberRole?>(
                                      value: r,
                                      child: Text(
                                        r.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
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
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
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

    final chips = [
      ('all', 'All visible (${visibleProjects.length})'),
      ('mine', 'My memberships'),
      ('group', 'Whole group'),
      ('restricted', 'Member-only'),
    ];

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
                    title: 'Projects',
                    subtitle: '${visibleProjects.length} accessible',
                    avatarInitials: currentUser.initials,
                    avatarColor: currentUser.avatarColor,
                    onAvatarTap: () => Navigator.of(context).pushNamed(
                      RouteNames.profile,
                      arguments: currentUser.id,
                    ),
                    onAddTap: () => _showCreateProjectDialog(context),
                    addTooltip: 'New Project',
                    leadingAction: IconButton(
                      tooltip: 'Search projects',
                      icon: const Icon(Icons.search_rounded),
                      onPressed: () =>
                          Navigator.of(context).pushNamed(RouteNames.search),
                    ),
                    secondaryAction: IconButton(
                      tooltip: 'Timeline',
                      icon: const Icon(Icons.view_timeline_outlined),
                      onPressed: () =>
                          Navigator.of(context).pushNamed(RouteNames.timeline),
                    ),
                    bottomChild: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: chips.map((c) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(c.$2),
                              selected: _scopeFilter == c.$1,
                              showCheckmark: false,
                              onSelected: (_) =>
                                  setState(() => _scopeFilter = c.$1),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  AzureCurvedSheet(
                    child: filtered.isEmpty
                        ? AppCard(
                            showShadow: true,
                            child: AppEmptyState(
                              icon: Icons.workspaces_outline,
                              title: 'No matching projects',
                              message:
                                  'Create a research project or try changing the scope filter.',
                              action: FilledButton.icon(
                                onPressed: () =>
                                    _showCreateProjectDialog(context),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('New Project'),
                              ),
                            ),
                          )
                        : Column(
                            children: [
                              for (var i = 0; i < filtered.length; i++)
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: i == filtered.length - 1 ? 0 : 12,
                                  ),
                                  child: ProjectCard(project: filtered[i]),
                                ),
                            ],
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
