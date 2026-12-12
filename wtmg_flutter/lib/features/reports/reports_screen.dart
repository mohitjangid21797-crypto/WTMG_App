import 'package:flutter/material.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../data/models/task_status.dart';
import '../../state/app_state.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  void _showDemoCsvPreview(BuildContext context, AppState appState) {
    final buffer = StringBuffer('id,title,status,priority,due_date,progress\n');
    for (final t in appState.visibleTasks) {
      final safeTitle = t.title.replaceAll('"', '""');
      buffer.writeln(
        '${t.id},"$safeTitle",${t.status.label},${t.priority.label},${DemoConstants.formatDate(t.dueDate)},${t.progress}%',
      );
    }

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Demo CSV Export Preview'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Demo action only — generates sample CSV text locally without writing to disk or calling a backend report service.',
              ),
              const SizedBox(height: 12),
              SelectableText(
                buffer.toString(),
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final tasks = appState.visibleTasks;
    final today = DemoConstants.demoReferenceToday;

    final completedCount =
        tasks.where((t) => t.status == TaskStatus.done).length;
    final overdueCount = tasks.where((t) => t.isOverdue(today)).length;
    final inReviewCount =
        tasks.where((t) => t.status == TaskStatus.inReview).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Summaries'),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: DemoDataBadge(compact: true),
          ),
          TextButton.icon(
            onPressed: () => _showDemoCsvPreview(context, appState),
            icon: const Icon(Icons.download_outlined, size: 18),
            label: const Text('Demo CSV'),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppSectionHeader(
                      title: 'Sample Completion & Overdue Summary',
                      subtitle:
                          'Calculated locally from currently visible demo tasks.',
                    ),
                    Wrap(
                      spacing: 24,
                      runSpacing: 12,
                      children: [
                        _ReportStat(label: 'Visible Tasks', value: '${tasks.length}'),
                        _ReportStat(label: 'Completed', value: '$completedCount'),
                        _ReportStat(label: 'Overdue', value: '$overdueCount'),
                        _ReportStat(label: 'In Review', value: '$inReviewCount'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const AppSectionHeader(title: 'By Category'),
              ...appState.listState.categories.map((cat) {
                final catTasks =
                    tasks.where((t) => t.categoryId == cat.id).toList();
                final catDone =
                    catTasks.where((t) => t.status == TaskStatus.done).length;
                final ratio =
                    catTasks.isEmpty ? 0.0 : catDone / catTasks.length;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(cat.iconData, size: 18, color: cat.displayColor),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                cat.name,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            Text('$catDone / ${catTasks.length} done'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(value: ratio),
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

class _ReportStat extends StatelessWidget {
  const _ReportStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
