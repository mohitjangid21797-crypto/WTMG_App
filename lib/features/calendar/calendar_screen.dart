import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/editorial_hero_widgets.dart';
import '../../core/widgets/reference_cards.dart';
import '../../core/widgets/research_flow_widgets.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/app_user.dart';
import '../../data/models/project.dart';
import '../../data/models/task.dart';
import '../../data/models/task_status.dart';
import '../../data/models/work_list.dart';
import '../../state/app_state.dart';
import '../tasks/widgets/task_tile.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedMonth = DateTime(
    DemoConstants.demoReferenceToday.year,
    DemoConstants.demoReferenceToday.month,
    1,
  );
  DateTime _selectedDay = DemoConstants.demoReferenceToday;
  bool _showMonthGrid = false;

  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _fullWeekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<EditorialDayOption> _buildRollingWeek(
    DateTime centerDay,
    List<Task> tasks,
  ) {
    final start = centerDay.subtract(Duration(days: centerDay.weekday - 1));
    return List.generate(7, (i) {
      final d = start.add(Duration(days: i));
      final hasTasks = tasks.any((t) => _sameDay(t.dueDate, d));
      return EditorialDayOption(
        date: d,
        dayNumber: d.day.toString().padLeft(2, '0'),
        weekdayShort: _weekdays[d.weekday - 1],
        hasTasks: hasTasks,
      );
    });
  }

  List<AppUser> _projectMembers(Project p, Map<String, AppUser> usersById) {
    final out = <AppUser>[];
    final seen = <String>{};
    for (final m in p.members) {
      final u = usersById[m.userId];
      if (u != null && seen.add(u.id)) out.add(u);
    }
    if (out.isEmpty) {
      final owner = usersById[p.ownerId];
      if (owner != null) out.add(owner);
    }
    return out;
  }

  String _taskFooterLabel(AppState appState, Task task) {
    final list = appState.listState.listsById[task.listId];
    if (list != null && list.name.trim().isNotEmpty) return list.name;
    if (task.projectId != null) {
      final proj = appState.listState.projectsById[task.projectId];
      if (proj != null && proj.name.trim().isNotEmpty) return proj.name;
    }
    final cat = appState.listState.categoriesById[task.categoryId];
    if (cat != null && cat.name.trim().isNotEmpty) return cat.name;
    return DemoConstants.formatDate(task.dueDate);
  }

  int _parseDueHour(String label, int fallbackIndex) {
    final trimmed = label.trim().toUpperCase();
    final match = RegExp(r'(\d{1,2})(?::(\d{2}))?\s*(AM|PM)?').firstMatch(trimmed);
    if (match != null) {
      var hour = int.tryParse(match.group(1) ?? '') ?? 9;
      final meridiem = match.group(3);
      if (meridiem == 'PM' && hour < 12) hour += 12;
      if (meridiem == 'AM' && hour == 12) hour = 0;
      if (hour >= 0 && hour <= 23) return hour;
    }
    return (9 + fallbackIndex * 2).clamp(8, 20);
  }

  String _formatHourLabel(int hour) {
    if (hour == 0) return '12 AM';
    if (hour < 12) return '${hour.toString().padLeft(2, '0')} AM';
    if (hour == 12) return '12 PM';
    return '${(hour - 12).toString().padLeft(2, '0')} PM';
  }

  Color _surfaceForTask(Task task, int index, bool isDark) {
    return AppColors.surface(isDark);
  }

  Color _stripeAccentForTask(
    Task task,
    TaskStateCue cue,
    int index,
    bool isDark,
  ) {
    if (cue.isUrgent) return cue.color;
    if (task.status == TaskStatus.done) return AppColors.success(isDark);
    if (task.status == TaskStatus.inReview) return AppColors.warning(isDark);
    return AppColors.accent(isDark);
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final onAccent = AppColors.onAccent(isDark);
    final visibleTasks = appState.visibleTasks;
    final visibleProjects = appState.visibleProjects;

    final daysInMonth =
        DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final firstDay = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final leadingEmpty = firstDay.weekday - 1;

    final selectedDayTasks = List.of(
      visibleTasks.where((t) => _sameDay(t.dueDate, _selectedDay)),
    )..sort((a, b) {
        final ha = _parseDueHour(a.dueTimeLabel, 0);
        final hb = _parseDueHour(b.dueTimeLabel, 0);
        if (ha != hb) return ha.compareTo(hb);
        return a.dueDate.compareTo(b.dueDate);
      });

    final monthTasks = visibleTasks
        .where(
          (t) =>
              t.dueDate.year == _focusedMonth.year &&
              t.dueDate.month == _focusedMonth.month,
        )
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final refToday = DemoConstants.demoReferenceToday;
    final isViewingToday = _sameDay(_selectedDay, refToday) &&
        _focusedMonth.year == refToday.year &&
        _focusedMonth.month == refToday.month;

    final yearShort = (_selectedDay.year % 100).toString().padLeft(2, '0');
    final editorialDateLine1 =
        '${_monthNames[_selectedDay.month - 1]}, $yearShort';
    final editorialDateLine2 =
        '${_selectedDay.day.toString().padLeft(2, '0')}, ${_fullWeekdays[_selectedDay.weekday - 1]}';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Reference Screen 2 Centered Header Bar
                    Row(
                      children: [
                        if (Navigator.of(context).canPop())
                          CircularIconBadgeButton(
                            tooltip: 'Back',
                            icon: Icons.chevron_left_rounded,
                            onTap: () => Navigator.of(context).pop(),
                          )
                        else
                          const SizedBox(width: 42),
                        Expanded(
                          child: Text(
                            'Schedule',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryText(isDark),
                            ),
                          ),
                        ),
                        CircularIconBadgeButton(
                          tooltip: 'Notifications',
                          icon: Icons.notifications_none_rounded,
                          showDot: appState.notificationState.unreadCount > 0,
                          onTap: () => Navigator.of(context)
                              .pushNamed(RouteNames.notifications),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Large Two-Line Editorial Date + Calendar Toggle Icon
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                editorialDateLine1,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w500,
                                  height: 1.12,
                                  letterSpacing: -0.6,
                                  color: AppColors.primaryText(isDark),
                                ),
                              ),
                              Text(
                                editorialDateLine2,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w600,
                                  height: 1.14,
                                  letterSpacing: -0.6,
                                  color: AppColors.primaryText(isDark),
                                  fontFeatures: AppTheme.tabularFeatures,
                                ),
                              ),
                            ],
                          ),
                        ),
                        CircularIconBadgeButton(
                          tooltip: _showMonthGrid
                              ? 'Hide Month Grid'
                              : 'Show Month Grid',
                          icon: Icons.calendar_today_outlined,
                          iconSize: 18,
                          onTap: () => setState(
                            () => _showMonthGrid = !_showMonthGrid,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Compact Week Strip & Collapsible Month Grid Card
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface(isDark),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.border(isDark)),
                        boxShadow: isDark
                            ? [
                                BoxShadow(
                                  color: Colors.black.withAlpha(65),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ]
                            : [
                                BoxShadow(
                                  color: AppColors.navyPrimary.withAlpha(10),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                      ),
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${selectedDayTasks.length} ${selectedDayTasks.length == 1 ? 'task' : 'tasks'} scheduled',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.mutedText(isDark),
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: AppTheme.tabularFeatures,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: _showMonthGrid
                                    ? 'Previous month'
                                    : 'Previous week',
                                icon: const Icon(Icons.chevron_left_rounded),
                                onPressed: () => setState(() {
                                  if (_showMonthGrid) {
                                    _focusedMonth = DateTime(
                                      _focusedMonth.year,
                                      _focusedMonth.month - 1,
                                      1,
                                    );
                                  } else {
                                    _selectedDay = _selectedDay
                                        .subtract(const Duration(days: 7));
                                    _focusedMonth = DateTime(
                                      _selectedDay.year,
                                      _selectedDay.month,
                                      1,
                                    );
                                  }
                                }),
                              ),
                              IconButton(
                                tooltip: _showMonthGrid
                                    ? 'Next month'
                                    : 'Next week',
                                icon: const Icon(Icons.chevron_right_rounded),
                                onPressed: () => setState(() {
                                  if (_showMonthGrid) {
                                    _focusedMonth = DateTime(
                                      _focusedMonth.year,
                                      _focusedMonth.month + 1,
                                      1,
                                    );
                                  } else {
                                    _selectedDay = _selectedDay
                                        .add(const Duration(days: 7));
                                    _focusedMonth = DateTime(
                                      _selectedDay.year,
                                      _selectedDay.month,
                                      1,
                                    );
                                  }
                                }),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          DayPillSelector(
                            days:
                                _buildRollingWeek(_selectedDay, visibleTasks),
                            selectedDate: _selectedDay,
                            allowDeselect: false,
                            onSelectDate: (d) {
                              if (d != null) {
                                setState(() {
                                  _selectedDay = d;
                                  _focusedMonth = DateTime(d.year, d.month, 1);
                                });
                              }
                            },
                          ),
                          if (_showMonthGrid) ...[
                            const SizedBox(height: 16),
                            Row(
                              children: _weekdays
                                  .map(
                                    (d) => Expanded(
                                      child: Center(
                                        child: Text(
                                          d,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: AppColors.mutedText(isDark),
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 8),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: leadingEmpty + daysInMonth,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 7,
                                mainAxisSpacing: 6,
                                crossAxisSpacing: 6,
                                childAspectRatio: 0.9,
                              ),
                              itemBuilder: (context, index) {
                                if (index < leadingEmpty) {
                                  return const SizedBox.shrink();
                                }
                                final dayNum = index - leadingEmpty + 1;
                                final date = DateTime(
                                  _focusedMonth.year,
                                  _focusedMonth.month,
                                  dayNum,
                                );
                                final dayTasks = visibleTasks
                                    .where((t) => _sameDay(t.dueDate, date))
                                    .toList();
                                final isSelected = _sameDay(date, _selectedDay);
                                final isToday = _sameDay(date, refToday);
                                final hasUrgent = dayTasks.any(
                                  (t) =>
                                      t.status == TaskStatus.blocked ||
                                      t.isOverdue(refToday),
                                );
                                final dayTextColor = isSelected
                                    ? onAccent
                                    : AppColors.primaryText(isDark);

                                return InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () =>
                                      setState(() => _selectedDay = date),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? accent
                                          : (isToday
                                              ? AppColors.subtleSurface(isDark)
                                              : Colors.transparent),
                                      borderRadius: BorderRadius.circular(12),
                                      border: isToday && !isSelected
                                          ? Border.all(
                                              color: accent,
                                              width: 1.3,
                                            )
                                          : null,
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '$dayNum',
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                            fontWeight: isSelected || isToday
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                            color: dayTextColor,
                                            fontFeatures:
                                                AppTheme.tabularFeatures,
                                          ),
                                        ),
                                        if (dayTasks.isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Container(
                                            width: 4.5,
                                            height: 4.5,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: isSelected
                                                  ? AppColors.emeraldProgress
                                                  : (hasUrgent
                                                      ? AppColors.danger(isDark)
                                                      : accent),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                          const SizedBox(height: 4),
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => setState(
                              () => _showMonthGrid = !_showMonthGrid,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _showMonthGrid
                                        ? 'Hide Month Grid'
                                        : 'Month Grid',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: accent,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    _showMonthGrid
                                        ? Icons.keyboard_arrow_up_rounded
                                        : Icons.keyboard_arrow_down_rounded,
                                    size: 18,
                                    color: accent,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Reference Screen 2 Mixed-Width Bento Cards (Full-Width Project + 2-Col Tasks)
                    if (visibleProjects.isNotEmpty || selectedDayTasks.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      if (visibleProjects.isNotEmpty)
                        CompactProjectProgressCard(
                          project: visibleProjects.first,
                          members: _projectMembers(
                            visibleProjects.first,
                            appState.userState.usersById,
                          ),
                          onTap: () => Navigator.of(context).pushNamed(
                            RouteNames.projectDetail,
                            arguments: visibleProjects.first.id,
                          ),
                        ),
                      if (selectedDayTasks.isNotEmpty) ...[
                        if (visibleProjects.isNotEmpty)
                          const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: CompactMeetingTaskCard(
                                task: selectedDayTasks.first,
                                footerLabel: _taskFooterLabel(
                                  appState,
                                  selectedDayTasks.first,
                                ),
                                onTap: () => Navigator.of(context).pushNamed(
                                  RouteNames.taskDetail,
                                  arguments: selectedDayTasks.first.id,
                                ),
                              ),
                            ),
                            if (selectedDayTasks.length > 1) ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: CompactMeetingTaskCard(
                                  task: selectedDayTasks[1],
                                  footerLabel: _taskFooterLabel(
                                    appState,
                                    selectedDayTasks[1],
                                  ),
                                  onTap: () => Navigator.of(context).pushNamed(
                                    RouteNames.taskDetail,
                                    arguments: selectedDayTasks[1].id,
                                  ),
                                ),
                              ),
                            ] else
                              const Expanded(child: SizedBox.shrink()),
                          ],
                        ),
                      ],
                      if (visibleProjects.length > 1) ...[
                        const SizedBox(height: 12),
                        CompactProjectProgressCard(
                          project: visibleProjects[1],
                          members: _projectMembers(
                            visibleProjects[1],
                            appState.userState.usersById,
                          ),
                          onTap: () => Navigator.of(context).pushNamed(
                            RouteNames.projectDetail,
                            arguments: visibleProjects[1].id,
                          ),
                        ),
                      ],
                    ],

                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Daily Timeline',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (!isViewingToday)
                          TextButton(
                            onPressed: () => setState(() {
                              _selectedDay = refToday;
                              _focusedMonth = DateTime(
                                refToday.year,
                                refToday.month,
                                1,
                              );
                            }),
                            child: const Text('Today'),
                          ),
                        TextButton.icon(
                          onPressed: () => Navigator.of(context)
                              .pushNamed(RouteNames.timeline),
                          icon: const Icon(
                            Icons.view_timeline_outlined,
                            size: 17,
                          ),
                          label: const Text('Timeline'),
                        ),
                        IconButton(
                          tooltip: 'Create task on this date',
                          onPressed: () => Navigator.of(context)
                              .pushNamed(RouteNames.taskEdit),
                          icon: Icon(
                            Icons.add_circle_outline_rounded,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _HourlyDayTimeline(
                      tasks: selectedDayTasks,
                      today: refToday,
                      projectsById: appState.listState.projectsById,
                      listsById: appState.listState.listsById,
                      usersById: appState.userState.usersById,
                      parseHour: _parseDueHour,
                      formatHour: _formatHourLabel,
                      surfaceForTask: (t, i) => _surfaceForTask(t, i, isDark),
                      stripeForTask: (t, cue, i) =>
                          _stripeAccentForTask(t, cue, i, isDark),
                      onTaskTap: (t) => Navigator.of(context).pushNamed(
                        RouteNames.taskDetail,
                        arguments: t.id,
                      ),
                      onCreateTaskTap: () => Navigator.of(context)
                          .pushNamed(RouteNames.taskEdit),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'All Deadlines in ${_monthNames[_focusedMonth.month - 1]} (${monthTasks.length})',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (monthTasks.isEmpty)
                      const AppCard(
                        showShadow: true,
                        child: AppEmptyState(
                          icon: Icons.calendar_today_outlined,
                          title: 'No deadlines in this month',
                          message:
                              'Switch months to inspect other scheduled tasks.',
                        ),
                      )
                    else
                      ...List.generate(
                        monthTasks.length,
                        (i) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: TaskTile(
                            task: monthTasks[i],
                            usePeachTone: i.isOdd,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HourlyDayTimeline extends StatelessWidget {
  const _HourlyDayTimeline({
    required this.tasks,
    required this.today,
    required this.projectsById,
    required this.listsById,
    required this.usersById,
    required this.parseHour,
    required this.formatHour,
    required this.surfaceForTask,
    required this.stripeForTask,
    required this.onTaskTap,
    required this.onCreateTaskTap,
  });

  final List<Task> tasks;
  final DateTime today;
  final Map<String, Project> projectsById;
  final Map<String, WorkList> listsById;
  final Map<String, AppUser> usersById;
  final int Function(String label, int fallbackIndex) parseHour;
  final String Function(int hour) formatHour;
  final Color Function(Task task, int index) surfaceForTask;
  final Color Function(Task task, TaskStateCue cue, int index) stripeForTask;
  final ValueChanged<Task> onTaskTap;
  final VoidCallback onCreateTaskTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final currentHour = now.hour.clamp(8, 20);

    final tasksByHour = <int, List<(Task, int)>>{};
    var minHour = 8;
    var maxHour = 17;

    for (var i = 0; i < tasks.length; i++) {
      final t = tasks[i];
      final h = parseHour(t.dueTimeLabel, i);
      tasksByHour.putIfAbsent(h, () => []).add((t, i));
      if (h < minHour) minHour = h;
      if (h > maxHour) maxHour = h;
    }
    if (currentHour < minHour) minHour = currentHour;
    if (currentHour > maxHour) maxHour = currentHour;

    final hours = [for (var h = minHour; h <= maxHour; h++) h];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tasks.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: AppCard(
              showShadow: true,
              child: AppEmptyState(
                icon: Icons.event_available_outlined,
                title: 'No deadlines on this date',
                message:
                    'Tap a date above or create a new research milestone for this day.',
                action: FilledButton.icon(
                  onPressed: onCreateTaskTap,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('New Task'),
                ),
              ),
            ),
          ),
        for (final hour in hours) ...[
          _HourSlotRow(
            hourLabel: formatHour(hour),
            slotItems: tasksByHour[hour] ?? const [],
            today: today,
            projectsById: projectsById,
            listsById: listsById,
            usersById: usersById,
            surfaceForTask: surfaceForTask,
            stripeForTask: stripeForTask,
            onTaskTap: onTaskTap,
          ),
          if (hour == currentHour) const WarmTimeRule(),
        ],
      ],
    );
  }
}

class _HourSlotRow extends StatelessWidget {
  const _HourSlotRow({
    required this.hourLabel,
    required this.slotItems,
    required this.today,
    required this.projectsById,
    required this.listsById,
    required this.usersById,
    required this.surfaceForTask,
    required this.stripeForTask,
    required this.onTaskTap,
  });

  final String hourLabel;
  final List<(Task, int)> slotItems;
  final DateTime today;
  final Map<String, Project> projectsById;
  final Map<String, WorkList> listsById;
  final Map<String, AppUser> usersById;
  final Color Function(Task task, int index) surfaceForTask;
  final Color Function(Task task, TaskStateCue cue, int index) stripeForTask;
  final ValueChanged<Task> onTaskTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dividerColor = AppColors.border(isDark);

    return Padding(
      padding: EdgeInsets.only(bottom: slotItems.isEmpty ? 2 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 50,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                hourLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.mutedText(isDark),
                  fontWeight: FontWeight.w600,
                  fontFeatures: AppTheme.tabularFeatures,
                ),
              ),
            ),
          ),
          Expanded(
            child: slotItems.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Container(height: 1, color: dividerColor),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var j = 0; j < slotItems.length; j++)
                        Builder(
                          builder: (context) {
                            final task = slotItems[j].$1;
                            final idx = slotItems[j].$2;
                            final cue = TaskStateCue.fromTask(
                              task,
                              today,
                              isDark: isDark,
                            );
                            return _TimelineTaskBlock(
                              task: task,
                              cue: cue,
                              surfaceColor: surfaceForTask(task, idx),
                              stripeColor: stripeForTask(task, cue, idx),
                              project: task.projectId != null
                                  ? projectsById[task.projectId]
                                  : null,
                              workList: listsById[task.listId],
                              assignees: task.assigneeIds
                                  .map((id) => usersById[id])
                                  .whereType<AppUser>()
                                  .toList(),
                              marginBottom: j == slotItems.length - 1 ? 0 : 8,
                              onTap: () => onTaskTap(task),
                            );
                          },
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _TimelineTaskBlock extends StatelessWidget {
  const _TimelineTaskBlock({
    required this.task,
    required this.cue,
    required this.surfaceColor,
    required this.stripeColor,
    this.project,
    this.workList,
    required this.assignees,
    required this.marginBottom,
    required this.onTap,
  });

  final Task task;
  final TaskStateCue cue;
  final Color surfaceColor;
  final Color stripeColor;
  final Project? project;
  final WorkList? workList;
  final List<AppUser> assignees;
  final double marginBottom;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final contextLine = [
      ?project?.name,
      ?workList?.name,
    ].join(' · ');

    return Container(
      margin: EdgeInsets.only(bottom: marginBottom),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border(isDark),
          width: 1,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(65),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: AppColors.navyPrimary.withAlpha(8),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(top: 5, right: 8),
                      decoration: BoxDecoration(
                        color: stripeColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        task.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                          color: AppColors.primaryText(isDark),
                          decoration: task.status == TaskStatus.done
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.more_vert_rounded,
                      size: 18,
                      color: AppColors.mutedText(isDark),
                    ),
                  ],
                ),
                if (contextLine.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Text(
                      contextLine,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText(isDark),
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      task.dueTimeLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cue.isUrgent
                            ? cue.color
                            : AppColors.mutedText(isDark),
                        fontWeight: FontWeight.w700,
                        fontFeatures: AppTheme.tabularFeatures,
                      ),
                    ),
                    const Spacer(),
                    if (assignees.isNotEmpty)
                      UserAvatarStack(
                        users: assignees,
                        maxVisible: 3,
                        radius: 10.5,
                        backgroundColor: surfaceColor,
                      )
                    else
                      StatusChip(
                        label: cue.label,
                        color: cue.color,
                        useDot: true,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
