import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/editorial_hero_widgets.dart';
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

  static const List<String> _shortWeekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<EditorialDayOption> _buildWeekDays(DateTime today, List<Task> tasks) {
    return List.generate(7, (i) {
      final d = today.add(Duration(days: i - 1));
      final hasTasks = tasks.any((t) => _sameDay(t.dueDate, d));
      return EditorialDayOption(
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
                        ? 'All scheduled dates'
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
                        TealCalendarHeaderCard(
                          headerTitle: _selectedDate == null
                              ? DemoConstants.formatDate(today)
                              : DemoConstants.formatDate(_selectedDate!),
                          subtitle: '${filtered.length} matching tasks',
                          days: _buildWeekDays(today, appState.visibleTasks),
                          selectedDate: _selectedDate,
                          showAllDayOption: true,
                          onSelectDate: (d) =>
                              setState(() => _selectedDate = d),
                          ctaLabel: 'Create New Task',
                          onCtaTap: () => Navigator.of(context)
                              .pushNamed(RouteNames.taskEdit),
                        ),
                        const SizedBox(height: 16),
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
                        const SizedBox(height: 18),
                        Text(
                          _selectedDate == null
                              ? 'Schedule Timeline'
                              : DemoConstants.formatDate(_selectedDate!),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (filtered.isEmpty)
                          AppCard(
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
                        else
                          Column(
                            children: [
                              for (var i = 0; i < filtered.length; i++) ...[
                                if (i == 1) const WarmTimeRule(),
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: i == filtered.length - 1 ? 0 : 12,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        width: 48,
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.only(top: 16),
                                          child: Text(
                                            filtered[i].dueTimeLabel,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: theme.colorScheme
                                                  .onSurfaceVariant,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: TaskTile(
                                          task: filtered[i],
                                          usePeachTone: i.isEven,
                                        ),
                                      ),
                                    ],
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
