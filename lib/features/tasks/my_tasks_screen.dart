import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/editorial_hero_widgets.dart';
import '../../core/widgets/research_flow_widgets.dart';
import '../../core/widgets/weekly_calendar_card.dart';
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

enum TaskGroupMode {
  time('Time Flow'),
  project('By Project'),
  status('By Status'),
  dependency('Dependencies');

  const TaskGroupMode(this.label);
  final String label;
}

class MyTasksScreen extends StatefulWidget {
  const MyTasksScreen({super.key});

  @override
  State<MyTasksScreen> createState() => _MyTasksScreenState();
}

class _MyTasksScreenState extends State<MyTasksScreen> {
  MyTasksScopeTab _scope = MyTasksScopeTab.assignedToMe;
  TaskGroupMode _groupMode = TaskGroupMode.time;
  TaskStatus? _statusFilter;
  TaskPriority? _priorityFilter;
  DeadlineFilter _deadlineFilter = DeadlineFilter.all;
  DateTime? _selectedDate;

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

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
      if (_selectedDate != null && !_sameDay(task.dueDate, _selectedDate!)) {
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

  List<({String title, String subtitle, List<Task> tasks})> _buildGroups(
    AppState appState,
    List<Task> filtered,
  ) {
    switch (_groupMode) {
      case TaskGroupMode.time:
        return [
          (
            title: _selectedDate == null
                ? 'Research Stream'
                : DemoConstants.formatDate(_selectedDate!),
            subtitle: '${filtered.length} chronological items',
            tasks: filtered,
          ),
        ];
      case TaskGroupMode.project:
        final buckets = <String, List<Task>>{};
        for (final t in filtered) {
          final key = t.projectId ?? '_unassigned';
          buckets.putIfAbsent(key, () => []).add(t);
        }
        return buckets.entries.map((entry) {
          final project = entry.key == '_unassigned'
              ? null
              : appState.listState.projectsById[entry.key];
          return (
            title: project?.name ?? 'Standalone Lists',
            subtitle: project != null
                ? '${project.progress}% complete · ${entry.value.length} tasks'
                : '${entry.value.length} unlinked tasks',
            tasks: entry.value,
          );
        }).toList();
      case TaskGroupMode.status:
        final orderedStatuses = [
          TaskStatus.blocked,
          TaskStatus.inProgress,
          TaskStatus.inReview,
          TaskStatus.todo,
          TaskStatus.done,
        ];
        final out = <({String title, String subtitle, List<Task> tasks})>[];
        for (final st in orderedStatuses) {
          final group = filtered.where((t) => t.status == st).toList();
          if (group.isNotEmpty) {
            out.add((
              title: st.label,
              subtitle: '${group.length} ${group.length == 1 ? 'task' : 'tasks'}',
              tasks: group,
            ));
          }
        }
        return out;
      case TaskGroupMode.dependency:
        final downstreamParentIds = <String>{};
        for (final t in appState.visibleTasks) {
          downstreamParentIds.addAll(t.dependencyIds);
        }
        final blockedOrLinked = filtered
            .where(
              (t) =>
                  t.dependencyIds.isNotEmpty || t.status == TaskStatus.blocked,
            )
            .toList();
        final prerequisites = filtered
            .where(
              (t) =>
                  t.dependencyIds.isEmpty &&
                  t.status != TaskStatus.blocked &&
                  downstreamParentIds.contains(t.id),
            )
            .toList();
        final independent = filtered
            .where(
              (t) =>
                  !blockedOrLinked.contains(t) && !prerequisites.contains(t),
            )
            .toList();

        final out = <({String title, String subtitle, List<Task> tasks})>[];
        if (prerequisites.isNotEmpty) {
          out.add((
            title: 'Foundation Milestones',
            subtitle: 'Other tasks depend on these completing first',
            tasks: prerequisites,
          ));
        }
        if (blockedOrLinked.isNotEmpty) {
          out.add((
            title: 'Dependent & Blocked Work',
            subtitle: 'Waiting on prerequisites or active blockers',
            tasks: blockedOrLinked,
          ));
        }
        if (independent.isNotEmpty) {
          out.add((
            title: 'Independent Tasks',
            subtitle: 'Ready to advance anytime',
            tasks: independent,
          ));
        }
        return out;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final today = DemoConstants.demoReferenceToday;
    final currentUser = appState.userState.currentUser;
    final filtered = _filterTasks(appState);
    final groups = _buildGroups(appState, filtered);

    final doneCount =
        filtered.where((t) => t.status == TaskStatus.done).length;
    final overdueOrBlockedCount = filtered
        .where((t) => t.isOverdue(today) || t.status == TaskStatus.blocked)
        .length;
    final reviewOrDueCount = filtered
        .where(
          (t) =>
              t.status != TaskStatus.done &&
              !t.isOverdue(today) &&
              t.status != TaskStatus.blocked &&
              (t.status == TaskStatus.inReview || t.isDueToday(today)),
        )
        .length;
    final activeSteadyCount = (filtered.length -
            doneCount -
            overdueOrBlockedCount -
            reviewOrDueCount)
        .clamp(0, filtered.length);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EditorialTopBar(
                    leadingLine: 'My Tasks',
                    accentLine: _scope.label,
                    subtitle: _selectedDate == null
                        ? '${filtered.length} tasks · ${_groupMode.label}'
                        : DemoConstants.formatDate(_selectedDate!),
                    avatarInitials: currentUser.initials,
                    avatarColor: currentUser.avatarColor,
                    unreadCount: appState.notificationState.unreadCount,
                    onBackTap: Navigator.of(context).canPop()
                        ? () => Navigator.of(context).pop()
                        : null,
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
                        const SizedBox(height: 8),
                        // Assigned / status filters
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: MyTasksScopeTab.values.map((tab) {
                              final selected = _scope == tab;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(tab.label),
                                  selected: selected,
                                  showCheckmark: false,
                                  onSelected: (_) =>
                                      setState(() => _scope = tab),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 10),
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
                                onChanged: (v) =>
                                    setState(() => _statusFilter = v),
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
                                onChanged: (v) =>
                                    setState(() => _priorityFilter = v),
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
                                  if (v != null) {
                                    setState(() => _deadlineFilter = v);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Google Calendar-like weekly view synchronized with workspace tasks
                        WeeklyCalendarCard(
                          tasks: appState.visibleTasks,
                          usersById: appState.userState.usersById,
                          teamMembers: appState.userState.users,
                          selectedDate: _selectedDate,
                          initialWeekAnchor: _selectedDate ?? today,
                          onSelectDate: (d) =>
                              setState(() => _selectedDate = d),
                          onOpenTask: (t) => Navigator.of(context).pushNamed(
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
                        ),
                        const SizedBox(height: 16),
                        // Group Dropdown & Matching Tasks summary
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _FilterDropdown<TaskGroupMode>(
                                  value: _groupMode,
                                  items: TaskGroupMode.values
                                      .map(
                                        (m) => DropdownMenuItem<TaskGroupMode>(
                                          value: m,
                                          child: Text('Group: ${m.label}'),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _groupMode = v);
                                    }
                                  },
                                ),
                                if (_selectedDate != null) ...[
                                  const SizedBox(width: 6),
                                  TextButton.icon(
                                    onPressed: () =>
                                        setState(() => _selectedDate = null),
                                    icon: const Icon(Icons.close_rounded, size: 15),
                                    label: Text(
                                      DemoConstants.formatDate(_selectedDate!),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${filtered.length} matching ${filtered.length == 1 ? 'task' : 'tasks'}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.mutedText(
                                          Theme.of(context).brightness ==
                                              Brightness.dark,
                                        ),
                                        fontFeatures: AppTheme.tabularFeatures,
                                      ),
                                ),
                                const SizedBox(width: 12),
                                FilledButton.icon(
                                  onPressed: () => Navigator.of(context)
                                      .pushNamed(RouteNames.taskEdit),
                                  icon: const Icon(Icons.add_rounded, size: 17),
                                  label: const Text('Create New Task'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (filtered.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          AppCard(
                            showShadow: false,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: WorkloadGauge(
                              doneCount: doneCount,
                              activeCount: activeSteadyCount,
                              reviewCount: reviewOrDueCount,
                              overdueCount: overdueOrBlockedCount,
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        if (filtered.isEmpty)
                          AppCard(
                            showShadow: false,
                            child: AppEmptyState(
                              title: 'No matching tasks',
                              message:
                                  'Create a new task or adjust your active filters and date.',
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
                                        _selectedDate = null;
                                      });
                                    },
                                    child: const Text('Reset Filters'),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else if (_groupMode == TaskGroupMode.time)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppSectionHeader(
                                title: groups.first.title,
                                subtitle: groups.first.subtitle,
                              ),
                              ResearchStreamTimeline(
                                tasks: filtered,
                                projectsById: appState.listState.projectsById,
                                listsById: appState.listState.listsById,
                                usersById: appState.userState.usersById,
                                showDateOnRail: _selectedDate == null,
                                onTaskTap: (t) =>
                                    Navigator.of(context).pushNamed(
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
                              ),
                            ],
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var g = 0; g < groups.length; g++) ...[
                                if (g > 0) const SizedBox(height: 18),
                                AppSectionHeader(
                                  title: groups[g].title,
                                  subtitle: groups[g].subtitle,
                                ),
                                for (var i = 0;
                                    i < groups[g].tasks.length;
                                    i++)
                                  Padding(
                                    padding: EdgeInsets.only(
                                      bottom: i == groups[g].tasks.length - 1
                                          ? 0
                                          : 10,
                                    ),
                                    child: TaskTile(
                                      task: groups[g].tasks[i],
                                      usePeachTone: i.isOdd,
                                    ),
                                  ),
                              ],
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
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface(isDark),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border(isDark)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          dropdownColor: AppColors.surface(isDark),
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.primaryText(isDark),
            fontWeight: FontWeight.w600,
            fontFeatures: AppTheme.tabularFeatures,
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
