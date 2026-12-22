import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/constants/member_colors.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/editorial_hero_widgets.dart';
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
    final base = MemberColors.colorForTask(task, isDark: isDark);
    return MemberColors.softTint(base, isDark: isDark);
  }

  Color _stripeAccentForTask(
    Task task,
    TaskStateCue cue,
    int index,
    bool isDark,
  ) {
    if (cue.isUrgent) return cue.color;
    return MemberColors.colorForTask(task, isDark: isDark);
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final onAccent = AppColors.onAccent(isDark);
    final visibleTasks = appState.visibleTasks;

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
    final monthYearTitle =
        '${_monthNames[_focusedMonth.month - 1]} ${_focusedMonth.year}';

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
                    leadingLine: '',
                    accentLine: 'Schedule',
                    unreadCount: appState.notificationState.unreadCount,
                    onBackTap: Navigator.of(context).canPop()
                        ? () => Navigator.of(context).pop()
                        : null,
                    onNotificationsTap: () => Navigator.of(context)
                        .pushNamed(RouteNames.notifications),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      MediaQuery.sizeOf(context).width < 360 ? 12 : 16,
                      4,
                      MediaQuery.sizeOf(context).width < 360 ? 12 : 16,
                      92,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface(isDark),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border(isDark)),
                          ),
                          padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          monthYearTitle,
                                          style: theme.textTheme.titleLarge
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -0.4,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "You've ${selectedDayTasks.length} ${selectedDayTasks.length == 1 ? 'task' : 'tasks'} today!",
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: AppColors.mutedText(isDark),
                                            fontWeight: FontWeight.w600,
                                            fontFeatures:
                                                AppTheme.tabularFeatures,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: _showMonthGrid
                                        ? 'Previous month'
                                        : 'Previous week',
                                    icon:
                                        const Icon(Icons.chevron_left_rounded),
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
                                    icon:
                                        const Icon(Icons.chevron_right_rounded),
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
                              const SizedBox(height: 12),
                              DayPillSelector(
                                days: _buildRollingWeek(
                                    _selectedDay, visibleTasks),
                                selectedDate: _selectedDay,
                                allowDeselect: false,
                                onSelectDate: (d) {
                                  if (d != null) {
                                    setState(() {
                                      _selectedDay = d;
                                      _focusedMonth =
                                          DateTime(d.year, d.month, 1);
                                    });
                                  }
                                },
                              ),
                              if (_showMonthGrid) ...[
                                const SizedBox(height: 16),
                                LayoutBuilder(
                                  builder: (context, gridConstraints) {
                                    final gridSpacing =
                                        gridConstraints.maxWidth < 360
                                            ? 3.0
                                            : 6.0;
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Row(
                                          children: [
                                            for (var i = 0;
                                                i < _weekdays.length;
                                                i++) ...[
                                              if (i > 0)
                                                SizedBox(width: gridSpacing),
                                              Expanded(
                                                child: Center(
                                                  child: FittedBox(
                                                    fit: BoxFit.scaleDown,
                                                    child: Text(
                                                      _weekdays[i],
                                                      maxLines: 1,
                                                      style: theme.textTheme
                                                          .labelSmall
                                                          ?.copyWith(
                                                        color:
                                                            AppColors.mutedText(
                                                          isDark,
                                                        ),
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        GridView.builder(
                                          padding: EdgeInsets.zero,
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemCount: leadingEmpty + daysInMonth,
                                          gridDelegate:
                                              SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 7,
                                            mainAxisSpacing: gridSpacing,
                                            crossAxisSpacing: gridSpacing,
                                            childAspectRatio: 0.86,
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
                                    final isSelected =
                                        _sameDay(date, _selectedDay);
                                    final isToday = _sameDay(date, refToday);
                                    final dotCount = dayTasks.length.clamp(0, 2);
                                    final extraDots =
                                        (dayTasks.length - 2).clamp(0, 99);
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
                                                  ? AppColors.subtleSurface(
                                                      isDark)
                                                  : Colors.transparent),
                                          borderRadius:
                                              BorderRadius.circular(12),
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
                                                fontWeight:
                                                    isSelected || isToday
                                                        ? FontWeight.w800
                                                        : FontWeight.w600,
                                                color: dayTextColor,
                                                fontFeatures:
                                                    AppTheme.tabularFeatures,
                                              ),
                                            ),
                                            if (dotCount > 0) ...[
                                              const SizedBox(height: 2),
                                              FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    for (var k = 0;
                                                        k < dotCount;
                                                        k++)
                                                      Container(
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 1.2),
                                                        width: 4.5,
                                                        height: 4.5,
                                                        decoration: BoxDecoration(
                                                          shape: BoxShape.circle,
                                                          color: isSelected
                                                              ? onAccent
                                                              : (hasUrgent &&
                                                                      k == 0
                                                                  ? AppColors
                                                                      .danger(
                                                                          isDark)
                                                                  : MemberColors
                                                                      .colorForTask(
                                                                        dayTasks[k],
                                                                        isDark:
                                                                            isDark,
                                                                      )),
                                                        ),
                                                      ),
                                                    if (extraDots > 0) ...[
                                                      const SizedBox(width: 2),
                                                      Text(
                                                        '+$extraDots',
                                                        style: TextStyle(
                                                          fontSize: 8.5,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          color: isSelected
                                                              ? onAccent
                                                              : accent,
                                                          fontFeatures: AppTheme
                                                              .tabularFeatures,
                                                        ),
                                                      ),
                                                    ],
                                                  ],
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
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _showMonthGrid
                                            ? 'Hide Month Grid'
                                            : 'Month Grid',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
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
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Daily Timeline',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Wrap(
                              spacing: 2,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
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
                                    style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    child: const Text('Today'),
                                  ),
                                TextButton.icon(
                                  onPressed: () => Navigator.of(context)
                                      .pushNamed(RouteNames.timeline),
                                  style: TextButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  icon: const Icon(
                                    Icons.view_timeline_outlined,
                                    size: 17,
                                  ),
                                  label: const Text('Timeline'),
                                ),
                                IconButton(
                                  tooltip: 'Create task on this date',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => Navigator.of(context)
                                      .pushNamed(RouteNames.taskEdit),
                                  icon: Icon(
                                    Icons.add_circle_outline_rounded,
                                    color: accent,
                                  ),
                                ),
                              ],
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
                          surfaceForTask: (t, i) =>
                              _surfaceForTask(t, i, isDark),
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
                            showShadow: false,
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
                ],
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
              showShadow: false,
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
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: stripeColor.withAlpha(isDark ? 90 : 52),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: stripeColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        task.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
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
                      Icons.more_horiz_rounded,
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
                const SizedBox(height: 9),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 13,
                          color: cue.isUrgent
                              ? cue.color
                              : AppColors.mutedText(isDark),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            task.dueTimeLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: cue.isUrgent
                                  ? cue.color
                                  : AppColors.mutedText(isDark),
                              fontWeight: FontWeight.w600,
                              fontFeatures: AppTheme.tabularFeatures,
                            ),
                          ),
                        ),
                      ],
                    ),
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
                        icon: cue.icon,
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
