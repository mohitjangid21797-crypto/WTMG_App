import 'package:material_ui/material_ui.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../data/models/task.dart';
import '../../data/models/task_priority.dart';
import '../../data/models/task_status.dart';
import '../../state/app_state.dart';
import 'widgets/task_tile.dart';

enum MyTasksScopeTab {
  assignedToMe('Assigned'),
  assignedByMe('Created'),
  collaborations('Collaborating'),
  reviews('Reviews'),
  watched('Watched');

  const MyTasksScopeTab(this.label);
  final String label;
}

enum DeadlineFilter {
  all('All deadlines'),
  overdue('Overdue'),
  today('Due today'),
  upcoming('Upcoming');

  const DeadlineFilter(this.label);
  final String label;
}

class MyTasksScreen extends StatefulWidget {
  const MyTasksScreen({super.key});

  @override
  State<MyTasksScreen> createState() => _MyTasksScreenState();
}

class _MyTasksScreenState extends State<MyTasksScreen> {
  MyTasksScopeTab _scope = MyTasksScopeTab.assignedToMe;
  TaskStatus? _statusFilter;
  TaskPriority? _priorityFilter;
  DeadlineFilter _deadlineFilter = DeadlineFilter.all;

  List<Task> _filterTasks(AppState appState) {
    final user = appState.userState.currentUser;
    final today = DemoConstants.demoReferenceToday;
    final tasks = appState.visibleTasks.where((task) {
      switch (_scope) {
        case MyTasksScopeTab.assignedToMe:
          if (!task.assigneeIds.contains(user.id)) return false;
        case MyTasksScopeTab.assignedByMe:
          if (task.ownerId != user.id) return false;
        case MyTasksScopeTab.collaborations:
          if (!task.collaboratorIds.contains(user.id)) return false;
        case MyTasksScopeTab.reviews:
          if (!task.reviewerIds.contains(user.id)) return false;
        case MyTasksScopeTab.watched:
          if (!task.watcherIds.contains(user.id)) return false;
      }

      if (_statusFilter != null && task.status != _statusFilter) return false;
      if (_priorityFilter != null && task.priority != _priorityFilter) {
        return false;
      }

      switch (_deadlineFilter) {
        case DeadlineFilter.all:
          break;
        case DeadlineFilter.overdue:
          if (!task.isOverdue(today)) return false;
        case DeadlineFilter.today:
          if (!task.isDueToday(today)) return false;
        case DeadlineFilter.upcoming:
          if (task.isOverdue(today) || task.isDueToday(today)) return false;
      }

      return true;
    }).toList();

    tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return tasks;
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final filtered = _filterTasks(appState);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          IconButton(
            tooltip: 'Create new task',
            icon: const Icon(Icons.add_rounded),
            onPressed: () =>
                Navigator.of(context).pushNamed(RouteNames.taskEdit),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<MyTasksScopeTab>(
                  segments: MyTasksScopeTab.values
                      .map(
                        (tab) => ButtonSegment<MyTasksScopeTab>(
                          value: tab,
                          label: Text(tab.label),
                        ),
                      )
                      .toList(),
                  selected: {_scope},
                  onSelectionChanged: (selection) {
                    setState(() => _scope = selection.first);
                  },
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterDropdown<TaskStatus?>(
                      value: _statusFilter,
                      items: [
                        const DropdownMenuItem<TaskStatus?>(
                          value: null,
                          child: Text('All statuses'),
                        ),
                        ...TaskStatus.values.map(
                          (s) => DropdownMenuItem<TaskStatus?>(
                            value: s,
                            child: Text(s.label),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => _statusFilter = v),
                    ),
                    const SizedBox(width: 8),
                    _FilterDropdown<TaskPriority?>(
                      value: _priorityFilter,
                      items: [
                        const DropdownMenuItem<TaskPriority?>(
                          value: null,
                          child: Text('All priorities'),
                        ),
                        ...TaskPriority.values.map(
                          (p) => DropdownMenuItem<TaskPriority?>(
                            value: p,
                            child: Text(p.label),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => _priorityFilter = v),
                    ),
                    const SizedBox(width: 8),
                    _FilterDropdown<DeadlineFilter>(
                      value: _deadlineFilter,
                      items: DeadlineFilter.values
                          .map(
                            (d) => DropdownMenuItem<DeadlineFilter>(
                              value: d,
                              child: Text(d.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _deadlineFilter = v);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                AppEmptyState(
                  title: 'No matching tasks',
                  message:
                      'Create a new task or adjust your active filters and scope.',
                  action: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: () => Navigator.of(context)
                            .pushNamed(RouteNames.taskEdit),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('New Task'),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _statusFilter = null;
                            _priorityFilter = null;
                            _deadlineFilter = DeadlineFilter.all;
                          });
                        },
                        child: const Text('Reset Filters'),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => TaskTile(task: filtered[index]),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterDropdown<T> extends StatelessWidget {
  const _FilterDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
