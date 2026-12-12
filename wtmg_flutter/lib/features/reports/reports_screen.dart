import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../data/models/task_status.dart';
import '../../state/app_state.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  String _escapeCsv(String value) {
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  String _buildCsvPreview(AppState appState) {
    final buffer = StringBuffer();
    buffer.writeln('task_id,title,status,priority,due_date,progress,restricted');
    for (final task in appState.visibleTasks) {
      buffer.writeln([
        _escapeCsv(task.id),
        _escapeCsv(task.title),
        _escapeCsv(task.status.label),
        _escapeCsv(task.priority.label),
        _escapeCsv(DemoConstants.formatDate(task.dueDate)),
        '${task.progress}%',
        task.restricted ? 'true' : 'false',
      ].join(','));
    }
    return buffer.toString().trimRight();
  }

  void _showCsvPreviewDialog(BuildContext context, AppState appState) {
    final csv = _buildCsvPreview(appState);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('CSV Export Preview (Demo)'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'File saving is not connected in this frontend demo. Generated from visible demo tasks only:',
                  style: Theme.of(dialogContext).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(dialogContext)
                        .colorScheme
                        .surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SelectableText(
                    csv,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: csv));
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Copied demo CSV preview to clipboard.'),
                ),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: const Text('Copy CSV'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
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
    final today = DemoConstants.demoReferenceToday;
    final visibleTasks = appState.visibleTasks;

    final total = visibleTasks.length;
    final doneCount =
        visibleTasks.where((t) => t.status == TaskStatus.done).length;
    final overdueCount = visibleTasks.where((t) => t.isOverdue(today)).length;
    final inReviewCount =
        visibleTasks.where((t) => t.status == TaskStatus.inReview).length;
    final completionRate = total == 0 ? 0 : ((doneCount / total) * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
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
              AppCard(
                backgroundColor:
                    theme.colorScheme.primaryContainer.withAlpha(42),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      Icons.analytics_outlined,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Demo summaries reflect only tasks visible to ${appState.userState.currentUser.displayName}. CSV export opens a local preview.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 680 ? 4 : 2;
                  return GridView.count(
                    crossAxisCount: columns,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: columns == 4 ? 1.7 : 1.9,
                    children: [
                      _ReportMetric(
                        label: 'Visible Tasks',
                        value: '$total',
                        color: theme.colorScheme.primary,
                      ),
                      _ReportMetric(
                        label: 'Completion Rate',
                        value: '$completionRate%',
                        color: AppColors.successGreen,
                      ),
                      _ReportMetric(
                        label: 'Overdue',
                        value: '$overdueCount',
                        color: overdueCount > 0
                            ? theme.colorScheme.error
                            : AppColors.successGreen,
                      ),
                      _ReportMetric(
                        label: 'In Review',
                        value: '$inReviewCount',
                        color: AppColors.warningAmber,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              AppSectionHeader(
                title: 'Status Breakdown',
                trailing: FilledButton.tonalIcon(
                  onPressed: () => _showCsvPreviewDialog(context, appState),
                  icon: const Icon(Icons.table_view_outlined, size: 18),
                  label: const Text('CSV Preview'),
                ),
              ),
              AppCard(
                child: Column(
                  children: TaskStatus.values.map((status) {
                    final count =
                        visibleTasks.where((t) => t.status == status).length;
                    final fraction = total == 0 ? 0.0 : count / total;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                status.label,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '$count / $total',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: fraction,
                              minHeight: 7,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
              const AppSectionHeader(
                title: 'Category Summary',
                subtitle: 'Visible tasks grouped by research category',
              ),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0;
                        i < appState.listState.categories.length;
                        i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          color: theme.colorScheme.outlineVariant,
                        ),
                      Builder(
                        builder: (context) {
                          final cat = appState.listState.categories[i];
                          final catTasks = visibleTasks
                              .where((t) => t.categoryId == cat.id)
                              .toList();
                          final catDone = catTasks
                              .where((t) => t.status == TaskStatus.done)
                              .length;
                          return ListTile(
                            leading: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: cat.displayColor.withAlpha(24),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Icon(
                                cat.iconData,
                                size: 18,
                                color: cat.displayColor,
                              ),
                            ),
                            title: Text(cat.name),
                            subtitle: Text('$catDone done of ${catTasks.length}'),
                            trailing: Text(
                              '${catTasks.length}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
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

class _ReportMetric extends StatelessWidget {
  const _ReportMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
