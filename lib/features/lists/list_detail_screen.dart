import 'package:flutter/material.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../data/demo/demo_data.dart';
import '../../data/models/work_list.dart';
import '../../state/app_state.dart';
import '../tasks/widgets/task_tile.dart';

class ListDetailScreen extends StatelessWidget {
  const ListDetailScreen({
    super.key,
    required this.listId,
  });

  final String listId;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final workList = appState.listState.listsById[listId];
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
              'Personal or restricted work lists remain hidden for the active simulated role.',
        ),
      );
    }

    final tasks =
        appState.visibleTasks.where((t) => t.listId == workList.id).toList();
    final owner = appState.userState.usersById[workList.ownerId];
    final category = appState.listState.categoriesById[workList.categoryId];
    final sharedUsers = workList.sharedWithUserIds
        .map((id) => appState.userState.usersById[id]?.displayName ?? id)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(workList.name),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 4),
            child: DemoDataBadge(compact: true),
          ),
          IconButton(
            tooltip: 'Edit list',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context)
                .pushNamed(RouteNames.listEdit, arguments: workList),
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
                    Text(
                      workList.description,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const Divider(height: 24),
                    Text(
                      'Demo Sharing & Visibility Settings',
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
              ),
              if (tasks.isEmpty)
                const AppEmptyState(
                  title: 'No visible tasks in this list',
                  message:
                      'Add a task to this list or check restricted-task permissions.',
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: tasks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => TaskTile(task: tasks[index]),
                ),
              const SizedBox(height: 72),
            ],
          ),
        ),
      ),
    );
  }
}
