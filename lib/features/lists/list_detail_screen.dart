import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/editorial_hero_widgets.dart';
import '../../core/widgets/research_flow_widgets.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/demo/demo_data.dart';
import '../../data/models/task_status.dart';
import '../../data/models/work_list.dart';
import '../../state/app_state.dart';
import '../tasks/widgets/task_tile.dart';

class ListDetailScreen extends StatefulWidget {
  const ListDetailScreen({
    super.key,
    required this.listId,
  });

  final String listId;

  @override
  State<ListDetailScreen> createState() => _ListDetailScreenState();
}

class _ListDetailScreenState extends State<ListDetailScreen> {
  bool _streamView = false;

  Future<void> _confirmDeleteList(
    BuildContext context,
    AppState appState,
    WorkList workList,
  ) async {
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete List?'),
        content: Text(
          'Delete "${workList.name}" and all tasks inside it? This cannot be undone.',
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
      appState.deleteListAndTasks(workList.id);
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
    final workList = appState.listState.listsById[widget.listId];
    final currentUser = appState.userState.currentUser;
    final isVisible = workList != null &&
        DemoData.canViewList(
          workList,
          currentUser,
          appState.userState.usersById,
          appState.listState.projectsById,
        );

    if (!isVisible) {
      return Scaffold(
        appBar: AppBar(title: const Text('List Details')),
        body: const AppEmptyState(
          icon: Icons.lock_person_outlined,
          title: 'List not accessible',
          message:
              'Personal or restricted work lists remain hidden for the active user.',
        ),
      );
    }

    final tasks = List.of(
      appState.visibleTasks.where((t) => t.listId == workList.id),
    )..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final doneCount = tasks.where((t) => t.status == TaskStatus.done).length;
    final pct = tasks.isEmpty ? 0 : ((doneCount / tasks.length) * 100).round();

    final owner = appState.userState.usersById[workList.ownerId];
    final category = appState.listState.categoriesById[workList.categoryId];
    final linkedProject = workList.projectId == null
        ? null
        : appState.visibleProjects
            .where((p) => p.id == workList.projectId)
            .firstOrNull;
    final sharedUsers = workList.sharedWithUserIds
        .map((id) => appState.userState.usersById[id]?.displayName ?? id)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(workList.name),
        actions: [
          IconButton(
            tooltip: 'Edit list',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context)
                .pushNamed(RouteNames.listEdit, arguments: workList),
          ),
          IconButton(
            tooltip: 'Delete list',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _confirmDeleteList(context, appState, workList),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context)
            .pushNamed(RouteNames.taskEdit, arguments: workList.id),
        icon: const Icon(Icons.add_task_rounded),
        label: const Text('Add Task'),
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
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusChip(
                          label: workList.type.label,
                          color: workList.type == WorkListType.personal
                              ? violet
                              : accent,
                          icon: workList.type == WorkListType.personal
                              ? Icons.lock_person_outlined
                              : Icons.groups_outlined,
                        ),
                        if (category != null)
                          StatusChip(
                            label: category.name,
                            color: category.displayColor,
                            icon: category.iconData,
                          ),
                        if (linkedProject != null)
                          ActionChip(
                            avatar: Icon(
                              Icons.workspaces_outline,
                              size: 16,
                              color: accent,
                            ),
                            label: Text('Project: ${linkedProject.name}'),
                            onPressed: () => Navigator.of(context).pushNamed(
                              RouteNames.projectDetail,
                              arguments: linkedProject.id,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      workList.description.isEmpty
                          ? 'No list description provided.'
                          : workList.description,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$doneCount of ${tasks.length} tasks complete',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: AppTheme.tabularFeatures,
                          ),
                        ),
                        Text(
                          '$pct%',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w800,
                            fontFeatures: AppTheme.tabularFeatures,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SegmentedProgressBar(
                      progress: pct,
                      segmentCount: 16,
                      height: 8,
                      activeColor:
                          pct >= 100 ? AppColors.success(isDark) : accent,
                    ),
                    const Divider(height: 24),
                    Text(
                      'Sharing & Visibility Settings',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Type: ${workList.type.label} · ${workList.visibilityLabel}',
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      'Owner: ${owner?.displayName ?? workList.ownerId} · Category: ${category?.name ?? workList.categoryId}',
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      'Explicitly shared with: ${sharedUsers.isEmpty ? 'None' : sharedUsers.join(', ')}',
                      style: theme.textTheme.bodySmall,
                    ),
                    if (workList.type == WorkListType.work)
                      Text(
                        'Senior academic rank visibility: ${workList.seniorVisibilityEnabled ? 'Enabled (Postdoc & Group Head)' : 'Disabled'}',
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppSectionHeader(
                title: 'Tasks in List (${tasks.length})',
                subtitle: _streamView
                    ? 'Connected milestone stream'
                    : 'Tap checkbox to update status',
                trailing: Wrap(
                  spacing: 6,
                  children: [
                    ChoiceChip(
                      label: const Text('Checklist'),
                      selected: !_streamView,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _streamView = false),
                    ),
                    ChoiceChip(
                      label: const Text('Stream'),
                      selected: _streamView,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _streamView = true),
                    ),
                  ],
                ),
              ),
              if (tasks.isEmpty)
                const AppEmptyState(
                  title: 'No visible tasks in this list',
                  message:
                      'Add a task to this list or check restricted-task permissions.',
                )
              else if (_streamView)
                ResearchStreamTimeline(
                  tasks: tasks,
                  projectsById: appState.listState.projectsById,
                  listsById: appState.listState.listsById,
                  usersById: appState.userState.usersById,
                  showDateOnRail: true,
                  onTaskTap: (t) => Navigator.of(context).pushNamed(
                    RouteNames.taskDetail,
                    arguments: t.id,
                  ),
                  onToggleTaskDone: (t) {
                    final nextStatus = t.status == TaskStatus.done
                        ? TaskStatus.todo
                        : TaskStatus.done;
                    appState.taskState.updateTaskStatus(
                      t.id,
                      nextStatus,
                      actorId: currentUser.id,
                    );
                  },
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: tasks.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => TaskTile(
                    task: tasks[index],
                    usePeachTone: index.isOdd,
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
