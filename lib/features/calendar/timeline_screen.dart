import 'package:material_ui/material_ui.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/status_chip.dart';
import '../../state/app_state.dart';

class TimelineScreen extends StatelessWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final projects = appState.visibleProjects;
    final tasks = List.of(appState.visibleTasks)
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    final now = DateTime.now();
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Timeline'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSectionHeader(
                title: 'Project Schedules',
                subtitle:
                    '${DemoConstants.formatDate(windowStart)} – ${DemoConstants.formatDate(windowEnd)}',
              ),
              if (projects.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    icon: Icons.view_timeline_outlined,
                    title: 'No visible projects',
                    message: 'Create a project to track milestones on the timeline.',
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
                      ((endOffset - startOffset) / totalSpanDays).clamp(0.08, 1.0);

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
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  p.name,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${p.progress}%',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${DemoConstants.formatDate(p.startDate)} → ${DemoConstants.formatDate(p.dueDate)} · ${p.visibilityLabel}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final barWidth = constraints.maxWidth;
                              final barLeft = barWidth * leftFraction;
                              final spanWidth = (barWidth * widthFraction)
                                  .clamp(28.0, barWidth - barLeft);
                              return Container(
                                height: 14,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: Stack(
                                  children: [
                                    Positioned(
                                      left: barLeft,
                                      top: 0,
                                      bottom: 0,
                                      width: spanWidth,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme.primary
                                              .withAlpha(70),
                                          borderRadius:
                                              BorderRadius.circular(7),
                                        ),
                                        child: FractionallySizedBox(
                                          alignment: Alignment.centerLeft,
                                          widthFactor:
                                              (p.progress / 100).clamp(0.05, 1.0),
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: theme.colorScheme.primary,
                                              borderRadius:
                                                  BorderRadius.circular(7),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 20),
              AppSectionHeader(
                title: 'Chronological Task Windows',
                subtitle: 'Tap any item to inspect or edit',
              ),
              if (tasks.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    icon: Icons.schedule_outlined,
                    title: 'No visible tasks',
                    message: 'Create tasks to see their scheduled windows here.',
                  ),
                )
              else
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < tasks.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1,
                            color: theme.colorScheme.outlineVariant,
                          ),
                        Builder(
                          builder: (context) {
                            final task = tasks[i];
                            final project = task.projectId == null
                                ? null
                                : appState.listState.projectsById[task.projectId];
                            return ListTile(
                              title: Text(
                                task.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                '${DemoConstants.formatDate(task.startDate)} → ${DemoConstants.formatDate(task.dueDate)}${project != null ? ' · ${project.name}' : ''}',
                              ),
                              trailing: StatusChip.fromStatus(task.status),
                              onTap: () => Navigator.of(context).pushNamed(
                                RouteNames.taskDetail,
                                arguments: task.id,
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
