import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../data/models/app_user.dart';
import '../../data/models/task.dart';
import '../../data/models/task_status.dart';
import '../constants/app_colors.dart';
import '../constants/demo_constants.dart';
import '../constants/member_colors.dart';
import 'app_card.dart';
import 'status_chip.dart';

/// Display layout for [WeeklyCalendarCard].
enum CalendarDisplayMode {
  /// Compact 7-day Monday–Sunday week view (default).
  week,

  /// Full Monday–Sunday month grid with subdued leading and trailing dates.
  month,
}

/// Google Calendar-inspired calendar view synchronized directly with
/// existing workspace tasks and member color coding.
/// Defaults to [CalendarDisplayMode.week] so existing callers remain unchanged.
class WeeklyCalendarCard extends StatefulWidget {
  const WeeklyCalendarCard({
    super.key,
    required this.tasks,
    required this.usersById,
    required this.teamMembers,
    this.selectedDate,
    this.onSelectDate,
    this.onOpenTask,
    this.onToggleTaskDone,
    this.initialWeekAnchor,
    this.showHeaderLegend = true,
    this.displayMode = CalendarDisplayMode.week,
  });

  final List<Task> tasks;
  final Map<String, AppUser> usersById;
  final List<AppUser> teamMembers;
  final DateTime? selectedDate;
  final ValueChanged<DateTime?>? onSelectDate;
  final ValueChanged<Task>? onOpenTask;
  final ValueChanged<Task>? onToggleTaskDone;
  final DateTime? initialWeekAnchor;
  final bool showHeaderLegend;
  final CalendarDisplayMode displayMode;

  @override
  State<WeeklyCalendarCard> createState() => _WeeklyCalendarCardState();
}

class _WeeklyCalendarCardState extends State<WeeklyCalendarCard> {
  late DateTime _weekStart;
  late DateTime _focusedMonth;

  static const List<String> _weekdaysShort = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _monthNamesShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _monthNamesFull = [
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

  static DateTime _startOfWeek(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    return normalized.subtract(Duration(days: normalized.weekday - 1));
  }

  static DateTime _startOfMonth(DateTime date) =>
      DateTime(date.year, date.month, 1);

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool _sameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  static int _sortMinutes(String dueTimeLabel) {
    final upper = dueTimeLabel.trim().toUpperCase();
    final match =
        RegExp(r'(\d{1,2})(?::(\d{2}))?\s*(AM|PM)?').firstMatch(upper);
    if (match == null) return 9 * 60;
    var hour = int.tryParse(match.group(1) ?? '') ?? 9;
    final minute = int.tryParse(match.group(2) ?? '') ?? 0;
    final meridiem = match.group(3);
    if (meridiem == 'PM' && hour < 12) hour += 12;
    if (meridiem == 'AM' && hour == 12) hour = 0;
    return (hour.clamp(0, 23) * 60) + minute.clamp(0, 59);
  }

  @override
  void initState() {
    super.initState();
    final anchor =
        widget.initialWeekAnchor ?? widget.selectedDate ?? DateTime.now();
    _weekStart = _startOfWeek(anchor);
    _focusedMonth = _startOfMonth(anchor);
  }

  @override
  void didUpdateWidget(covariant WeeklyCalendarCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedDate != null &&
        widget.selectedDate != oldWidget.selectedDate) {
      final selWeek = _startOfWeek(widget.selectedDate!);
      if (!_sameDay(selWeek, _weekStart)) {
        _weekStart = selWeek;
      }
      final selMonth = _startOfMonth(widget.selectedDate!);
      if (!_sameMonth(selMonth, _focusedMonth)) {
        _focusedMonth = selMonth;
      }
    }
  }

  String _weekRangeLabel(List<DateTime> days) {
    final first = days.first;
    final last = days.last;
    final firstMonth = _monthNamesShort[first.month - 1];
    final lastMonth = _monthNamesShort[last.month - 1];
    if (first.year != last.year) {
      return '$firstMonth ${first.day}, ${first.year} – $lastMonth ${last.day}, ${last.year}';
    }
    if (first.month != last.month) {
      return '$firstMonth ${first.day} – $lastMonth ${last.day}, ${first.year}';
    }
    return '$firstMonth ${first.day}–${last.day}, ${first.year}';
  }

  String _monthLabel(DateTime month) =>
      '${_monthNamesFull[month.month - 1]} ${month.year}';

  List<DateTime> _buildMonthGridDays(DateTime month) {
    final firstOfMonth = DateTime(month.year, month.month, 1);
    final leadingDays = firstOfMonth.weekday - 1; // Monday = 0, Sunday = 6
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final totalCells = ((leadingDays + daysInMonth + 6) ~/ 7) * 7;
    return List.generate(
      totalCells,
      (i) => DateTime(month.year, month.month, 1 - leadingDays + i),
    );
  }

  List<Task> _sortedTasksForDay(DateTime day) {
    return widget.tasks.where((t) => _sameDay(t.dueDate, day)).toList()
      ..sort(
        (a, b) =>
            _sortMinutes(a.dueTimeLabel).compareTo(_sortMinutes(b.dueTimeLabel)),
      );
  }

  void _goToPrevious() {
    setState(() {
      if (widget.displayMode == CalendarDisplayMode.month) {
        _focusedMonth =
            DateTime(_focusedMonth.year, _focusedMonth.month - 1, 1);
      } else {
        _weekStart = _weekStart.subtract(const Duration(days: 7));
      }
    });
  }

  void _goToNext() {
    setState(() {
      if (widget.displayMode == CalendarDisplayMode.month) {
        _focusedMonth =
            DateTime(_focusedMonth.year, _focusedMonth.month + 1, 1);
      } else {
        _weekStart = _weekStart.add(const Duration(days: 7));
      }
    });
  }

  void _goToToday() {
    final today = DateTime.now();
    setState(() {
      _weekStart = _startOfWeek(today);
      _focusedMonth = _startOfMonth(today);
    });
    widget.onSelectDate?.call(DateTime(today.year, today.month, today.day));
  }

  void _showEventDetails(BuildContext context, Task task) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final memberColor = MemberColors.colorForTask(task, isDark: isDark);
    final statusColor = MemberColors.statusColor(task.status, isDark: isDark);
    final statusIcon = MemberColors.statusIcon(task.status);
    final assignees = task.assigneeIds
        .map((id) => widget.usersById[id])
        .whereType<AppUser>()
        .toList();
    final owner = widget.usersById[task.ownerId];
    final isDone = task.status == TaskStatus.done;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            24 + MediaQuery.viewInsetsOf(sheetCtx).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(right: 10, top: 8),
                    decoration: BoxDecoration(
                      color: memberColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            decoration:
                                isDone ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 15,
                              color: AppColors.mutedText(isDark),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${DemoConstants.formatDate(task.dueDate)} · ${task.dueTimeLabel}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.mutedText(isDark),
                                fontWeight: FontWeight.w600,
                                fontFeatures: AppTheme.tabularFeatures,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusChip(
                    label: task.status.label,
                    color: statusColor,
                    icon: statusIcon,
                  ),
                  StatusChip.fromPriority(task.priority),
                  if (task.restricted)
                    StatusChip(
                      label: 'Restricted',
                      color: AppColors.warning(isDark),
                      icon: Icons.lock_outline_rounded,
                    ),
                ],
              ),
              if (task.description.trim().isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  task.description.trim(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.primaryText(isDark),
                    height: 1.45,
                  ),
                ),
              ],
              if (assignees.isNotEmpty || owner != null) ...[
                const SizedBox(height: 14),
                Text(
                  assignees.isNotEmpty ? 'Assigned To' : 'Owner',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.mutedText(isDark),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (assignees.isNotEmpty)
                      ...assignees.map((u) {
                        final uColor =
                            MemberColors.colorForUserId(u.id, isDark: isDark);
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: MemberColors.softTint(
                              uColor,
                              isDark: isDark,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: uColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                u.displayName,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryText(isDark),
                                ),
                              ),
                            ],
                          ),
                        );
                      })
                    else if (owner != null)
                      Text(
                        owner.displayName,
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final toggleButton = widget.onToggleTaskDone != null
                      ? OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            widget.onToggleTaskDone!(task);
                          },
                          icon: Icon(
                            isDone
                                ? Icons.replay_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 18,
                          ),
                          label: Text(isDone ? 'Reopen' : 'Mark Done'),
                        )
                      : null;
                  final openButton = widget.onOpenTask != null
                      ? FilledButton.icon(
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            widget.onOpenTask!(task);
                          },
                          icon: const Icon(Icons.open_in_new_rounded, size: 18),
                          label: const Text('Open Task'),
                        )
                      : null;

                  if (toggleButton != null &&
                      openButton != null &&
                      constraints.maxWidth < 300) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        openButton,
                        const SizedBox(height: 8),
                        toggleButton,
                      ],
                    );
                  }

                  return Row(
                    children: [
                      if (toggleButton != null) ...[
                        Expanded(child: toggleButton),
                        if (openButton != null) const SizedBox(width: 10),
                      ],
                      if (openButton != null) Expanded(child: openButton),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final onAccent = AppColors.onAccent(isDark);
    final primaryInk = AppColors.primaryText(isDark);
    final muted = AppColors.mutedText(isDark);
    final border = AppColors.border(isDark);

    final isMonthMode = widget.displayMode == CalendarDisplayMode.month;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = isMonthMode
        ? _buildMonthGridDays(_focusedMonth)
        : List.generate(7, (i) => _weekStart.add(Duration(days: i)));

    final tasksByDay = <int, List<Task>>{};
    for (var i = 0; i < days.length; i++) {
      tasksByDay[i] = _sortedTasksForDay(days[i]);
    }

    final totalInView = isMonthMode
        ? widget.tasks.where((t) => _sameMonth(t.dueDate, _focusedMonth)).length
        : tasksByDay.values.fold<int>(0, (sum, list) => sum + list.length);
    final isCurrentView = isMonthMode
        ? _sameMonth(_focusedMonth, today)
        : days.any((d) => _sameDay(d, today));
    final headerTitle =
        isMonthMode ? _monthLabel(_focusedMonth) : _weekRangeLabel(days);
    final headerSubtitle = isMonthMode
        ? '$totalInView ${totalInView == 1 ? 'event' : 'events'} scheduled this month'
        : '$totalInView ${totalInView == 1 ? 'event' : 'events'} scheduled this week';

    return LayoutBuilder(
      builder: (context, cardConstraints) {
        final isTinyCard = cardConstraints.maxWidth < 400;

        return AppCard(
          padding: EdgeInsets.all(isTinyCard ? 10 : 16),
          borderRadius: 16,
          showShadow: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header controls: Title + range + Prev / Today / Next
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.elevatedSurface(isDark),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: border),
                        ),
                        child: Icon(
                          isMonthMode
                              ? Icons.calendar_month_rounded
                              : Icons.calendar_view_week_rounded,
                          size: 18,
                          color: accent,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              headerTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: primaryInk,
                                fontFeatures: AppTheme.tabularFeatures,
                              ),
                            ),
                            Text(
                              headerSubtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: muted,
                                fontFeatures: AppTheme.tabularFeatures,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: _goToToday,
                        style: OutlinedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          side: BorderSide(
                            color: isCurrentView ? border : accent,
                          ),
                          foregroundColor: isCurrentView ? primaryInk : accent,
                        ),
                        child: const Text(
                          'Today',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      IconButton(
                        tooltip:
                            isMonthMode ? 'Previous month' : 'Previous week',
                        visualDensity: VisualDensity.compact,
                        onPressed: _goToPrevious,
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      IconButton(
                        tooltip: isMonthMode ? 'Next month' : 'Next week',
                        visualDensity: VisualDensity.compact,
                        onPressed: _goToNext,
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                      if (widget.selectedDate != null &&
                          widget.onSelectDate != null)
                        TextButton(
                          onPressed: () => widget.onSelectDate!(null),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: const Text('All'),
                        ),
                    ],
                  ),
                ],
              ),
              if (widget.showHeaderLegend && widget.teamMembers.isNotEmpty) ...[
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final member in widget.teamMembers.take(8)) ...[
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: MemberColors.colorForUserId(
                                    member.id,
                                    isDark: isDark,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                member.displayName,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              // 7 equal-width Monday–Sunday columns measured INSIDE the grid border
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: border),
                ),
                clipBehavior: Clip.antiAlias,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final colWidth = constraints.maxWidth / 7;

                    return isMonthMode
                        ? _buildMonthGrid(
                            context: context,
                            days: days,
                            tasksByDay: tasksByDay,
                            today: today,
                            colWidth: colWidth,
                            isDark: isDark,
                            accent: accent,
                            onAccent: onAccent,
                            primaryInk: primaryInk,
                            muted: muted,
                            border: border,
                          )
                        : _buildWeekGrid(
                            context: context,
                            days: days,
                            tasksByDay: tasksByDay,
                            today: today,
                            colWidth: colWidth,
                            isDark: isDark,
                            accent: accent,
                            onAccent: onAccent,
                            primaryInk: primaryInk,
                            muted: muted,
                            border: border,
                          );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWeekGrid({
    required BuildContext context,
    required List<DateTime> days,
    required Map<int, List<Task>> tasksByDay,
    required DateTime today,
    required double colWidth,
    required bool isDark,
    required Color accent,
    required Color onAccent,
    required Color primaryInk,
    required Color muted,
    required Color border,
  }) {
    final isCompact = colWidth < 76;
    final isUltraCompact = colWidth < 50;
    const shortTwoLetter = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Weekday + Date headers (7 equal Expanded columns)
        Row(
          children: List.generate(7, (i) {
            final day = days[i];
            final isToday = _sameDay(day, today);
            final isSelected = widget.selectedDate != null &&
                _sameDay(day, widget.selectedDate!);
            final label = isUltraCompact
                ? shortTwoLetter[i]
                : _weekdaysShort[i].toUpperCase();
            return Expanded(
              child: Material(
                color: isSelected && !isToday
                    ? AppColors.elevatedSurface(isDark)
                    : Colors.transparent,
                child: InkWell(
                  onTap: widget.onSelectDate == null
                      ? null
                      : () {
                          if (isSelected) {
                            widget.onSelectDate!(null);
                          } else {
                            widget.onSelectDate!(day);
                          }
                        },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: isCompact ? 6 : 8,
                      horizontal: isCompact ? 1 : 2,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        left: i == 0
                            ? BorderSide.none
                            : BorderSide(color: border, width: 0.8),
                        bottom: BorderSide(
                          color: isToday || isSelected ? accent : border,
                          width: isToday || isSelected ? 2 : 1,
                        ),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: isUltraCompact ? 9.5 : 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: isUltraCompact ? 0.1 : 0.4,
                              color: isToday ? accent : muted,
                            ),
                          ),
                        ),
                        SizedBox(height: isCompact ? 4 : 5),
                        Container(
                          width: isCompact ? 24 : 30,
                          height: isCompact ? 24 : 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isToday
                                ? accent
                                : (isSelected
                                    ? accent.withAlpha(isDark ? 65 : 32)
                                    : Colors.transparent),
                            shape: BoxShape.circle,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${day.day}',
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: isCompact ? 11.5 : 13.5,
                                fontWeight: FontWeight.w800,
                                color: isToday
                                    ? onAccent
                                    : (isSelected ? accent : primaryInk),
                                fontFeatures: AppTheme.tabularFeatures,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        // Event columns (same 7 equal Expanded columns)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List.generate(7, (i) {
              final day = days[i];
              final isToday = _sameDay(day, today);
              final isSelected = widget.selectedDate != null &&
                  _sameDay(day, widget.selectedDate!);
              final dayTasks = tasksByDay[i] ?? const [];
              const maxCompactEvents = 3;
              final shownCompactTasks =
                  dayTasks.take(maxCompactEvents).toList();
              final remainingCompactCount =
                  dayTasks.length - shownCompactTasks.length;

              return Expanded(
                child: Container(
                  constraints: BoxConstraints(minHeight: isCompact ? 80 : 112),
                  padding: isCompact
                      ? const EdgeInsets.fromLTRB(2.5, 4, 2.5, 4)
                      : const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isToday
                        ? accent.withAlpha(isDark ? 16 : 10)
                        : (isSelected
                            ? AppColors.subtleSurface(isDark)
                            : Colors.transparent),
                    border: Border(
                      left: i == 0
                          ? BorderSide.none
                          : BorderSide(color: border, width: 0.8),
                    ),
                  ),
                  child: dayTasks.isEmpty
                      ? Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              '—',
                              style: TextStyle(
                                fontSize: 11,
                                color: muted.withAlpha(110),
                              ),
                            ),
                          ),
                        )
                      : (isCompact
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final task in shownCompactTasks)
                                  _MonthCompactEventPill(
                                    task: task,
                                    isDark: isDark,
                                    showTitle: !isUltraCompact,
                                    onTap: () =>
                                        _showEventDetails(context, task),
                                  ),
                                if (remainingCompactCount > 0)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 1),
                                    child: Text(
                                      '+$remainingCompactCount',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 8.5,
                                        fontWeight: FontWeight.w800,
                                        color: accent,
                                        fontFeatures: AppTheme.tabularFeatures,
                                      ),
                                    ),
                                  ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final task in dayTasks)
                                  _WeeklyEventChip(
                                    task: task,
                                    isDark: isDark,
                                    assignee: task.assigneeIds.isNotEmpty
                                        ? widget
                                            .usersById[task.assigneeIds.first]
                                        : widget.usersById[task.ownerId],
                                    onTap: () =>
                                        _showEventDetails(context, task),
                                  ),
                              ],
                            )),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthGrid({
    required BuildContext context,
    required List<DateTime> days,
    required Map<int, List<Task>> tasksByDay,
    required DateTime today,
    required double colWidth,
    required bool isDark,
    required Color accent,
    required Color onAccent,
    required Color primaryInk,
    required Color muted,
    required Color border,
  }) {
    final weekCount = days.length ~/ 7;
    final isCompact = colWidth < 76;
    final isUltraCompact = colWidth < 50;
    final outsideMonthBg = isDark
        ? AppColors.darkCanvas.withAlpha(110)
        : AppColors.lightCanvas.withAlpha(185);
    const shortTwoLetter = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Monday through Sunday header row (7 equal Expanded columns)
        Row(
          children: List.generate(7, (i) {
            final label = isUltraCompact
                ? shortTwoLetter[i]
                : _weekdaysShort[i].toUpperCase();
            return Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(
                  vertical: isCompact ? 7 : 9,
                  horizontal: isCompact ? 1 : 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.subtleSurface(isDark),
                  border: Border(
                    bottom: BorderSide(color: border, width: 1),
                    left: i == 0
                        ? BorderSide.none
                        : BorderSide(color: border, width: 0.8),
                  ),
                ),
                alignment: Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: isUltraCompact ? 9.5 : 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: isUltraCompact ? 0.1 : 0.4,
                      color: muted,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        // Week rows filling the complete month grid (same 7 equal Expanded columns)
        for (var row = 0; row < weekCount; row++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(7, (col) {
                final cellIndex = row * 7 + col;
                final day = days[cellIndex];
                final isInMonth = _sameMonth(day, _focusedMonth);
                final isToday = _sameDay(day, today);
                final isSelected = widget.selectedDate != null &&
                    _sameDay(day, widget.selectedDate!);
                final dayTasks = tasksByDay[cellIndex] ?? const [];
                final showMonthTag = !isCompact &&
                    (day.day == 1 || (!isInMonth && cellIndex == 0));
                final dayLabel = showMonthTag
                    ? '${_monthNamesShort[day.month - 1]} ${day.day}'
                    : '${day.day}';

                final Color cellBg;
                if (isToday) {
                  cellBg = accent.withAlpha(isDark ? 18 : 11);
                } else if (isSelected) {
                  cellBg = AppColors.elevatedSurface(isDark);
                } else if (!isInMonth) {
                  cellBg = outsideMonthBg;
                } else {
                  cellBg = Colors.transparent;
                }

                final Color dayNumberColor;
                if (isToday) {
                  dayNumberColor = onAccent;
                } else if (isSelected) {
                  dayNumberColor = accent;
                } else if (!isInMonth) {
                  dayNumberColor = muted.withAlpha(isDark ? 130 : 145);
                } else {
                  dayNumberColor = primaryInk;
                }

                const maxCompactEvents = 3;
                final shownCompactTasks =
                    dayTasks.take(maxCompactEvents).toList();
                final remainingCompactCount =
                    dayTasks.length - shownCompactTasks.length;

                return Expanded(
                  child: Material(
                    color: cellBg,
                    child: InkWell(
                      onTap: widget.onSelectDate == null
                          ? null
                          : () {
                              if (isSelected) {
                                widget.onSelectDate!(null);
                              } else {
                                widget.onSelectDate!(day);
                              }
                            },
                      child: Container(
                        constraints: BoxConstraints(
                          minHeight: isCompact ? 68 : 94,
                        ),
                        padding: isCompact
                            ? const EdgeInsets.fromLTRB(2.5, 3.5, 2.5, 3.5)
                            : const EdgeInsets.fromLTRB(5, 5, 5, 4),
                        decoration: BoxDecoration(
                          border: Border(
                            top: row == 0
                                ? BorderSide.none
                                : BorderSide(color: border, width: 0.8),
                            left: col == 0
                                ? BorderSide.none
                                : BorderSide(color: border, width: 0.8),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: isCompact
                                  ? Alignment.center
                                  : Alignment.centerLeft,
                              child: showMonthTag
                                  ? Container(
                                      height: 26,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isToday
                                            ? accent
                                            : (isSelected
                                                ? accent.withAlpha(
                                                    isDark ? 65 : 32,
                                                  )
                                                : Colors.transparent),
                                        borderRadius: BorderRadius.circular(13),
                                      ),
                                      child: Center(
                                        widthFactor: 1,
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            dayLabel,
                                            maxLines: 1,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: isToday || isSelected
                                                  ? FontWeight.w800
                                                  : (isInMonth
                                                      ? FontWeight.w600
                                                      : FontWeight.w500),
                                              color: dayNumberColor,
                                              fontFeatures:
                                                  AppTheme.tabularFeatures,
                                            ),
                                          ),
                                        ),
                                      ),
                                    )
                                  : Container(
                                      width: isCompact ? 22 : 26,
                                      height: isCompact ? 22 : 26,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: isToday
                                            ? accent
                                            : (isSelected
                                                ? accent.withAlpha(
                                                    isDark ? 65 : 32,
                                                  )
                                                : Colors.transparent),
                                        shape: BoxShape.circle,
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          dayLabel,
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontSize: isCompact ? 10.5 : 12,
                                            fontWeight: isToday || isSelected
                                                ? FontWeight.w800
                                                : (isInMonth
                                                    ? FontWeight.w600
                                                    : FontWeight.w500),
                                            color: dayNumberColor,
                                            fontFeatures:
                                                AppTheme.tabularFeatures,
                                          ),
                                        ),
                                      ),
                                    ),
                            ),
                            if (dayTasks.isNotEmpty) ...[
                              SizedBox(height: isCompact ? 3 : 4),
                              Opacity(
                                opacity: isInMonth ? 1.0 : 0.6,
                                child: isCompact
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          for (final task in shownCompactTasks)
                                            _MonthCompactEventPill(
                                              task: task,
                                              isDark: isDark,
                                              showTitle: !isUltraCompact,
                                              onTap: () => _showEventDetails(
                                                context,
                                                task,
                                              ),
                                            ),
                                          if (remainingCompactCount > 0)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 1,
                                              ),
                                              child: Text(
                                                '+$remainingCompactCount',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 8.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: accent,
                                                  fontFeatures:
                                                      AppTheme.tabularFeatures,
                                                ),
                                              ),
                                            ),
                                        ],
                                      )
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          for (final task in dayTasks)
                                            _WeeklyEventChip(
                                              task: task,
                                              isDark: isDark,
                                              assignee:
                                                  task.assigneeIds.isNotEmpty
                                                      ? widget.usersById[
                                                          task.assigneeIds.first]
                                                      : widget.usersById[
                                                          task.ownerId],
                                              onTap: () => _showEventDetails(
                                                context,
                                                task,
                                              ),
                                            ),
                                        ],
                                      ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}

class _MonthCompactEventPill extends StatelessWidget {
  const _MonthCompactEventPill({
    required this.task,
    required this.isDark,
    required this.showTitle,
    required this.onTap,
  });

  final Task task;
  final bool isDark;
  final bool showTitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = MemberColors.colorForTask(task, isDark: isDark);
    final isDone = task.status == TaskStatus.done;

    return Padding(
      padding: const EdgeInsets.only(bottom: 2.5),
      child: Tooltip(
        message: '${task.title} (${task.dueTimeLabel})',
        child: Material(
          color: showTitle ? MemberColors.softTint(color, isDark: isDark) : color,
          borderRadius: BorderRadius.circular(3.5),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(3.5),
            child: showTitle
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3.5),
                      border: Border(
                        left: BorderSide(color: color, width: 2),
                      ),
                    ),
                    child: Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                        color: AppColors.primaryText(isDark),
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  )
                : SizedBox(
                    height: 6,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: isDone ? color.withAlpha(130) : color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _WeeklyEventChip extends StatelessWidget {
  const _WeeklyEventChip({
    required this.task,
    required this.isDark,
    required this.assignee,
    required this.onTap,
  });

  final Task task;
  final bool isDark;
  final AppUser? assignee;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = MemberColors.colorForTask(task, isDark: isDark);
    final statusColor = MemberColors.statusColor(task.status, isDark: isDark);
    final isDone = task.status == TaskStatus.done;

    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Material(
        color: MemberColors.softTint(color, isDark: isDark),
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(7),
          child: Container(
            padding: const EdgeInsets.fromLTRB(6, 5, 5, 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border(
                left: BorderSide(color: color, width: 2.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      MemberColors.statusIcon(task.status),
                      size: 10.5,
                      color: statusColor,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        task.dueTimeLabel,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: color,
                          fontFeatures: AppTheme.tabularFeatures,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    color: AppColors.primaryText(isDark),
                    decoration: isDone ? TextDecoration.lineThrough : null,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (assignee != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    assignee!.displayName.split(' ').first,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedText(isDark),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
