import 'package:flutter/material.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../core/widgets/status_chip.dart';
import '../../state/app_state.dart';

class TimelineScreen extends StatelessWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final projects = appState.visibleProjects;
    final tasks = [...appState.visibleTasks]
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project & Work Timeline'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: DemoDataBadge(compact: true),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppSectionHeader(
                title: 'Project Schedule Windows',
                subtitle: 'Select any project to view members, lists, and tasks.',
              ),
              ...projects.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    onTap: () => Navigator.of(context)
                        .pushNamed(RouteNames.projectDetail, arguments: p.id),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                p.name,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text('${p.progress}%'),
                          ],
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(value: p.progress / 100),
                        const SizedBox(height: 6),
                        Text(
                          '${DemoConstants.formatDate(p.startDate)} → ${DemoConstants.formatDate(p.dueDate)} · ${p.visibilityLabel}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const AppSectionHeader(
                title: 'Task Timeline',
                subtitle: 'Chronological start-to-deadline spans across visible work.',
              ),
              ...tasks.map((t) {
                final durationDays =
                    t.dueDate.difference(t.startDate).inDays.clamp(1, 30);
                final factor = (durationDays / 18).clamp(0.15, 1.0);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    onTap: () => Navigator.of(context)
                        .pushNamed(RouteNames.taskDetail, arguments: t.id),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                t.title,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusChip.fromStatus(t.status),
                          ],
                        ),
                        const SizedBox(height: 8),
                        FractionallySizedBox(
                          widthFactor: factor,
                          child: Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${DemoConstants.formatDate(t.startDate)} → ${DemoConstants.formatDate(t.dueDate)} ($durationDays days)',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
