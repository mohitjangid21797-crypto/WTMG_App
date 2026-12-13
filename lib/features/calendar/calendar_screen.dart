import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/editorial_hero_widgets.dart';
import '../../core/widgets/research_flow_widgets.dart';
import '../../data/models/task_status.dart';
import '../../state/app_state.dart';
import '../tasks/widgets/task_tile.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedMonth =
      DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _selectedDay = DemoConstants.demoReferenceToday;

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
    )..sort((a, b) => a.dueDate.compareTo(b.dueDate));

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
                        TealCalendarHeaderCard(
                          headerTitle:
                              '${_monthNames[_focusedMonth.month - 1]} ${_focusedMonth.year}',
                          onPrevTap: () => setState(() {
                            _focusedMonth = DateTime(
                              _focusedMonth.year,
                              _focusedMonth.month - 1,
                              1,
                            );
                          }),
                          onNextTap: () => setState(() {
                            _focusedMonth = DateTime(
                              _focusedMonth.year,
                              _focusedMonth.month + 1,
                              1,
                            );
                          }),
                          extraChild: Column(
                            children: [
                              Row(
                                children: _weekdays
                                    .map(
                                      (d) => Expanded(
                                        child: Center(
                                          child: Text(
                                            d,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color:
                                                  Colors.white.withAlpha(185),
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
                                  final isToday = _sameDay(
                                    date,
                                    DemoConstants.demoReferenceToday,
                                  );

                                  final hasUrgent = dayTasks.any(
                                    (t) =>
                                        t.status == TaskStatus.blocked ||
                                        t.isOverdue(refToday),
                                  );

                                  return InkWell(
                                    borderRadius: BorderRadius.circular(18),
                                    onTap: () =>
                                        setState(() => _selectedDay = date),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppColors.amberAccent
                                            : (isToday
                                                ? Colors.white.withAlpha(32)
                                                : Colors.transparent),
                                        shape: BoxShape.circle,
                                        border: isToday && !isSelected
                                            ? Border.all(
                                                color: AppColors.amberAccent,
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
                                              fontWeight: isSelected || isToday
                                                  ? FontWeight.w800
                                                  : FontWeight.w600,
                                              color: Colors.white,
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
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        color: isSelected
                                                            ? Colors.white
                                                            : (hasUrgent &&
                                                                    d == 0
                                                                ? AppColors
                                                                    .dangerRed
                                                                : AppColors
                                                                    .amberAccent),
                                                      ),
                                                    ),
                                                  if (dayTasks.length > 2)
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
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
                                                                  .amberAccent,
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
                          ),
                          ctaLabel: 'Set Reminder / New Task',
                          onCtaTap: () => Navigator.of(context)
                              .pushNamed(RouteNames.taskEdit),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    DemoConstants.formatDate(_selectedDay),
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '${selectedDayTasks.length} scheduled ${selectedDayTasks.length == 1 ? 'task' : 'tasks'}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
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
                                size: 18,
                              ),
                              label: const Text('Timeline'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (selectedDayTasks.isEmpty)
                          const AppCard(
                            showShadow: true,
                            child: AppEmptyState(
                              icon: Icons.event_available_outlined,
                              title: 'No deadlines on this date',
                              message:
                                  'Select a marked day above or inspect all deadlines this month below.',
                            ),
                          )
                        else
                          ResearchStreamTimeline(
                            tasks: selectedDayTasks,
                            projectsById: appState.listState.projectsById,
                            listsById: appState.listState.listsById,
                            usersById: appState.userState.usersById,
                            onTaskTap: (t) => Navigator.of(context).pushNamed(
                              RouteNames.taskDetail,
                              arguments: t.id,
                            ),
                          ),
                        const WarmTimeRule(),
                        const SizedBox(height: 6),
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
