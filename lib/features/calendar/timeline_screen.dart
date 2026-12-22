import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/research_flow_widgets.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/task_status.dart';
import '../../state/app_state.dart';

class TimelineScreen extends StatelessWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final currentUser = appState.userState.currentUser;
    final projects = appState.visibleProjects;
    final tasks = List.of(appState.visibleTasks)
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    final now = DemoConstants.demoReferenceToday;
    var windowStart = DateTime(now.year, now.month - 1, 1);
    var windowEnd = DateTime(now.year, now.month + 5, 1);
    for (final p in projects) {
      if (p.startDate.isBefore(windowStart)) {
        windowStart = p.startDate.subtract(const Duration(days: 7));
      }
      if (p.dueDate.isAfter(windowEnd)) {
        windowEnd = p.dueDate.add(const Duration(days: 7));
      }
    }
    final totalSpanDays =
        windowEnd.difference(windowStart).inDays.clamp(1, 3650);
    final todayOffset = now.difference(windowStart).inDays;
    final todayFraction = (todayOffset >= 0 && todayOffset <= totalSpanDays)
        ? todayOffset / totalSpanDays
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Project Timeline')),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppSectionHeader(
                title: 'Project Schedules',
                subtitle: 'Active research windows relative to today',
              ),
              if (projects.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    icon: Icons.view_timeline_outlined,
                    title: 'No visible projects',
                    message:
                        'Create a project to track milestones on the timeline.',
                  ),
                )
              else
                ...projects.map((p) {
                  final startOffset = p.startDate
                      .difference(windowStart)
                      .inDays
                      .clamp(0, totalSpanDays);
                  final endOffset = p.dueDate
                      .difference(windowStart)
                      .inDays
                      .clamp(startOffset + 1, totalSpanDays);
                  final leftFraction = startOffset / totalSpanDays;
                  final widthFraction =
                      ((endOffset - startOffset) / totalSpanDays).clamp(
                    0.08,
                    1.0,
                  );

                  final pTasks =
                      tasks.where((t) => t.projectId == p.id).toList();
                  final urgentCount = pTasks
                      .where(
                        (t) =>
                            t.status == TaskStatus.blocked || t.isOverdue(now),
                      )
                      .length;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      onTap: () => Navigator.of(context).pushNamed(
                        RouteNames.projectDetail,
                        arguments: p.id,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                p.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  if (urgentCount > 0)
                                    StatusChip(
                                      label: '$urgentCount attention',
                                      color: AppColors.danger(isDark),
                                      icon: Icons.warning_amber_rounded,
                                    ),
                                  StatusChip(
                                    label: '${p.progress}%',
                                    color: p.progress >= 100
                                        ? AppColors.success(isDark)
                                        : accent,
                                    icon: Icons.track_changes_rounded,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TimelineGanttTrack(
                            leftFraction: leftFraction,
                            widthFraction: widthFraction,
                            progressFraction: p.progress / 100.0,
                            todayFraction: todayFraction,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${DemoConstants.formatDate(p.startDate)} → ${DemoConstants.formatDate(p.dueDate)} · ${pTasks.length} tasks',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.mutedText(isDark),
                              fontFeatures: AppTheme.tabularFeatures,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 20),
              const AppSectionHeader(
                title: 'Chronological Task Windows',
                subtitle: 'Connected milestone flow · Tap any item to inspect',
              ),
              if (tasks.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    icon: Icons.schedule_outlined,
                    title: 'No visible tasks',
                    message:
                        'Create tasks to see their scheduled windows here.',
                  ),
                )
              else
                ResearchStreamTimeline(
                  tasks: tasks,
                  projectsById: appState.listState.projectsById,
                  listsById: appState.listState.listsById,
                  usersById: appState.userState.usersById,
                  showDateOnRail: true,
                  onTaskTap: (t) => Navigator.of(context).pushNamed(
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
        ),
      ),
    );
  }
}
