import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../data/models/task.dart';
import '../../data/models/task_priority.dart';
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

  _ProductivityMetrics _computeMetrics(AppState appState) {
    final today = DemoConstants.demoReferenceToday;
    final tasks = appState.visibleTasks;
    final projects = appState.visibleProjects;

    final total = tasks.length;
    final done = tasks.where((t) => t.status == TaskStatus.done).length;
    final overdue = tasks.where((t) => t.isOverdue(today)).length;
    final inReview = tasks.where((t) => t.status == TaskStatus.inReview).length;
    final pendingReviews = tasks
        .where((t) => t.reviewDecision == ReviewDecision.pending)
        .length;

    final completionRate = total == 0 ? 0 : ((done / total) * 100).round();
    final avgProgress = total == 0
        ? 0
        : (tasks.fold<int>(0, (sum, t) => sum + t.progress) / total).round();

    var totalSubtasks = 0;
    var doneSubtasks = 0;
    for (final task in tasks) {
      totalSubtasks += task.subtasks.length;
      doneSubtasks += task.subtasks.where((s) => s.completed).length;
    }

    final avgProjectProgress = projects.isEmpty
        ? 0
        : (projects.fold<int>(0, (sum, p) => sum + p.progress) /
                projects.length)
            .round();

    return _ProductivityMetrics(
      totalTasks: total,
      doneTasks: done,
      overdueTasks: overdue,
      inReviewTasks: inReview,
      pendingReviews: pendingReviews,
      completionRate: completionRate,
      avgTaskProgress: avgProgress,
      totalSubtasks: totalSubtasks,
      doneSubtasks: doneSubtasks,
      visibleProjectCount: projects.length,
      avgProjectProgress: avgProjectProgress,
    );
  }

  String _buildFormattedPdfText(
    AppState appState,
    _ProductivityMetrics metrics,
  ) {
    final user = appState.userState.currentUser;
    final group = appState.userState.groupDetails;
    final todayStr = DemoConstants.formatDate(DemoConstants.demoReferenceToday);
    final b = StringBuffer();

    b.writeln('WTMG — RESEARCH PRODUCTIVITY REPORT (SIMULATED PDF DEMO)');
    b.writeln('Group: ${group.groupName}');
    b.writeln('Prepared for: ${user.displayName} (${user.academicRank.label})');
    b.writeln('Reference Date: $todayStr');
    b.writeln('Visibility Scope: Visible demo records only');
    b.writeln('');
    b.writeln('EXECUTIVE PRODUCTIVITY METRICS');
    b.writeln('- Visible Tasks: ${metrics.totalTasks}');
    b.writeln(
      '- Completed Tasks: ${metrics.doneTasks} (${metrics.completionRate}%)',
    );
    b.writeln('- Average Task Progress: ${metrics.avgTaskProgress}%');
    b.writeln(
      '- Subtasks Completed: ${metrics.doneSubtasks} / ${metrics.totalSubtasks}',
    );
    b.writeln('- Overdue Tasks: ${metrics.overdueTasks}');
    b.writeln('- Tasks Awaiting Review: ${metrics.pendingReviews}');
    b.writeln(
      '- Visible Projects: ${metrics.visibleProjectCount} (Avg Progress: ${metrics.avgProjectProgress}%)',
    );
    b.writeln('');
    b.writeln('CATEGORY BREAKDOWN');
    for (final cat in appState.listState.categories) {
      final catTasks =
          appState.visibleTasks.where((t) => t.categoryId == cat.id).toList();
      final catDone =
          catTasks.where((t) => t.status == TaskStatus.done).length;
      b.writeln('- ${cat.name}: $catDone/${catTasks.length} completed');
    }
    return b.toString().trimRight();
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

  void _showPdfExportDialog(BuildContext context, AppState appState) {
    final metrics = _computeMetrics(appState);
    final user = appState.userState.currentUser;
    final group = appState.userState.groupDetails;
    final todayStr = DemoConstants.formatDate(DemoConstants.demoReferenceToday);
    final fileName = 'WTMG_Research_Productivity_$todayStr.pdf';
    final reportText = _buildFormattedPdfText(appState, metrics);

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final dTheme = Theme.of(dialogContext);
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.picture_as_pdf_outlined, size: 22),
              SizedBox(width: 8),
              Expanded(child: Text('Simulated PDF Report Preview')),
            ],
          ),
          content: SizedBox(
            width: 580,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Simulated client-side PDF layout only — file generation and device storage export are not connected in this frontend demo.',
                    style: dTheme.textTheme.bodySmall?.copyWith(
                      color: dTheme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: DefaultTextStyle(
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 12,
                        height: 1.4,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'RESEARCH PRODUCTIVITY REPORT',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF1E3A8A),
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      group.groupName,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF334155),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: const Color(0xFFBFDBFE),
                                  ),
                                ),
                                child: const Text(
                                  'DEMO PDF',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1D4ED8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Prepared for: ${user.displayName} (${user.academicRank.label})  ·  Date: $todayStr',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF475569),
                            ),
                          ),
                          const Divider(height: 20, color: Color(0xFFE2E8F0)),
                          const Text(
                            '1. Productivity Metrics Summary',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              _PdfMetricBox(
                                label: 'Completion Rate',
                                value:
                                    '${metrics.completionRate}% (${metrics.doneTasks}/${metrics.totalTasks})',
                              ),
                              _PdfMetricBox(
                                label: 'Avg Task Progress',
                                value: '${metrics.avgTaskProgress}%',
                              ),
                              _PdfMetricBox(
                                label: 'Subtasks Done',
                                value:
                                    '${metrics.doneSubtasks}/${metrics.totalSubtasks}',
                              ),
                              _PdfMetricBox(
                                label: 'Overdue / Reviews',
                                value:
                                    '${metrics.overdueTasks} overdue · ${metrics.pendingReviews} reviews',
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            '2. Priority & Status Distribution',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          ...TaskPriority.values.map((p) {
                            final count = appState.visibleTasks
                                .where((t) => t.priority == p)
                                .length;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${p.label} priority'),
                                  Text(
                                    '$count tasks',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          const SizedBox(height: 14),
                          const Text(
                            '3. Category Completion & Projects',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          ...appState.listState.categories.map((cat) {
                            final catTasks = appState.visibleTasks
                                .where((t) => t.categoryId == cat.id)
                                .toList();
                            final catDone = catTasks
                                .where((t) => t.status == TaskStatus.done)
                                .length;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(child: Text(cat.name)),
                                  Text(
                                    '$catDone / ${catTasks.length} done',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          if (appState.visibleProjects.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Visible Projects Avg Progress: ${metrics.avgProjectProgress}% across ${metrics.visibleProjectCount} project(s)',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ],
                          const Divider(height: 20, color: Color(0xFFE2E8F0)),
                          Text(
                            'Filename: $fileName · Confidential/restricted items hidden by active role.',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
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
                Clipboard.setData(ClipboardData(text: reportText));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Copied formatted report summary.'),
                  ),
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Copy Summary'),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Simulated PDF export complete: $fileName (Demo only — no file saved).',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.download_done_rounded, size: 18),
              label: const Text('Simulate Save PDF'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final visibleTasks = appState.visibleTasks;
    final metrics = _computeMetrics(appState);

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
                        'Demo summaries reflect only tasks visible to ${appState.userState.currentUser.displayName}. CSV and PDF exports run local simulated previews.',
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
                        value: '${metrics.totalTasks}',
                        color: theme.colorScheme.primary,
                      ),
                      _ReportMetric(
                        label: 'Completion Rate',
                        value: '${metrics.completionRate}%',
                        color: AppColors.successGreen,
                      ),
                      _ReportMetric(
                        label: 'Overdue',
                        value: '${metrics.overdueTasks}',
                        color: metrics.overdueTasks > 0
                            ? theme.colorScheme.error
                            : AppColors.successGreen,
                      ),
                      _ReportMetric(
                        label: 'Avg Progress',
                        value: '${metrics.avgTaskProgress}%',
                        color: AppColors.warningAmber,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              const AppSectionHeader(
                title: 'Status Breakdown',
              ),
              Text(
                '${metrics.inReviewTasks} in review · ${metrics.doneSubtasks}/${metrics.totalSubtasks} subtasks complete',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _showCsvPreviewDialog(context, appState),
                    icon: const Icon(Icons.table_view_outlined, size: 18),
                    label: const Text('CSV Preview'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => _showPdfExportDialog(context, appState),
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                    label: const Text('Export PDF (Demo)'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  children: TaskStatus.values.map((status) {
                    final count =
                        visibleTasks.where((t) => t.status == status).length;
                    final fraction = metrics.totalTasks == 0
                        ? 0.0
                        : count / metrics.totalTasks;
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
                                '$count / ${metrics.totalTasks}',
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
                            subtitle:
                                Text('$catDone done of ${catTasks.length}'),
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

class _ProductivityMetrics {
  const _ProductivityMetrics({
    required this.totalTasks,
    required this.doneTasks,
    required this.overdueTasks,
    required this.inReviewTasks,
    required this.pendingReviews,
    required this.completionRate,
    required this.avgTaskProgress,
    required this.totalSubtasks,
    required this.doneSubtasks,
    required this.visibleProjectCount,
    required this.avgProjectProgress,
  });

  final int totalTasks;
  final int doneTasks;
  final int overdueTasks;
  final int inReviewTasks;
  final int pendingReviews;
  final int completionRate;
  final int avgTaskProgress;
  final int totalSubtasks;
  final int doneSubtasks;
  final int visibleProjectCount;
  final int avgProjectProgress;
}

class _PdfMetricBox extends StatelessWidget {
  const _PdfMetricBox({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF0F172A),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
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
