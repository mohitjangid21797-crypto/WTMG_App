import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/editorial_hero_widgets.dart';
import '../../core/widgets/research_flow_widgets.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/demo/demo_data.dart';
import '../../data/models/project.dart';
import '../../data/models/task_status.dart';
import '../../state/app_state.dart';
import '../lists/widgets/list_card.dart';
import '../tasks/widgets/task_tile.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({
    super.key,
    required this.projectId,
  });

  final String projectId;

  Color _roleColor(ProjectMemberRole role, bool isDark) {
    switch (role) {
      case ProjectMemberRole.manager:
        return AppColors.accent(isDark);
      case ProjectMemberRole.member:
        return AppColors.success(isDark);
      case ProjectMemberRole.viewer:
        return AppColors.mutedText(isDark);
    }
  }

  Future<void> _showEditProjectDialog(
    BuildContext context,
    AppState appState,
    Project project,
  ) async {
    final nameController = TextEditingController(text: project.name);
    final descController = TextEditingController(text: project.description);
    var visibleToWholeGroup = project.visibleToWholeGroup;
    var progress = project.progress;
    var dueDate = project.dueDate;
    final memberRoles = <String, ProjectMemberRole>{
      for (final m in project.members) m.userId: m.role,
    };

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          title: const Text('Edit Project'),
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
                      decoration:
                          const InputDecoration(labelText: 'Project Name'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      maxLines: 2,
                      decoration:
                          const InputDecoration(labelText: 'Description'),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: visibleToWholeGroup,
                      title: const Text('Visible to whole group'),
                      onChanged: (v) =>
                          setDialogState(() => visibleToWholeGroup = v),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Progress: $progress%',
                      style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                            fontFeatures: AppTheme.tabularFeatures,
                          ),
                    ),
                    Slider(
                      value: progress.toDouble(),
                      min: 0,
                      max: 100,
                      divisions: 20,
                      onChanged: (v) =>
                          setDialogState(() => progress = v.round()),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: dueDate,
                          firstDate: DateTime(DateTime.now().year - 2),
                          lastDate: DateTime(DateTime.now().year + 5),
                        );
                        if (picked != null && ctx.mounted) {
                          setDialogState(() => dueDate = picked);
                        }
                      },
                      icon: const Icon(Icons.event_outlined, size: 18),
                      label: Text('Due: ${DemoConstants.formatDate(dueDate)}'),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Member Roles',
                      style: Theme.of(ctx).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 6),
                    ...appState.userState.users.map((u) {
                      final dropdown = DropdownButton<ProjectMemberRole?>(
                        value: memberRoles[u.id],
                        isExpanded: true,
                        items: [
                          const DropdownMenuItem<ProjectMemberRole?>(
                            value: null,
                            child: Text(
                              'None',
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
                        padding: const EdgeInsets.only(bottom: 6),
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
                                  constraints: const BoxConstraints(maxWidth: 130),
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
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && nameController.text.trim().isNotEmpty) {
      appState.listState.updateProject(
        project.copyWith(
          name: nameController.text.trim(),
          description: descController.text.trim(),
          visibleToWholeGroup: visibleToWholeGroup,
          visibilityLabel: visibleToWholeGroup
              ? 'Visible to whole group'
              : 'Restricted to project members',
          progress: progress,
          dueDate: dueDate,
          members: memberRoles.entries
              .map((e) => ProjectMemberAssignment(userId: e.key, role: e.value))
              .toList(),
        ),
      );
    }

    nameController.dispose();
    descController.dispose();
  }

  Future<void> _confirmDeleteProject(
    BuildContext context,
    AppState appState,
    Project project,
  ) async {
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Project?'),
        content: Text(
          'Delete "${project.name}"? Linked lists and tasks will remain unlinked.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      appState.deleteProjectAndUnlink(project.id);
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final violet = AppColors.violet(isDark);
    final project = appState.listState.projectsById[projectId];
    final currentUser = appState.userState.currentUser;
    final today = DemoConstants.demoReferenceToday;

    if (project == null || !DemoData.canViewProject(project, currentUser)) {
      return Scaffold(
        appBar: AppBar(title: const Text('Project')),
        body: const ContentWidth(
          child: AppCard(
            child: AppEmptyState(
              icon: Icons.lock_outline,
              title: 'Project not accessible',
              message: 'This project is hidden for the active user.',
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

    final doneCount =
        relatedTasks.where((t) => t.status == TaskStatus.done).length;
    final overdueOrBlockedCount = relatedTasks
        .where((t) => t.isOverdue(today) || t.status == TaskStatus.blocked)
        .length;
    final reviewOrDueCount = relatedTasks
        .where(
          (t) =>
              t.status != TaskStatus.done &&
              !t.isOverdue(today) &&
              t.status != TaskStatus.blocked &&
              (t.status == TaskStatus.inReview || t.isDueToday(today)),
        )
        .length;
    final activeSteadyCount = (relatedTasks.length -
            doneCount -
            overdueOrBlockedCount -
            reviewOrDueCount)
        .clamp(0, relatedTasks.length);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Details'),
        actions: [
          IconButton(
            tooltip: 'Edit project',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                _showEditProjectDialog(context, appState, project),
          ),
          IconButton(
            tooltip: 'Delete project',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () =>
                _confirmDeleteProject(context, appState, project),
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
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.subtleSurface(isDark),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.border(isDark),
                            ),
                          ),
                          child: Icon(
                            project.visibleToWholeGroup
                                ? Icons.public_outlined
                                : Icons.lock_outline,
                            color:
                                project.visibleToWholeGroup ? accent : violet,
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
                                    ? accent
                                    : violet,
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
                      project.description.isEmpty
                          ? 'No description provided.'
                          : project.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.mutedText(isDark),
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
                            color: accent,
                            fontWeight: FontWeight.w800,
                            fontFeatures: AppTheme.tabularFeatures,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SegmentedProgressBar(
                      progress: project.progress,
                      segmentCount: 20,
                      height: 10,
                    ),
                    if (relatedTasks.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      WorkloadGauge(
                        doneCount: doneCount,
                        activeCount: activeSteadyCount,
                        reviewCount: reviewOrDueCount,
                        overdueCount: overdueOrBlockedCount,
                      ),
                    ],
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
              const SizedBox(height: 16),
              ProjectResearchMap(
                project: project,
                lists: relatedLists,
                tasks: relatedTasks,
                usersById: appState.userState.usersById,
                onOpenList: (l) => Navigator.of(context).pushNamed(
                  RouteNames.listDetail,
                  arguments: l.id,
                ),
                onOpenTask: (t) => Navigator.of(context).pushNamed(
                  RouteNames.taskDetail,
                  arguments: t.id,
                ),
                onOpenMember: (u) => Navigator.of(context).pushNamed(
                  RouteNames.profile,
                  arguments: u.id,
                ),
              ),
              const SizedBox(height: 20),
              AppSectionHeader(
                title: 'Project Members & Roles',
                subtitle: '${project.members.length} assigned members',
              ),
              AppCard(
                padding: EdgeInsets.zero,
                child: project.members.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'No members assigned yet. Tap Edit to assign team members.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.mutedText(isDark),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < project.members.length; i++) ...[
                            if (i > 0)
                              Divider(
                                height: 1,
                                indent: 64,
                                color: AppColors.border(isDark),
                              ),
                            Builder(
                              builder: (context) {
                                final member = project.members[i];
                                final user =
                                    appState.userState.usersById[member.userId];
                                return ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor:
                                        user?.avatarColor ?? accent,
                                    foregroundColor: Colors.white,
                                    child: Text(user?.initials ?? 'U'),
                                  ),
                                  title: Text(
                                    user?.displayName ?? member.userId,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    user?.academicRank.label ?? 'Member',
                                  ),
                                  trailing: StatusChip(
                                    label: member.role.label,
                                    color: _roleColor(member.role, isDark),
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
                        'Linked lists may be personal or restricted for the active user.',
                  ),
                )
              else
                for (var i = 0; i < relatedLists.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ListCard(
                      workList: relatedLists[i],
                      usePeachTone: i.isOdd,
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
                for (var i = 0; i < relatedTasks.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TaskTile(
                      task: relatedTasks[i],
                      usePeachTone: i.isOdd,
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
    final isDark = theme.brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.mutedText(isDark)),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.mutedText(isDark),
              fontFeatures: AppTheme.tabularFeatures,
            ),
          ),
        ),
      ],
    );
  }
}
