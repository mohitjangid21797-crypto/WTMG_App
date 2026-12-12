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

  @override
  void dispose() {
    _commentController.dispose();
    _reviewNotesController.dispose();
    super.dispose();
  }

  String _userNames(AppState appState, List<String> ids) {
    if (ids.isEmpty) return 'None';
    return ids
        .map((id) => appState.userState.usersById[id]?.displayName ?? id)
        .join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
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
              'This restricted or private demo task is hidden for the active simulated role.',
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

    return Scaffold(
      appBar: AppBar(
        title: Text('Task ${task.id}'),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 4),
            child: DemoDataBadge(compact: true),
          ),
          IconButton(
            tooltip: 'Edit task',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context)
                .pushNamed(RouteNames.taskEdit, arguments: task),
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
                    backgroundColor:
                        theme.colorScheme.tertiaryContainer.withAlpha(70),
                    child: Row(
                      children: [
                        Icon(
                          Icons.lock_outline,
                          color: theme.colorScheme.tertiary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Restricted Task: Limited to owner, assignees, collaborators, reviewers, and watchers. Admin roles do not grant automatic access.',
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
                    Text(
                      task.title,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusChip.fromStatus(task.status),
                        StatusChip.fromPriority(task.priority),
                        if (category != null)
                          Chip(
                            label: Text(category.name),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      task.description.isEmpty
                          ? 'No description provided.'
                          : task.description,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const Divider(height: 28),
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
                              avatar: const Icon(
                                Icons.list_alt_outlined,
                                size: 16,
                              ),
                              label: Text('List: ${list.name}'),
                              onPressed: () => Navigator.of(context).pushNamed(
                                RouteNames.listDetail,
                                arguments: list.id,
                              ),
                            ),
                          if (project != null)
                            ActionChip(
                              avatar: const Icon(
                                Icons.workspaces_outline,
                                size: 16,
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
                        appState.taskState
                            .updateTask(task.copyWith(progress: val.round()));
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppSectionHeader(title: 'People & Roles'),
                    _MetaItem(
                      label: 'Owner',
                      value: owner?.displayName ?? task.ownerId,
                    ),
                    const SizedBox(height: 8),
                    _MetaItem(
                      label: 'Assignees',
                      value: _userNames(appState, task.assigneeIds),
                    ),
                    const SizedBox(height: 8),
                    _MetaItem(
                      label: 'Collaborators',
                      value: _userNames(appState, task.collaboratorIds),
                    ),
                    const SizedBox(height: 8),
                    _MetaItem(
                      label: 'Reviewers',
                      value: _userNames(appState, task.reviewerIds),
                    ),
                    const SizedBox(height: 8),
                    _MetaItem(
                      label: 'Watchers',
                      value: _userNames(appState, task.watcherIds),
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
                      title:
                          'Subtasks (${task.subtasks.where((s) => s.completed).length}/${task.subtasks.length})',
                    ),
                    if (task.subtasks.isEmpty)
                      Text(
                        'No subtasks defined for this task.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    else
                      ...task.subtasks.map(
                        (sub) => CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: sub.completed,
                          title: Text(
                            sub.title,
                            style: TextStyle(
                              decoration: sub.completed
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          onChanged: (_) =>
                              appState.taskState.toggleSubtask(task.id, sub.id),
                        ),
                      ),
                    if (task.dependencyIds.isNotEmpty) ...[
                      const Divider(height: 24),
                      const AppSectionHeader(title: 'Dependencies'),
                      Wrap(
                        spacing: 8,
                        children: task.dependencyIds.map((depId) {
                          final dep = appState.taskState.taskById(depId);
                          return ActionChip(
                            avatar: const Icon(Icons.link, size: 16),
                            label: Text(
                              dep != null ? '${dep.id}: ${dep.title}' : depId,
                            ),
                            onPressed: () => Navigator.of(context).pushNamed(
                              RouteNames.taskDetail,
                              arguments: depId,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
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
                          labelText: 'Review notes (optional demo note)',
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
                    const AppSectionHeader(
                      title: 'Attachments (Demo-Only Rows)',
                      subtitle:
                          'File upload and expiring download links are not connected in this frontend demo.',
                    ),
                    if (task.attachments.isEmpty)
                      Text(
                        'No demo attachments on this task.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    else
                      ...task.attachments.map(
                        (att) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.attach_file_rounded),
                          title: Text(att.fileName),
                          subtitle: Text(
                            '${att.fileSizeLabel} · Uploaded ${att.uploadedAtLabel}',
                          ),
                          trailing: TextButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Not connected in this frontend demo — private file download requires backend API.',
                                  ),
                                ),
                              );
                            },
                            child: const Text('Demo Row'),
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
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    else
                      ...comments.map((c) {
                        final author = appState.userState.usersById[c.authorId];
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
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${author?.displayName ?? c.authorId} · ${DemoConstants.formatDateTime(c.createdAt)}',
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(c.text, style: theme.textTheme.bodyMedium),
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
                              hintText: 'Add a local demo comment...',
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(value, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
