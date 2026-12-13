import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/azure_curved_layout.dart';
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
  DateTime? _selectedDate;

  static const List<String> _shortWeekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<AzureDayTile> _buildWeekDays(DateTime today, List<Task> tasks) {
    return List.generate(7, (i) {
      final d = today.add(Duration(days: i - 1));
      final hasTasks = tasks.any((t) => _sameDay(t.dueDate, d));
      return AzureDayTile(
        date: d,
        dayNumber: d.day.toString().padLeft(2, '0'),
        weekdayShort: _shortWeekdays[d.weekday - 1],
        hasTasks: hasTasks,
      );
    });
  }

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
    final theme = Theme.of(context);
    final today = DemoConstants.demoReferenceToday;
    final currentUser = appState.userState.currentUser;
    final filtered = _filterTasks(appState);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AzureCurvedTopHeader(
                    title: 'My Task',
                    subtitle: _scope.label,
                    dateLabel: _selectedDate == null
                        ? DemoConstants.formatDate(today)
                        : DemoConstants.formatDate(_selectedDate!),
                    avatarInitials: currentUser.initials,
                    avatarColor: currentUser.avatarColor,
                    onAvatarTap: () => Navigator.of(context).pushNamed(
                      RouteNames.profile,
                      arguments: currentUser.id,
                    ),
                    onAddTap: () =>
                        Navigator.of(context).pushNamed(RouteNames.taskEdit),
                    addTooltip: 'Create new task',
                    leadingAction: Navigator.of(context).canPop()
                        ? IconButton(
                            tooltip: 'Back',
                            icon: const Icon(Icons.arrow_back_ios_new_rounded),
                            onPressed: () => Navigator.of(context).pop(),
                          )
                        : IconButton(
                            tooltip: 'Search tasks',
                            icon: const Icon(Icons.search_rounded),
                            onPressed: () => Navigator.of(context)
                                .pushNamed(RouteNames.search),
                          ),
                    secondaryAction: IconButton(
                      tooltip: 'Notifications',
                      icon: Badge(
                        isLabelVisible:
                            appState.notificationState.unreadCount > 0,
                        label:
                            Text('${appState.notificationState.unreadCount}'),
                        child: const Icon(Icons.notifications_outlined),
                      ),
                      onPressed: () => Navigator.of(context)
                          .pushNamed(RouteNames.notifications),
                    ),
                    bottomChild: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AzureDateStrip(
                          days: _buildWeekDays(today, appState.visibleTasks),
                          selectedDate: _selectedDate,
                          onSelect: (d) => setState(() => _selectedDate = d),
                        ),
                        const SizedBox(height: 14),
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
                      ],
                    ),
                  ),
                  AzureCurvedSheet(
                    child: filtered.isEmpty
                        ? AppCard(
                            showShadow: true,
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
                        : IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(
                                    right: 12,
                                    top: 6,
                                    bottom: 6,
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 4,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(2),
                                        ),
                                      ),
                                      Expanded(
                                        child: Container(
                                          width: 2,
                                          color: Colors.white.withAlpha(90),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    children: [
                                      for (var i = 0; i < filtered.length; i++)
                                        Padding(
                                          padding: EdgeInsets.only(
                                            bottom:
                                                i == filtered.length - 1 ? 0 : 12,
                                          ),
                                          child: TaskTile(task: filtered[i]),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.azureBorder),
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
