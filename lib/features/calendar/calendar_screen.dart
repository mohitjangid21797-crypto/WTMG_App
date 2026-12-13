import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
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

  /// Parses hour (0–23) from strings such as `"09:30"`, `"14:00"`, `"1:30 PM"`.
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
    if (hour < 12) return '$hour AM';
    if (hour == 12) return '12 PM';
    return '${hour - 12} PM';
  }

  Color _timelineAccentColor(Task task, int index, DateTime today) {
    if (task.status == TaskStatus.done) return AppColors.successGreen;
    if (task.status == TaskStatus.blocked || task.isOverdue(today)) {
      return AppColors.dangerRed;
    }
    if (task.status == TaskStatus.inReview) return AppColors.violetAccent;
    switch (index % 3) {
      case 0:
        return AppColors.successGreen;
      case 1:
        return AppColors.violetAccent;
      default:
        return AppColors.warningAmber;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentUser = appState.userState.currentUser;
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

    final selectedWeekday = _weekdays[_selectedDay.weekday - 1];
    final selectedDateHeader =
        '$selectedWeekday, ${_selectedDay.day.toString().padLeft(2, '0')} ${_monthNames[_selectedDay.month - 1]} ${_selectedDay.year}';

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
                    leadingLine: 'Schedule',
                    accentLine: 'Calendar',
                    subtitle: '${monthTasks.length} deadlines this month',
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
                        // Dark Screen-3 horizontal day selector card with expandable Month Grid
                        Container(
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurface : Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant
                                  .withAlpha(isDark ? 210 : 150),
                            ),
                            boxShadow: isDark
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withAlpha(80),
                                      blurRadius: 18,
                                      offset: const Offset(0, 8),
                                    ),
                                  ]
                                : null,
                          ),
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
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
                                          selectedDateHeader,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 17,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${selectedDayTasks.length} scheduled · ${_monthNames[_focusedMonth.month - 1]} ${_focusedMonth.year}',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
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
                              const SizedBox(height: 12),
                              DayPillSelector(
                                days:
                                    _buildRollingWeek(_selectedDay, visibleTasks),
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
                                Row(
                                  children: _weekdays
                                      .map(
                                        (d) => Expanded(
                                          child: Center(
                                            child: Text(
                                              d,
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                color: theme.colorScheme
                                                    .onSurfaceVariant,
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
                                    final isSelected =
                                        _sameDay(date, _selectedDay);
                                    final isToday = _sameDay(date, refToday);
                                    final hasUrgent = dayTasks.any(
                                      (t) =>
                                          t.status == TaskStatus.blocked ||
                                          t.isOverdue(refToday),
                                    );
                                    final dayTextColor = isSelected
                                        ? Colors.white
                                        : (isDark
                                            ? Colors.white
                                            : AppColors.charcoalInk);

                                    return InkWell(
                                      borderRadius: BorderRadius.circular(18),
                                      onTap: () =>
                                          setState(() => _selectedDay = date),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: isSelected
                                              ? AppColors.cyanButtonGradient
                                              : null,
                                          color: isSelected
                                              ? null
                                              : (isToday
                                                  ? AppColors.cyanSoft
                                                  : Colors.transparent),
                                          shape: BoxShape.circle,
                                          border: isToday && !isSelected
                                              ? Border.all(
                                                  color: AppColors.cyanPrimary,
                                                  width: 1.4,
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
                                              ),
                                            ),
                                            if (dayTasks.isNotEmpty) ...[
                                              const SizedBox(height: 2),
                                              FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    for (var d = 0;
                                                        d <
                                                            dayTasks.length
                                                                .clamp(1, 2);
                                                        d++)
                                                      Container(
                                                        width: 4,
                                                        height: 4,
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                          horizontal: 1,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          shape: BoxShape.circle,
                                                          color: isSelected
                                                              ? Colors.white
                                                              : (hasUrgent &&
                                                                      d == 0
                                                                  ? AppColors
                                                                      .dangerRed
                                                                  : AppColors
                                                                      .cyanPrimary),
                                                        ),
                                                      ),
                                                    if (dayTasks.length > 2)
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(
                                                          left: 1.5,
                                                        ),
                                                        child: Text(
                                                          '+${dayTasks.length - 2}',
                                                          style: TextStyle(
                                                            fontSize: 8,
                                                            height: 1,
                                                            fontWeight:
                                                                FontWeight.w800,
                                                            color: isSelected
                                                                ? Colors.white
                                                                : AppColors
                                                                    .cyanPrimary,
                                                          ),
                                                        ),
                                                      ),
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
                              const SizedBox(height: 4),
                              InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => setState(
                                  () => _showMonthGrid = !_showMonthGrid,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _showMonthGrid
                                            ? 'Hide Month Grid'
                                            : 'Month Grid',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        _showMonthGrid
                                            ? Icons.keyboard_arrow_up_rounded
                                            : Icons.keyboard_arrow_down_rounded,
                                        size: 18,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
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
                              icon: const Icon(
                                Icons.add_circle_outline_rounded,
                                color: AppColors.cyanPrimary,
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
                          accentForTask: _timelineAccentColor,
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
                            color: isDark ? Colors.white : AppColors.tealDeep,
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chronological hourly timeline matching Screen 3 of the dark cyan reference:
/// hour rail on the left, subtle horizontal grid dividers, glowing cyan WarmTimeRule
/// at the current hour, and dark rounded task blocks with 4px left-edge accents.
class _HourlyDayTimeline extends StatelessWidget {
  const _HourlyDayTimeline({
    required this.tasks,
    required this.today,
    required this.projectsById,
    required this.listsById,
    required this.usersById,
    required this.parseHour,
    required this.formatHour,
    required this.accentForTask,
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
  final Color Function(Task task, int index, DateTime today) accentForTask;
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
                    'Tap a date pill above or create a new research milestone for this day.',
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
            accentForTask: accentForTask,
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
    required this.accentForTask,
    required this.onTaskTap,
  });

  final String hourLabel;
  final List<(Task, int)> slotItems;
  final DateTime today;
  final Map<String, Project> projectsById;
  final Map<String, WorkList> listsById;
  final Map<String, AppUser> usersById;
  final Color Function(Task task, int index, DateTime today) accentForTask;
  final ValueChanged<Task> onTaskTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dividerColor = theme.colorScheme.outlineVariant
        .withAlpha(isDark ? 120 : 140);

    return Padding(
      padding: EdgeInsets.only(bottom: slotItems.isEmpty ? 2 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                hourLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Expanded(
            child: slotItems.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 17),
                    child: Container(height: 1, color: dividerColor),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var j = 0; j < slotItems.length; j++)
                        _TimelineTaskBlock(
                          task: slotItems[j].$1,
                          accent: accentForTask(
                            slotItems[j].$1,
                            slotItems[j].$2,
                            today,
                          ),
                          today: today,
                          project: slotItems[j].$1.projectId != null
                              ? projectsById[slotItems[j].$1.projectId]
                              : null,
                          workList: listsById[slotItems[j].$1.listId],
                          assignees: slotItems[j]
                              .$1
                              .assigneeIds
                              .map((id) => usersById[id])
                              .whereType<AppUser>()
                              .toList(),
                          marginBottom: j == slotItems.length - 1 ? 0 : 8,
                          onTap: () => onTaskTap(slotItems[j].$1),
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
    required this.accent,
    required this.today,
    this.project,
    this.workList,
    required this.assignees,
    required this.marginBottom,
    required this.onTap,
  });

  final Task task;
  final Color accent;
  final DateTime today;
  final Project? project;
  final WorkList? workList;
  final List<AppUser> assignees;
  final double marginBottom;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cue = TaskStateCue.fromTask(task, today);
    final cardSurface = isDark ? AppColors.darkSurfaceSubtle : Colors.white;

    return Container(
      margin: EdgeInsets.only(bottom: marginBottom),
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withAlpha(isDark ? 200 : 150),
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(65),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 4, color: accent),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                task.title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.charcoalInk,
                                  decoration: task.status == TaskStatus.done
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.more_horiz_rounded,
                              size: 18,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Due ${task.dueTimeLabel}'
                          '${project != null ? ' · ${project!.name}' : ''}'
                          '${workList != null ? ' · ${workList!.name}' : ''}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (task.description.trim().isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            task.description.trim(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontSize: 12,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            if (assignees.isNotEmpty)
                              UserAvatarStack(
                                users: assignees,
                                maxVisible: 3,
                                radius: 10.5,
                                backgroundColor: cardSurface,
                              )
                            else
                              StatusChip(
                                label: cue.label,
                                color: cue.color,
                                icon: cue.icon,
                              ),
                            const Spacer(),
                            StatusChip.fromPriority(task.priority),
                          ],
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
    );
  }
}
