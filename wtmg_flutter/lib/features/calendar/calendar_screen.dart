import 'package:flutter/material.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../state/app_state.dart';
import '../tasks/widgets/task_tile.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedMonth = DateTime(2026, 12, 1);
  DateTime _selectedDay = DemoConstants.demoReferenceToday;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final tasks = appState.visibleTasks;

    final firstWeekdayOffset = DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday % 7;
    final daysInMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;

    final selectedDayTasks = tasks
        .where(
          (t) =>
              t.dueDate.year == _selectedDay.year &&
              t.dueDate.month == _selectedDay.month &&
              t.dueDate.day == _selectedDay.day,
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: DemoDataBadge(compact: true),
          ),
          TextButton.icon(
            onPressed: () =>
                Navigator.of(context).pushNamed(RouteNames.timeline),
            icon: const Icon(Icons.view_timeline_outlined, size: 18),
            label: const Text('Timeline'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          tooltip: 'Previous month',
                          icon: const Icon(Icons.chevron_left),
                          onPressed: () {
                            setState(() {
                              _focusedMonth = DateTime(
                                _focusedMonth.year,
                                _focusedMonth.month - 1,
                                1,
                              );
                            });
                          },
                        ),
                        Text(
                          '${_monthName(_focusedMonth.month)} ${_focusedMonth.year}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Next month',
                          icon: const Icon(Icons.chevron_right),
                          onPressed: () {
                            setState(() {
                              _focusedMonth = DateTime(
                                _focusedMonth.year,
                                _focusedMonth.month + 1,
                                1,
                              );
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      children: [
                        _WeekdayHeader('Sun'),
                        _WeekdayHeader('Mon'),
                        _WeekdayHeader('Tue'),
                        _WeekdayHeader('Wed'),
                        _WeekdayHeader('Thu'),
                        _WeekdayHeader('Fri'),
                        _WeekdayHeader('Sat'),
                      ],
                    ),
                    const SizedBox(height: 6),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        childAspectRatio: 1.15,
                      ),
                      itemCount: firstWeekdayOffset + daysInMonth,
                      itemBuilder: (context, index) {
                        if (index < firstWeekdayOffset) {
                          return const SizedBox.shrink();
                        }
                        final dayNum = index - firstWeekdayOffset + 1;
                        final date = DateTime(
                          _focusedMonth.year,
                          _focusedMonth.month,
                          dayNum,
                        );
                        final dayTasks = tasks.where((t) {
                          return t.dueDate.year == date.year &&
                              t.dueDate.month == date.month &&
                              t.dueDate.day == date.day;
                        }).toList();
                        final isSelected = _selectedDay.year == date.year &&
                            _selectedDay.month == date.month &&
                            _selectedDay.day == date.day;

                        return InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => setState(() => _selectedDay = date),
                          child: Container(
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? theme.colorScheme.primaryContainer
                                  : null,
                              borderRadius: BorderRadius.circular(8),
                              border: dayTasks.isNotEmpty
                                  ? Border.all(
                                      color: theme.colorScheme.primary
                                          .withAlpha(110),
                                    )
                                  : null,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$dayNum',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                                if (dayTasks.isNotEmpty)
                                  Text(
                                    '${dayTasks.length} due',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontSize: 10,
                                      color: theme.colorScheme.primary,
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
              const SizedBox(height: 16),
              AppSectionHeader(
                title:
                    'Deadlines on ${DemoConstants.formatDate(_selectedDay)} (${selectedDayTasks.length})',
              ),
              if (selectedDayTasks.isEmpty)
                const AppEmptyState(
                  title: 'No deadlines on this date',
                  message: 'Select a highlighted day to inspect due tasks.',
                )
              else
                ...selectedDayTasks.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TaskTile(task: t),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _monthName(int month) {
    const names = [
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
    return names[month - 1];
  }
}

class _WeekdayHeader extends StatelessWidget {
  const _WeekdayHeader(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ),
    );
  }
}
