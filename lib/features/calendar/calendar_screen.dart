import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/azure_curved_layout.dart';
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
    final currentUser = appState.userState.currentUser;
    final visibleTasks = appState.visibleTasks;

    final daysInMonth =
        DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final firstDay = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final leadingEmpty = firstDay.weekday - 1;

    final selectedDayTasks =
        visibleTasks.where((t) => _sameDay(t.dueDate, _selectedDay)).toList();

    final monthTasks = visibleTasks
        .where(
          (t) =>
              t.dueDate.year == _focusedMonth.year &&
              t.dueDate.month == _focusedMonth.month,
        )
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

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
                    title: 'Calendar',
                    subtitle:
                        '${_monthNames[_focusedMonth.month - 1]} ${_focusedMonth.year}',
                    dateLabel: '${monthTasks.length} deadlines',
                    avatarInitials: currentUser.initials,
                    avatarColor: currentUser.avatarColor,
                    onAvatarTap: () => Navigator.of(context).pushNamed(
                      RouteNames.profile,
                      arguments: currentUser.id,
                    ),
                    onAddTap: () =>
                        Navigator.of(context).pushNamed(RouteNames.taskEdit),
                    addTooltip: 'Create task',
                    leadingAction: Navigator.of(context).canPop()
                        ? IconButton(
                            tooltip: 'Back',
                            icon: const Icon(Icons.arrow_back_ios_new_rounded),
                            onPressed: () => Navigator.of(context).pop(),
                          )
                        : null,
                    secondaryAction: TextButton.icon(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(RouteNames.timeline),
                      icon: const Icon(Icons.view_timeline_outlined, size: 18),
                      label: const Text('Timeline'),
                    ),
                    bottomChild: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              tooltip: 'Previous month',
                              icon: const Icon(Icons.chevron_left),
                              onPressed: () => setState(() {
                                _focusedMonth = DateTime(
                                  _focusedMonth.year,
                                  _focusedMonth.month - 1,
                                  1,
                                );
                              }),
                            ),
                            Expanded(
                              child: Text(
                                '${_monthNames[_focusedMonth.month - 1]} ${_focusedMonth.year}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Next month',
                              icon: const Icon(Icons.chevron_right),
                              onPressed: () => setState(() {
                                _focusedMonth = DateTime(
                                  _focusedMonth.year,
                                  _focusedMonth.month + 1,
                                  1,
                                );
                              }),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: _weekdays
                              .map(
                                (d) => Expanded(
                                  child: Center(
                                    child: Text(
                                      d,
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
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
                            childAspectRatio: 0.88,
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
                            final isToday = _sameDay(
                              date,
                              DemoConstants.demoReferenceToday,
                            );

                            return InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => setState(() => _selectedDay = date),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.azurePrimary
                                      : isToday
                                          ? AppColors.azureSoftFill
                                          : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: isToday && !isSelected
                                      ? Border.all(
                                          color: AppColors.azurePrimary,
                                          width: 1.2,
                                        )
                                      : null,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '$dayNum',
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        fontWeight: isSelected || isToday
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? Colors.white
                                            : theme.colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    if (dayTasks.isNotEmpty)
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: List.generate(
                                          dayTasks.length.clamp(1, 3),
                                          (dot) => Container(
                                            width: 5,
                                            height: 5,
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: isSelected
                                                  ? Colors.white
                                                  : AppColors.azurePrimary,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  AzureCurvedSheet(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Deadlines on ${DemoConstants.formatDate(_selectedDay)}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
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
                          ...selectedDayTasks.map(
                            (t) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: TaskTile(task: t),
                            ),
                          ),
                        const SizedBox(height: 20),
                        Text(
                          'All Deadlines in ${_monthNames[_focusedMonth.month - 1]} (${monthTasks.length})',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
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
                          ...monthTasks.map(
                            (t) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: TaskTile(task: t),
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
