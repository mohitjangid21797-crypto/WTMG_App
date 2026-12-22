import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/research_flow_widgets.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/demo/demo_data.dart';
import '../../data/models/task.dart';
import '../../data/models/task_comment.dart';
import '../../data/models/task_status.dart';
import '../../state/app_state.dart';

class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({
    super.key,
    required this.taskId,
  });

  final String taskId;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  final TextEditingController _reviewNotesController = TextEditingController();
  final TextEditingController _subtaskController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    _reviewNotesController.dispose();
    _subtaskController.dispose();
    super.dispose();
  }

  String _userNames(AppState appState, List<String> ids) {
    if (ids.isEmpty) return 'None';
    return ids
        .map((id) => appState.userState.usersById[id]?.displayName ?? id)
        .join(', ');
  }

  Future<void> _confirmDeleteTask(BuildContext context, Task task) async {
    final appState = AppStateScope.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        title: const Text('Delete Task?'),
        content: Text('Delete "${task.title}"? This action cannot be undone.'),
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
      appState.taskState.deleteTask(task.id);
      navigator.pop();
    }
  }

  Future<void> _showAddDependencyDialog(BuildContext context, Task task) async {
    final appState = AppStateScope.of(context);
    final candidates = appState.visibleTasks
        .where((t) => t.id != task.id && !task.dependencyIds.contains(t.id))
        .toList();
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No other tasks available to link.')),
      );
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        title: const Text('Link Dependency'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380, maxHeight: 340),
          child: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: candidates.length,
              itemBuilder: (_, index) {
                final candidate = candidates[index];
                return ListTile(
                  dense: true,
                  title: Text(
                    candidate.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(candidate.status.label),
                  onTap: () {
                    appState.taskState.updateTask(
                      task.copyWith(
                        dependencyIds: [...task.dependencyIds, candidate.id],
                      ),
                    );
                    Navigator.of(dialogContext).pop();
                  },
                );
              },
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddAttachmentDialog(BuildContext context, Task task) async {
    final appState = AppStateScope.of(context);
    final nameController = TextEditingController();
    final sizeController = TextEditingController(text: 'Local reference');

    final added = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        title: const Text('Add Attachment'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'File Name or Resource',
                    hintText: 'e.g., calibration_results_v2.csv',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: sizeController,
                  decoration: const InputDecoration(
                    labelText: 'Size or Note',
                    hintText: 'e.g., 1.4 MB',
                  ),
                ),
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
            child: const Text('Attach'),
          ),
        ],
      ),
    );

    if (added == true && nameController.text.trim().isNotEmpty) {
      appState.taskState.addAttachment(
        task.id,
        fileName: nameController.text.trim(),
        fileSizeLabel: sizeController.text.trim().isEmpty
            ? 'Local reference'
            : sizeController.text.trim(),
        uploadedById: appState.userState.currentUser.id,
      );
    }
    nameController.dispose();
    sizeController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final warning = AppColors.warning(isDark);
    final task = appState.taskState.taskById(widget.taskId);
    final currentUser = appState.userState.currentUser;
    final isVisible = task != null &&
        DemoData.canViewTask(
          task,
          currentUser,
          appState.listState.listsById,
          appState.userState.usersById,
          appState.listState.projectsById,
        );

    if (!isVisible) {
      return Scaffold(
        appBar: AppBar(title: const Text('Task Details')),
        body: const AppEmptyState(
          icon: Icons.lock_outline,
          title: 'Task not accessible',
          message:
              'This restricted or private task is hidden for the active user.',
        ),
      );
    }

    final list = appState.listState.listsById[task.listId];
    final project = task.projectId != null
        ? appState.listState.projectsById[task.projectId]
        : null;
    final category = appState.listState.categoriesById[task.categoryId];
    final owner = appState.userState.usersById[task.ownerId];
    final comments = appState.taskState.commentsForTask(task.id);
    final canReview = task.reviewerIds.contains(currentUser.id) ||
        task.status == TaskStatus.inReview;
    final cue = TaskStateCue.fromTask(
      task,
      DemoConstants.demoReferenceToday,
      isDark: isDark,
    );

    final upstreamTasks = task.dependencyIds
        .map((id) => appState.taskState.taskById(id))
        .whereType<Task>()
        .where(
          (t) => DemoData.canViewTask(
            t,
            currentUser,
            appState.listState.listsById,
            appState.userState.usersById,
            appState.listState.projectsById,
          ),
        )
        .toList();

    final downstreamTasks = appState.visibleTasks
        .where((t) => t.dependencyIds.contains(task.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            tooltip: 'Edit task',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).pushNamed(
              RouteNames.taskEdit,
              arguments: task,
            ),
          ),
          IconButton(
            tooltip: 'Delete task',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _confirmDeleteTask(context, task),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (task.restricted)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AppCard(
                    padding: const EdgeInsets.all(14),
                    backgroundColor: AppColors.subtleSurface(isDark),
                    borderColor: warning.withAlpha(140),
                    showShadow: false,
                    child: Row(
                      children: [
                        Icon(Icons.lock_outline, color: warning),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Restricted Task: Limited to owner, assignees, collaborators, reviewers, and watchers.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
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
                            color: AppColors.subtleSurface(isDark),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: accent.withAlpha(80),
                            ),
                          ),
                          child: Icon(
                            category?.iconData ?? Icons.task_alt_outlined,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  StatusChip(
                                    label: cue.label,
                                    color: cue.color,
                                    icon: cue.icon,
                                  ),
                                  StatusChip.fromStatus(task.status),
                                  StatusChip.fromPriority(task.priority),
                                  if (category != null)
                                    StatusChip(
                                      label: category.name,
                                      color: AppColors.violet(isDark),
                                      icon: category.iconData,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      task.description.isEmpty
                          ? 'No description provided.'
                          : task.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.mutedText(isDark),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 24,
                      runSpacing: 12,
                      children: [
                        _MetaItem(
                          label: 'Start Date',
                          value: DemoConstants.formatDate(task.startDate),
                        ),
                        _MetaItem(
                          label: 'Deadline',
                          value:
                              '${DemoConstants.formatDate(task.dueDate)} · ${task.dueTimeLabel}',
                        ),
                        _MetaItem(
                          label: 'Progress',
                          value: '${task.progress}%',
                        ),
                      ],
                    ),
                    if (list != null || project != null) ...[
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (list != null)
                            ActionChip(
                              avatar: Icon(
                                Icons.list_alt_outlined,
                                size: 16,
                                color: accent,
                              ),
                              label: Text('List: ${list.name}'),
                              onPressed: () => Navigator.of(context).pushNamed(
                                RouteNames.listDetail,
                                arguments: list.id,
                              ),
                            ),
                          if (project != null)
                            ActionChip(
                              avatar: Icon(
                                Icons.workspaces_outline,
                                size: 16,
                                color: accent,
                              ),
                              label: Text('Project: ${project.name}'),
                              onPressed: () => Navigator.of(context).pushNamed(
                                RouteNames.projectDetail,
                                arguments: project.id,
                              ),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text('Status & Progress', style: theme.textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: TaskStatus.values.map((status) {
                        final selected = task.status == status;
                        return ChoiceChip(
                          label: Text(status.label),
                          selected: selected,
                          onSelected: (_) {
                            appState.taskState.updateTaskStatus(
                              task.id,
                              status,
                              actorId: currentUser.id,
                            );
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                    Slider(
                      value: task.progress.toDouble(),
                      min: 0,
                      max: 100,
                      divisions: 20,
                      label: '${task.progress}%',
                      onChanged: (val) {
                        appState.taskState.updateTask(
                          task.copyWith(progress: val.round()),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TaskWorkflowPathCard(
                task: task,
                project: project,
                workList: list,
                downstreamCount: downstreamTasks.length,
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppSectionHeader(title: 'People & Roles'),
                    _RolePeopleRow(
                      roleLabel: 'Owner',
                      roleColor: accent,
                      userIds: [task.ownerId],
                      appState: appState,
                    ),
                    const SizedBox(height: 10),
                    _RolePeopleRow(
                      roleLabel: 'Assignees',
                      roleColor: AppColors.success(isDark),
                      userIds: task.assigneeIds,
                      appState: appState,
                    ),
                    const SizedBox(height: 10),
                    _RolePeopleRow(
                      roleLabel: 'Collaborators',
                      roleColor: AppColors.violet(isDark),
                      userIds: task.collaboratorIds,
                      appState: appState,
                    ),
                    const SizedBox(height: 10),
                    _RolePeopleRow(
                      roleLabel: 'Reviewers',
                      roleColor: warning,
                      userIds: task.reviewerIds,
                      appState: appState,
                    ),
                    const SizedBox(height: 10),
                    _RolePeopleRow(
                      roleLabel: 'Watchers',
                      roleColor: AppColors.mutedText(isDark),
                      userIds: task.watcherIds,
                      appState: appState,
                    ),
                    if (owner != null && owner.supervisorIds.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _MetaItem(
                        label: 'Owner Supervisors',
                        value: _userNames(appState, owner.supervisorIds),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSectionHeader(
                      title: 'Subtasks (${task.subtasks.length})',
                    ),
                    if (task.subtasks.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          'No subtasks yet.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.mutedText(isDark),
                          ),
                        ),
                      )
                    else
                      ...task.subtasks.map(
                        (sub) => CheckboxListTile(
                          value: sub.completed,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            sub.title,
                            style: TextStyle(
                              decoration: sub.completed
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          secondary: IconButton(
                            tooltip: 'Remove subtask',
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () => appState.taskState
                                .deleteSubtask(task.id, sub.id),
                          ),
                          onChanged: (_) => appState.taskState
                              .toggleSubtask(task.id, sub.id),
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _subtaskController,
                            decoration: const InputDecoration(
                              hintText: 'Add a subtask...',
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () {
                            if (_subtaskController.text.trim().isEmpty) return;
                            appState.taskState.addSubtask(
                              task.id,
                              _subtaskController.text,
                            );
                            _subtaskController.clear();
                          },
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Divider(color: AppColors.border(isDark)),
                    const SizedBox(height: 14),
                    DependencyPathCard(
                      task: task,
                      upstreamTasks: upstreamTasks,
                      downstreamTasks: downstreamTasks,
                      onLinkTap: () => _showAddDependencyDialog(context, task),
                      onOpenTask: (depId) => Navigator.of(context).pushNamed(
                        RouteNames.taskDetail,
                        arguments: depId,
                      ),
                      onRemoveDependency: (depId) {
                        appState.taskState.updateTask(
                          task.copyWith(
                            dependencyIds: task.dependencyIds
                                .where((id) => id != depId)
                                .toList(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              if (canReview) ...[
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppSectionHeader(
                        title: 'Review Decision',
                        subtitle:
                            'Current status: ${task.reviewDecision.label}',
                      ),
                      if (task.reviewNotes != null) ...[
                        Text(
                          'Last review note: ${task.reviewNotes}',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 10),
                      ],
                      TextField(
                        controller: _reviewNotesController,
                        decoration: const InputDecoration(
                          labelText: 'Review notes (optional)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: () {
                              appState.taskState.recordReviewDecision(
                                task.id,
                                reviewerId: currentUser.id,
                                decision: ReviewDecision.approved,
                                notes: _reviewNotesController.text,
                              );
                              _reviewNotesController.clear();
                            },
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: const Text('Approve'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              appState.taskState.recordReviewDecision(
                                task.id,
                                reviewerId: currentUser.id,
                                decision: ReviewDecision.changesRequested,
                                notes: _reviewNotesController.text,
                              );
                              _reviewNotesController.clear();
                            },
                            icon: const Icon(Icons.edit_note_rounded, size: 18),
                            label: const Text('Request Changes'),
                          ),
                          TextButton(
                            onPressed: () {
                              appState.taskState.recordReviewDecision(
                                task.id,
                                reviewerId: currentUser.id,
                                decision: ReviewDecision.rejected,
                                notes: _reviewNotesController.text,
                              );
                              _reviewNotesController.clear();
                            },
                            child: const Text('Reject'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSectionHeader(
                      title: 'Attachments (${task.attachments.length})',
                      subtitle:
                          'Track research documents and local file references.',
                      trailing: TextButton.icon(
                        onPressed: () =>
                            _showAddAttachmentDialog(context, task),
                        icon: const Icon(Icons.attach_file_rounded, size: 18),
                        label: const Text('Attach'),
                      ),
                    ),
                    if (task.attachments.isEmpty)
                      Text(
                        'No attachments on this task.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.mutedText(isDark),
                        ),
                      )
                    else
                      ...task.attachments.map(
                        (att) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.attach_file_rounded),
                          title: Text(att.fileName),
                          subtitle: Text(
                            '${att.fileSizeLabel} · Added ${att.uploadedAtLabel}',
                          ),
                          trailing: IconButton(
                            tooltip: 'Remove attachment',
                            icon: const Icon(Icons.delete_outline, size: 20),
                            onPressed: () => appState.taskState
                                .deleteAttachment(task.id, att.id),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSectionHeader(
                      title: 'Comments & Activity (${comments.length})',
                    ),
                    if (comments.isEmpty)
                      Text(
                        'No comments yet. Add one below.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.mutedText(isDark),
                        ),
                      )
                    else
                      ...comments.map((c) {
                        final author =
                            appState.userState.usersById[c.authorId];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                c.kind == TaskCommentKind.activity
                                    ? Icons.history_rounded
                                    : Icons.chat_bubble_outline_rounded,
                                size: 18,
                                color: AppColors.mutedText(isDark),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${author?.displayName ?? c.authorId} · ${DemoConstants.formatDateTime(c.createdAt)}',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        color: AppColors.mutedText(isDark),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      c.text,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _commentController,
                            decoration: const InputDecoration(
                              hintText: 'Add a comment...',
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () {
                            if (_commentController.text.trim().isEmpty) return;
                            appState.taskState.addComment(
                              task.id,
                              currentUser.id,
                              _commentController.text,
                            );
                            _commentController.clear();
                          },
                          child: const Text('Post'),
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
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.mutedText(isDark),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontFeatures: AppTheme.tabularFeatures,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _RolePeopleRow extends StatelessWidget {
  const _RolePeopleRow({
    required this.roleLabel,
    required this.roleColor,
    required this.userIds,
    required this.appState,
  });

  final String roleLabel;
  final Color roleColor;
  final List<String> userIds;
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatusChip(
          label: roleLabel,
          color: roleColor,
          icon: Icons.badge_outlined,
        ),
        const SizedBox(height: 6),
        if (userIds.isEmpty)
          Text(
            'None assigned',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.mutedText(isDark),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: userIds.map((id) {
              final person = appState.userState.usersById[id];
              return ActionChip(
                avatar: CircleAvatar(
                  backgroundColor: person?.avatarColor ?? roleColor,
                  foregroundColor: Colors.white,
                  child: Text(
                    person?.initials ?? 'U',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                label: Text(
                  person != null
                      ? '${person.displayName} · ${person.academicRank.label}'
                      : id,
                ),
                onPressed: person == null
                    ? null
                    : () => Navigator.of(context).pushNamed(
                          RouteNames.profile,
                          arguments: person.id,
                        ),
              );
            }).toList(),
          ),
      ],
    );
  }
}
