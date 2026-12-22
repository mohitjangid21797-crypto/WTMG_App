import 'package:material_ui/material_ui.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/editorial_hero_widgets.dart';
import '../../core/widgets/research_flow_widgets.dart';
import '../../data/models/app_user.dart';
import '../../data/models/project.dart';
import '../../data/models/task_status.dart';
import '../../state/app_state.dart';
import 'widgets/project_card.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({
    super.key,
    this.embeddedInHub = false,
  });

  final bool embeddedInHub;

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  String _scopeFilter = 'all';
  bool _mapMode = false;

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
                      final dropdown = DropdownButton<ProjectMemberRole?>(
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
                      );
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: LayoutBuilder(
                          builder: (context, rowConstraints) {
                            if (rowConstraints.maxWidth < 290) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    u.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  dropdown,
                                ],
                              );
                            }
                            return Row(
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
                                  child: dropdown,
                                ),
                              ],
                            );
                          },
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

    final avgProgress = visibleProjects.isEmpty
        ? 0
        : (visibleProjects.fold<int>(0, (sum, p) => sum + p.progress) /
                visibleProjects.length)
            .round();

    final chips = [
      ('all', 'All visible (${visibleProjects.length})'),
      ('mine', 'My memberships'),
      ('group', 'Whole group'),
      ('restricted', 'Member-only'),
    ];

    return Scaffold(
      body: SafeArea(
        top: !widget.embeddedInHub,
        bottom: false,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EditorialTopBar(
                    leadingLine: 'Research',
                    accentLine: 'Projects',
                    subtitle: '${visibleProjects.length} active milestones',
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TealProgressHeroCard(
                          headline:
                              '${visibleProjects.length} research projects underway',
                          subtitle:
                              'Average completion across accessible projects',
                          buttonLabel: 'New Project',
                          onButtonTap: () => _showCreateProjectDialog(context),
                          progressPercent: avgProgress,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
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
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              avatar: const Icon(
                                Icons.view_agenda_outlined,
                                size: 15,
                              ),
                              label: const Text('Workstreams'),
                              selected: !_mapMode,
                              showCheckmark: false,
                              onSelected: (_) =>
                                  setState(() => _mapMode = false),
                            ),
                            ChoiceChip(
                              avatar: const Icon(
                                Icons.hub_outlined,
                                size: 15,
                              ),
                              label: const Text('Research Map'),
                              selected: _mapMode,
                              showCheckmark: false,
                              onSelected: (_) =>
                                  setState(() => _mapMode = true),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (filtered.isEmpty)
                          AppCard(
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
                        else
                          Column(
                            children: [
                              for (var i = 0; i < filtered.length; i++)
                                Builder(
                                  builder: (context) {
                                    final project = filtered[i];
                                    final pLists = appState.visibleLists
                                        .where((l) => l.projectId == project.id)
                                        .toList();
                                    final pTasks = appState.visibleTasks
                                        .where((t) => t.projectId == project.id)
                                        .toList();
                                    final urgent = pTasks
                                        .where(
                                          (t) =>
                                              t.status == TaskStatus.blocked ||
                                              t.isOverdue(
                                                DemoConstants
                                                    .demoReferenceToday,
                                              ),
                                        )
                                        .length;

                                    return Padding(
                                      padding: EdgeInsets.only(
                                        bottom:
                                            i == filtered.length - 1 ? 0 : 12,
                                      ),
                                      child: _mapMode
                                          ? ProjectResearchMap(
                                              project: project,
                                              lists: pLists,
                                              tasks: pTasks,
                                              usersById:
                                                  appState.userState.usersById,
                                              onOpenProject: () =>
                                                  Navigator.of(context)
                                                      .pushNamed(
                                                RouteNames.projectDetail,
                                                arguments: project.id,
                                              ),
                                              onOpenList: (l) =>
                                                  Navigator.of(context)
                                                      .pushNamed(
                                                RouteNames.listDetail,
                                                arguments: l.id,
                                              ),
                                              onOpenTask: (t) =>
                                                  Navigator.of(context)
                                                      .pushNamed(
                                                RouteNames.taskDetail,
                                                arguments: t.id,
                                              ),
                                              onOpenMember: (u) =>
                                                  Navigator.of(context)
                                                      .pushNamed(
                                                RouteNames.profile,
                                                arguments: u.id,
                                              ),
                                            )
                                          : ProjectCard(
                                              project: project,
                                              usePeachTone: i.isEven,
                                              listCount: pLists.length,
                                              taskCount: pTasks.length,
                                              urgentCount: urgent,
                                              members: project.members
                                                  .map((m) => appState.userState
                                                      .usersById[m.userId])
                                                  .whereType<AppUser>()
                                                  .toList(),
                                            ),
                                    );
                                  },
                                ),
                            ],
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
