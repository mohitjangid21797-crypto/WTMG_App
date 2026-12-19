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
import '../../core/widgets/reference_cards.dart';
import '../../core/widgets/research_flow_widgets.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/demo/demo_data.dart';
import '../../data/models/app_user.dart';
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

  Future<void> _showAddMemberDialog(BuildContext context, Task task) async {
    final appState = AppStateScope.of(context);
    final candidates = appState.userState.users
        .where((u) => !task.assigneeIds.contains(u.id))
        .toList();
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All workspace members are already assigned.')),
      );
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Member'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380, maxHeight: 340),
          child: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: candidates.length,
              itemBuilder: (_, idx) {
                final user = candidates[idx];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: user.avatarColor,
                    foregroundColor: Colors.white,
                    child: Text(user.initials),
                  ),
                  title: Text(user.displayName),
                  subtitle: Text(user.academicRank.label),
                  onTap: () {
                    appState.taskState.updateTask(
                      task.copyWith(
                        assigneeIds: [...task.assigneeIds, user.id],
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

  Future<void> _showTaskMenu(BuildContext context, Task task) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text(
                'Edit Task',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                Navigator.of(context)
                    .pushNamed(RouteNames.taskEdit, arguments: task);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_add_outlined),
              title: const Text(
                'Add Member',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _showAddMemberDialog(context, task);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline_rounded,
                color: AppColors.danger(
                  Theme.of(context).brightness == Brightness.dark,
                ),
              ),
              title: Text(
                'Delete Task',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.danger(
                    Theme.of(context).brightness == Brightness.dark,
                  ),
                ),
              ),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _confirmDeleteTask(context, task);
              },
            ),
          ],
        ),
      ),
    );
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
        title: const Text('Add Attachment'),
        content: Column(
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
    final onAccent = AppColors.onAccent(isDark);
    final warning = AppColors.warning(isDark);
    final success = AppColors.progress(isDark);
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
    final isDone = task.status == TaskStatus.done;

    final memberIds = <String>{
      task.ownerId,
      ...task.assigneeIds,
      ...task.collaboratorIds,
      ...task.reviewerIds,
    }.toList();
    final members = memberIds
        .map((id) => appState.userState.usersById[id])
        .whereType<AppUser>()
        .toList();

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
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: ContentWidth(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Reference Screen 3 Centered Header Bar
                      Row(
                        children: [
                          CircularIconBadgeButton(
                            tooltip: 'Back',
                            icon: Icons.chevron_left_rounded,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          Expanded(
                            child: Text(
                              'Task Details',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          CircularIconBadgeButton(
                            tooltip: 'Task options',
                            icon: Icons.more_vert_rounded,
                            onTap: () => _showTaskMenu(context, task),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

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

                      // Reference Screen 3 Hero Card
                      AppCard(
                        borderRadius: 22,
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                PriorityDotBadge(priority: task.priority),
                                const Spacer(),
                                GestureDetector(
                                  onTap: () => _showTaskMenu(context, task),
                                  child: Icon(
                                    Icons.more_vert_rounded,
                                    size: 19,
                                    color: AppColors.primaryText(isDark),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              task.title,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              task.description.isEmpty
                                  ? 'No description provided.'
                                  : task.description,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.mutedText(isDark),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Progress',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.mutedText(isDark),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${task.progress}%',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.primaryText(isDark),
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: AppTheme.tabularFeatures,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SegmentedProgressBar(
                              progress: task.progress,
                              height: 7,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Reference Screen 3 Members (N) Row
                      Text(
                        'Members (${members.length})',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(99),
                              onTap: () => _showAddMemberDialog(context, task),
                              child: Container(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 8, 8, 8),
                                decoration: BoxDecoration(
                                  color: AppColors.subtleSurface(isDark),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Add more member',
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: AppColors.mutedText(isDark),
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: AppColors.surface(isDark),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.border(isDark),
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.add_rounded,
                                        size: 18,
                                        color: AppColors.primaryText(isDark),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (members.isNotEmpty) ...[
                            const SizedBox(width: 12),
                            UserAvatarStack(
                              users: members,
                              maxVisible: 3,
                              radius: 17,
                              backgroundColor: AppColors.canvas(isDark),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Reference Screen 3 Task Progress Checklist (Subtasks)
                      Text(
                        'Task Progress',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (task.subtasks.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            'No checklist steps yet. Add subtasks below to track completion.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.mutedText(isDark),
                            ),
                          ),
                        )
                      else
                        ...task.subtasks.map(
                          (sub) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => appState.taskState
                                  .toggleSubtask(task.id, sub.id),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 6,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      sub.completed
                                          ? Icons.check_circle_rounded
                                          : Icons.radio_button_unchecked_rounded,
                                      size: 24,
                                      color: sub.completed
                                          ? success
                                          : AppColors.mutedText(isDark),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        sub.title,
                                        style:
                                            theme.textTheme.bodyLarge?.copyWith(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w500,
                                          decoration: sub.completed
                                              ? TextDecoration.lineThrough
                                              : null,
                                          color: sub.completed
                                              ? AppColors.mutedText(isDark)
                                              : AppColors.primaryText(isDark),
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Remove subtask',
                                      icon: Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: AppColors.mutedText(isDark),
                                      ),
                                      onPressed: () => appState.taskState
                                          .deleteSubtask(task.id, sub.id),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _subtaskController,
                              decoration: const InputDecoration(
                                hintText: 'Add a checklist step...',
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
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

                      const SizedBox(height: 22),

                      // Status, Dates & Linked Context (Preserved WTMG Features)
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 24,
                              runSpacing: 12,
                              children: [
                                _MetaItem(
                                  label: 'Start Date',
                                  value:
                                      DemoConstants.formatDate(task.startDate),
                                ),
                                _MetaItem(
                                  label: 'Deadline',
                                  value:
                                      '${DemoConstants.formatDate(task.dueDate)} · ${task.dueTimeLabel}',
                                ),
                                if (category != null)
                                  _MetaItem(
                                    label: 'Category',
                                    value: category.name,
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
                                      onPressed: () =>
                                          Navigator.of(context).pushNamed(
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
                                      onPressed: () =>
                                          Navigator.of(context).pushNamed(
                                        RouteNames.projectDetail,
                                        arguments: project.id,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 16),
                            Text(
                              'Status & Progress',
                              style: theme.textTheme.labelLarge,
                            ),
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
                            if (owner != null &&
                                owner.supervisorIds.isNotEmpty) ...[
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
                        child: DependencyPathCard(
                          task: task,
                          upstreamTasks: upstreamTasks,
                          downstreamTasks: downstreamTasks,
                          onLinkTap: () =>
                              _showAddDependencyDialog(context, task),
                          onOpenTask: (depId) =>
                              Navigator.of(context).pushNamed(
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
                                    icon: const Icon(Icons.check_rounded,
                                        size: 18),
                                    label: const Text('Approve'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      appState.taskState.recordReviewDecision(
                                        task.id,
                                        reviewerId: currentUser.id,
                                        decision:
                                            ReviewDecision.changesRequested,
                                        notes: _reviewNotesController.text,
                                      );
                                      _reviewNotesController.clear();
                                    },
                                    icon: const Icon(Icons.edit_note_rounded,
                                        size: 18),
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
                                icon: const Icon(Icons.attach_file_rounded,
                                    size: 18),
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
                                  leading:
                                      const Icon(Icons.attach_file_rounded),
                                  title: Text(att.fileName),
                                  subtitle: Text(
                                    '${att.fileSizeLabel} · Added ${att.uploadedAtLabel}',
                                  ),
                                  trailing: IconButton(
                                    tooltip: 'Remove attachment',
                                    icon: const Icon(Icons.delete_outline,
                                        size: 20),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        c.kind == TaskCommentKind.activity
                                            ? Icons.history_rounded
                                            : Icons
                                                .chat_bubble_outline_rounded,
                                        size: 18,
                                        color: AppColors.mutedText(isDark),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${author?.displayName ?? c.authorId} · ${DemoConstants.formatDateTime(c.createdAt)}',
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                color:
                                                    AppColors.mutedText(isDark),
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
                                    if (_commentController.text
                                        .trim()
                                        .isEmpty) {
                                      return;
                                    }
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
            ),

            // Reference Screen 3 Bottom Floating "Set As Done" Pill Bar
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                child: Material(
                  color: AppColors.surface(isDark),
                  borderRadius: BorderRadius.circular(99),
                  elevation: 0,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(99),
                    onTap: () {
                      appState.taskState.updateTaskStatus(
                        task.id,
                        isDone ? TaskStatus.todo : TaskStatus.done,
                        actorId: currentUser.id,
                      );
                    },
                    child: Container(
                      height: 62,
                      padding: const EdgeInsets.fromLTRB(22, 6, 7, 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: AppColors.border(isDark)),
                        boxShadow: [
                          BoxShadow(
                            color: (isDark
                                    ? Colors.black
                                    : AppColors.navyPrimary)
                                .withAlpha(isDark ? 95 : 18),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              isDone ? 'Reopen Task' : 'Set As Done',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryText(isDark),
                              ),
                            ),
                          ),
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: isDone ? success : accent,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isDone
                                  ? Icons.replay_rounded
                                  : Icons.check_rounded,
                              color: isDone ? Colors.white : onAccent,
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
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
          useDot: true,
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
