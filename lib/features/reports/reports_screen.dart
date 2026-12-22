import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/editorial_hero_widgets.dart';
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

    final overdueOrBlocked = tasks
        .where((t) => t.isOverdue(today) || t.status == TaskStatus.blocked)
        .length;
    final reviewOrDue = tasks
        .where(
          (t) =>
              t.status != TaskStatus.done &&
              !t.isOverdue(today) &&
              t.status != TaskStatus.blocked &&
              (t.status == TaskStatus.inReview || t.isDueToday(today)),
        )
        .length;
    final activeSteady =
        (total - done - overdueOrBlocked - reviewOrDue).clamp(0, total);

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
      activeSteadyTasks: activeSteady,
      reviewOrDueTasks: reviewOrDue,
      overdueTasks: overdue,
      overdueOrBlockedTasks: overdueOrBlocked,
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

    b.writeln('WTMG — RESEARCH PRODUCTIVITY REPORT');
    b.writeln('Group: ${group.groupName}');
    b.writeln('Prepared for: ${user.displayName} (${user.academicRank.label})');
    b.writeln('Date: $todayStr');
    b.writeln('Visibility Scope: Visible workspace records');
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
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        title: const Text('CSV Export Preview'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Generated from your visible workspace tasks:',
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
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: csv));
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Copied CSV export to clipboard.'),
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
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          title: const Row(
            children: [
              Icon(Icons.picture_as_pdf_outlined, size: 22),
              SizedBox(width: 8),
              Expanded(child: Text('Research Productivity Report')),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Formatted summary generated from your visible tasks, subtasks, and projects.',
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
                        border: Border.all(color: const Color(0xFFD6DEDC)),
                      ),
                      child: DefaultTextStyle(
                        style: const TextStyle(
                          color: Color(0xFF122B33),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'RESEARCH PRODUCTIVITY REPORT',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF0A6670),
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        group.groupName,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF395259),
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
                                    color: const Color(0xFFEAF4F4),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: const Color(0xFF0A6670),
                                    ),
                                  ),
                                  child: const Text(
                                    'REPORT',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0A6670),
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
                                color: Color(0xFF58707A),
                              ),
                            ),
                            const Divider(height: 20, color: Color(0xFFD6DEDC)),
                            const Text(
                              '1. Productivity Metrics Summary',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF122B33),
                              ),
                            ),
                            const SizedBox(height: 8),
                            LayoutBuilder(
                              builder: (context, boxConstraints) {
                                final twoCol = boxConstraints.maxWidth >= 340;
                                final itemWidth = twoCol
                                    ? (boxConstraints.maxWidth - 12) / 2
                                    : boxConstraints.maxWidth;
                                return Wrap(
                                  spacing: 12,
                                  runSpacing: 8,
                                  children: [
                                    _PdfMetricBox(
                                      width: itemWidth,
                                      label: 'Completion Rate',
                                      value:
                                          '${metrics.completionRate}% (${metrics.doneTasks}/${metrics.totalTasks})',
                                    ),
                                    _PdfMetricBox(
                                      width: itemWidth,
                                      label: 'Avg Task Progress',
                                      value: '${metrics.avgTaskProgress}%',
                                    ),
                                    _PdfMetricBox(
                                      width: itemWidth,
                                      label: 'Subtasks Done',
                                      value:
                                          '${metrics.doneSubtasks}/${metrics.totalSubtasks}',
                                    ),
                                    _PdfMetricBox(
                                      width: itemWidth,
                                      label: 'Overdue / Reviews',
                                      value:
                                          '${metrics.overdueTasks} overdue · ${metrics.pendingReviews} reviews',
                                    ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              '2. Priority & Status Distribution',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF122B33),
                              ),
                            ),
                            const SizedBox(height: 6),
                            ...TaskPriority.values.map((p) {
                              final count = appState.visibleTasks
                                  .where((t) => t.priority == p)
                                  .length;
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: Text('${p.label} priority')),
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
                                color: Color(0xFF122B33),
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
                                padding:
                                    const EdgeInsets.symmetric(vertical: 2),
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
                                  color: Color(0xFF58707A),
                                ),
                              ),
                            ],
                            const Divider(height: 20, color: Color(0xFFD6DEDC)),
                            Text(
                              'Filename: $fileName · Confidential/restricted items hidden by active role.',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF58707A),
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
                Clipboard.setData(ClipboardData(text: reportText));
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Report summary copied ($fileName).',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.download_done_rounded, size: 18),
              label: const Text('Copy Full Report'),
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
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final success = AppColors.success(isDark);
    final warning = AppColors.warning(isDark);
    final danger = AppColors.danger(isDark);
    final violet = AppColors.violet(isDark);
    final visibleTasks = appState.visibleTasks;
    final metrics = _computeMetrics(appState);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TealProgressHeroCard(
                headline:
                    '${metrics.doneTasks} of ${metrics.totalTasks} visible tasks completed',
                subtitle:
                    'Avg project progress ${metrics.avgProjectProgress}% across ${metrics.visibleProjectCount} projects',
                buttonLabel: 'Report Preview',
                onButtonTap: () => _showPdfExportDialog(context, appState),
                progressPercent: metrics.completionRate,
              ),
              const SizedBox(height: 14),
              AppCard(
                backgroundColor: AppColors.subtleSurface(isDark),
                borderColor: accent.withAlpha(isDark ? 110 : 85),
                showShadow: false,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      Icons.analytics_outlined,
                      color: accent,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Summaries reflect tasks and projects visible to ${appState.userState.currentUser.displayName}.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isFourCols = constraints.maxWidth >= 680;
                  final tiles = [
                    _ReportMetric(
                      label: 'Visible Tasks',
                      value: '${metrics.totalTasks}',
                      icon: Icons.task_alt_rounded,
                      color: accent,
                    ),
                    _ReportMetric(
                      label: 'Completion Rate',
                      value: '${metrics.completionRate}%',
                      icon: Icons.verified_outlined,
                      color: success,
                    ),
                    _ReportMetric(
                      label: 'Overdue',
                      value: '${metrics.overdueTasks}',
                      icon: Icons.schedule_rounded,
                      color: metrics.overdueTasks > 0 ? danger : success,
                    ),
                    _ReportMetric(
                      label: 'Avg Progress',
                      value: '${metrics.avgTaskProgress}%',
                      icon: Icons.trending_up_rounded,
                      color: violet,
                    ),
                  ];

                  if (isFourCols) {
                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < 4; i++) ...[
                            if (i > 0) const SizedBox(width: 10),
                            Expanded(child: tiles[i]),
                          ],
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: [
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: tiles[0]),
                            const SizedBox(width: 10),
                            Expanded(child: tiles[1]),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: tiles[2]),
                            const SizedBox(width: 10),
                            Expanded(child: tiles[3]),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              if (metrics.totalTasks > 0) ...[
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppSectionHeader(title: 'Workload Health'),
                      WorkloadGauge(
                        doneCount: metrics.doneTasks,
                        activeCount: metrics.activeSteadyTasks,
                        reviewCount: metrics.reviewOrDueTasks,
                        overdueCount: metrics.overdueOrBlockedTasks,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              const AppSectionHeader(
                title: 'Status Breakdown',
              ),
              Text(
                '${metrics.inReviewTasks} in review · ${metrics.doneSubtasks}/${metrics.totalSubtasks} subtasks complete',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedText(isDark),
                  fontFeatures: AppTheme.tabularFeatures,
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
                    label: const Text('Report Preview'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  children: TaskStatus.values.map((status) {
                    final count =
                        visibleTasks.where((t) => t.status == status).length;
                    final pct = metrics.totalTasks == 0
                        ? 0
                        : ((count / metrics.totalTasks) * 100).round();
                    final barColor = switch (status) {
                      TaskStatus.done => success,
                      TaskStatus.blocked => danger,
                      TaskStatus.inReview => violet,
                      TaskStatus.inProgress => accent,
                      TaskStatus.todo => warning,
                    };
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  status.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '$count / ${metrics.totalTasks}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: AppColors.mutedText(isDark),
                                  fontFeatures: AppTheme.tabularFeatures,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          SegmentedProgressBar(
                            progress: pct,
                            height: 6.5,
                            activeColor: barColor,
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
                          color: AppColors.border(isDark),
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
                                fontFeatures: AppTheme.tabularFeatures,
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
    required this.activeSteadyTasks,
    required this.reviewOrDueTasks,
    required this.overdueTasks,
    required this.overdueOrBlockedTasks,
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
  final int activeSteadyTasks;
  final int reviewOrDueTasks;
  final int overdueTasks;
  final int overdueOrBlockedTasks;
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
    required this.width,
    required this.label,
    required this.value,
  });

  final double width;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F5F4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD6DEDC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF58707A),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF122B33),
              fontWeight: FontWeight.w700,
              fontFeatures: AppTheme.tabularFeatures,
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
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                    fontFeatures: AppTheme.tabularFeatures,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withAlpha(24),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.mutedText(isDark),
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
