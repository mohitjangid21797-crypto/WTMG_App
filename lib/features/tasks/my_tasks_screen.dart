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

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final today = DemoConstants.demoReferenceToday;
    final currentUser = appState.userState.currentUser;
    final filtered = _filterTasks(appState);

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
                        ? '${filtered.length} ${filtered.length == 1 ? 'task' : 'tasks'}'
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
                    padding: EdgeInsets.fromLTRB(
                      MediaQuery.sizeOf(context).width < 360 ? 10 : 16,
                      4,
                      MediaQuery.sizeOf(context).width < 360 ? 10 : 16,
                      88,
                    ),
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
                        // Google Calendar-like monthly view synchronized with workspace tasks
                        WeeklyCalendarCard(
                          displayMode: CalendarDisplayMode.month,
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
                        // Matching Tasks summary & create action
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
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
                                if (_selectedDate != null)
                                  TextButton.icon(
                                    onPressed: () =>
                                        setState(() => _selectedDate = null),
                                    icon: const Icon(Icons.close_rounded, size: 15),
                                    label: Text(
                                      DemoConstants.formatDate(_selectedDate!),
                                    ),
                                  ),
                              ],
                            ),
                            FilledButton.icon(
                              onPressed: () => Navigator.of(context)
                                  .pushNamed(RouteNames.taskEdit),
                              icon: const Icon(Icons.add_rounded, size: 17),
                              label: const Text('Create New Task'),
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
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppSectionHeader(
                                title: _selectedDate == null
                                    ? 'Research Stream'
                                    : DemoConstants.formatDate(_selectedDate!),
                                subtitle:
                                    '${filtered.length} chronological items',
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
