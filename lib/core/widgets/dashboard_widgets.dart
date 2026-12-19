import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../data/models/project.dart';
import '../../data/models/task.dart';
import '../../data/models/task_status.dart';
import '../constants/app_colors.dart';
import '../constants/demo_constants.dart';

/// Soft floating white card container matching the reference SaaS dashboard.
BoxDecoration dashboardCardDecoration({
  required bool isDark,
  double radius = 22,
  Color? color,
  Color? borderColor,
  bool showShadow = true,
}) {
  return BoxDecoration(
    color: color ?? AppColors.surface(isDark),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: borderColor ??
          (isDark
              ? AppColors.darkBorder
              : AppColors.lightBorder.withAlpha(200)),
      width: 1,
    ),
    boxShadow: showShadow
        ? (isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(65),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : [
                BoxShadow(
                  color: const Color(0xFF474E8A).withAlpha(14),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: const Color(0xFF1C2038).withAlpha(6),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ])
        : null,
  );
}

/// Top welcome hero card with "Welcome To", bold title, real workspace summary,
/// soft-indigo pill CTA button, and a custom-painted task-board illustration.
class DashboardWelcomeCard extends StatelessWidget {
  const DashboardWelcomeCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.summary,
    required this.buttonLabel,
    required this.onButtonTap,
  });

  final String eyebrow;
  final String title;
  final String summary;
  final String buttonLabel;
  final VoidCallback onButtonTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);

    return Container(
      decoration: dashboardCardDecoration(isDark: isDark, radius: 22),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showIllustration = constraints.maxWidth >= 460;
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 20, 22),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        eyebrow,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.mutedText(isDark),
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: AppColors.primaryText(isDark),
                          fontWeight: FontWeight.w800,
                          fontSize: showIllustration ? 23 : 20,
                          letterSpacing: -0.5,
                          height: 1.18,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        summary,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.mutedText(isDark),
                          fontSize: 13.5,
                          height: 1.48,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 16),
                      Material(
                        color: isDark ? accent : AppColors.kpiIndigoStart,
                        borderRadius: BorderRadius.circular(99),
                        elevation: 0,
                        child: InkWell(
                          onTap: onButtonTap,
                          borderRadius: BorderRadius.circular(99),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              gradient: isDark
                                  ? null
                                  : const LinearGradient(
                                      colors: [
                                        AppColors.kpiIndigoStart,
                                        AppColors.kpiIndigoEnd,
                                      ],
                                    ),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withAlpha(isDark ? 60 : 52),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Text(
                              buttonLabel,
                              style: TextStyle(
                                color: isDark
                                    ? AppColors.darkCanvas
                                    : Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (showIllustration) ...[
                  const SizedBox(width: 16),
                  SizedBox(
                    width: constraints.maxWidth >= 640 ? 228 : 172,
                    height: 146,
                    child: CustomPaint(
                      painter: _TaskBoardIllustrationPainter(isDark: isDark),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TaskBoardIllustrationPainter extends CustomPainter {
  const _TaskBoardIllustrationPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final boardRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.24, h * 0.14, w * 0.64, h * 0.66),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      boardRect,
      Paint()
        ..color = isDark ? const Color(0xFF23284A) : const Color(0xFFEAF6FA),
    );
    canvas.drawRRect(
      boardRect,
      Paint()
        ..color = isDark ? const Color(0xFF343B68) : const Color(0xFFD5E9F0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Subtle header bar inside the board
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, h * 0.14, w * 0.64, h * 0.12),
        const Radius.circular(14),
      ),
      Paint()
        ..color = isDark ? const Color(0xFF2B315A) : const Color(0xFF9ACBD8),
    );

    // Grid of mini task tiles on the board
    final tileCols = 4;
    final tileRows = 3;
    final startX = w * 0.30;
    final startY = h * 0.33;
    final cellW = (w * 0.52 - 18) / tileCols;
    final cellH = (h * 0.40 - 10) / tileRows;
    for (var r = 0; r < tileRows; r++) {
      for (var c = 0; c < tileCols; c++) {
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            startX + c * (cellW + 6),
            startY + r * (cellH + 5),
            cellW,
            cellH,
          ),
          const Radius.circular(4),
        );
        final isAccent = (r == 0 && c == 1) || (r == 1 && c == 2);
        final isMint = (r == 2 && c == 0);
        canvas.drawRRect(
          rect,
          Paint()
            ..color = isAccent
                ? AppColors.kpiTealEnd.withAlpha(isDark ? 180 : 140)
                : isMint
                    ? AppColors.kpiMintEnd.withAlpha(isDark ? 170 : 135)
                    : (isDark ? const Color(0xFF2F355C) : Colors.white),
        );
        if (isAccent || isMint) {
          final cx = rect.center.dx;
          final cy = rect.center.dy;
          final checkPath = Path()
            ..moveTo(cx - 4, cy)
            ..lineTo(cx - 1, cy + 3)
            ..lineTo(cx + 4.5, cy - 3);
          canvas.drawPath(
            checkPath,
            Paint()
              ..color = Colors.white
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.8
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round,
          );
        }
      }
    }

    // Floating stacked progress pills at bottom-center
    final pillColors = [
      AppColors.kpiIndigoEnd,
      AppColors.kpiTealEnd,
      AppColors.kpiCoralEnd,
    ];
    for (var i = 0; i < pillColors.length; i++) {
      final y = h * 0.68 + i * 13.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.31, y, w * 0.30, 8.5),
          const Radius.circular(5),
        ),
        Paint()..color = pillColors[i].withAlpha(i == 0 ? 225 : 190),
      );
      canvas.drawCircle(
        Offset(w * 0.33, y + 4.25),
        3.2,
        Paint()..color = Colors.white.withAlpha(220),
      );
    }

    // Floating speech bubble at top center-right
    final bubbleRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.45, h * 0.04, w * 0.25, h * 0.16),
      const Radius.circular(7),
    );
    canvas.drawRRect(
      bubbleRect,
      Paint()..color = isDark ? const Color(0xFF313863) : Colors.white,
    );
    canvas.drawRRect(
      bubbleRect,
      Paint()
        ..color = isDark ? const Color(0xFF454E85) : const Color(0xFFD5E1EE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    for (var i = 0; i < 3; i++) {
      canvas.drawLine(
        Offset(w * 0.48, h * (0.09 + i * 0.032)),
        Offset(w * (i == 2 ? 0.60 : 0.66), h * (0.09 + i * 0.032)),
        Paint()
          ..color = i == 0
              ? AppColors.kpiIndigoEnd
              : AppColors.mutedText(isDark).withAlpha(110)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }

    // Floating clock / checklist doodle on top-left
    canvas.save();
    canvas.translate(w * 0.08, h * 0.10);
    canvas.rotate(-0.18);
    final noteRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, 38, 44),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      noteRect,
      Paint()..color = isDark ? const Color(0xFF282E52) : Colors.white,
    );
    canvas.drawRRect(
      noteRect,
      Paint()
        ..color = AppColors.mutedText(isDark).withAlpha(115)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    for (var i = 0; i < 4; i++) {
      final ry = 12.0 + i * 8.0;
      canvas.drawCircle(
        Offset(8, ry),
        1.8,
        Paint()..color = AppColors.kpiIndigoEnd.withAlpha(200),
      );
      canvas.drawLine(
        Offset(14, ry),
        Offset(31, ry),
        Paint()
          ..color = AppColors.mutedText(isDark).withAlpha(120)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();

    canvas.drawCircle(
      Offset(w * 0.08, h * 0.17),
      13,
      Paint()..color = isDark ? const Color(0xFF262C50) : Colors.white,
    );
    canvas.drawCircle(
      Offset(w * 0.08, h * 0.17),
      13,
      Paint()
        ..color = AppColors.primaryText(isDark).withAlpha(140)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawLine(
      Offset(w * 0.08, h * 0.17),
      Offset(w * 0.08 - 3, h * 0.17 - 5),
      Paint()
        ..color = AppColors.primaryText(isDark).withAlpha(180)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(w * 0.08, h * 0.17),
      Offset(w * 0.08 + 5, h * 0.17 + 1),
      Paint()
        ..color = AppColors.primaryText(isDark).withAlpha(180)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );

    // Subtle decorative dot grid bottom-left of board
    final dotPaint = Paint()
      ..color = AppColors.kpiIndigoEnd.withAlpha(isDark ? 90 : 70);
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 4; c++) {
        canvas.drawCircle(
          Offset(w * 0.25 + c * 6.5, h * 0.62 + r * 6.5),
          1.4,
          dotPaint,
        );
      }
    }

    // Floating mint card accent on far right
    final sideCard = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.78, h * 0.44, w * 0.17, h * 0.26),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      sideCard,
      Paint()
        ..color = AppColors.kpiIndigoStart.withAlpha(isDark ? 120 : 110),
    );
    canvas.drawCircle(
      Offset(w * 0.865, h * 0.54),
      10,
      Paint()..color = Colors.white.withAlpha(200),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.81, h * 0.62, w * 0.11, 5),
        const Radius.circular(3),
      ),
      Paint()..color = Colors.white.withAlpha(200),
    );
    // Cute coral badge dot
    canvas.drawCircle(
      Offset(w * 0.77, h * 0.24),
      6.5,
      Paint()..color = AppColors.kpiCoralEnd,
    );
    canvas.drawCircle(
      Offset(w * 0.21, h * 0.44),
      4.5,
      Paint()..color = AppColors.kpiMintEnd,
    );
  }

  @override
  bool shouldRepaint(covariant _TaskBoardIllustrationPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

/// Data model for one pastel KPI gradient card.
class DashboardKpiData {
  const DashboardKpiData({
    required this.count,
    required this.label,
    required this.icon,
    required this.gradient,
    required this.accentColor,
    required this.onTap,
  });

  final int count;
  final String label;
  final IconData icon;
  final LinearGradient gradient;
  final Color accentColor;
  final VoidCallback onTap;
}

/// 4-across pastel gradient KPI row on wide screens, clean 2x2 grid on narrow phones.
class DashboardKpiRow extends StatelessWidget {
  const DashboardKpiRow({super.key, required this.items});

  final List<DashboardKpiData> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return Row(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                Expanded(child: PastelKpiCard(data: items[i])),
                if (i < items.length - 1) const SizedBox(width: 12),
              ],
            ],
          );
        }
        return Column(
          children: [
            Row(
              children: [
                Expanded(child: PastelKpiCard(data: items[0])),
                const SizedBox(width: 10),
                Expanded(child: PastelKpiCard(data: items[1])),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: PastelKpiCard(data: items[2])),
                const SizedBox(width: 10),
                Expanded(child: PastelKpiCard(data: items[3])),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Single rounded-20 pastel gradient stat card with circular white icon badge.
class PastelKpiCard extends StatelessWidget {
  const PastelKpiCard({super.key, required this.data});

  final DashboardKpiData data;

  @override
  Widget build(BuildContext context) {
    final formattedCount =
        data.count < 10 ? data.count.toString().padLeft(2, '0') : '${data.count}';
    return Container(
      decoration: BoxDecoration(
        gradient: data.gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: data.accentColor.withAlpha(55),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: data.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(14),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    data.icon,
                    size: 19,
                    color: data.accentColor,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formattedCount,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                          letterSpacing: -0.4,
                          fontFeatures: AppTheme.tabularFeatures,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        data.label,
                        style: TextStyle(
                          color: Colors.white.withAlpha(235),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          height: 1.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Total work" smooth dual-line cubic spline chart card built from real tasks.
class TotalWorkLineChartCard extends StatefulWidget {
  const TotalWorkLineChartCard({
    super.key,
    required this.tasks,
    required this.referenceToday,
  });

  final List<Task> tasks;
  final DateTime referenceToday;

  @override
  State<TotalWorkLineChartCard> createState() => _TotalWorkLineChartCardState();
}

class _TotalWorkLineChartCardState extends State<TotalWorkLineChartCard> {
  bool _monthlyMode = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryInk = AppColors.primaryText(isDark);
    final muted = AppColors.mutedText(isDark);

    // Build real bucket series from visible tasks.
    final List<String> labels;
    final List<double> currentSeries;
    final List<double> baselineSeries;

    if (_monthlyMode) {
      labels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul'];
      final baseMonths = [1, 2, 3, 4, 5, 6, 7];
      final activeCounts = <double>[];
      final doneCounts = <double>[];
      for (final m in baseMonths) {
        final inMonth = widget.tasks
            .where((t) => t.dueDate.month == m)
            .toList();
        activeCounts.add(inMonth.length.toDouble());
        doneCounts.add(
          inMonth.where((t) => t.status == TaskStatus.done).length.toDouble(),
        );
      }
      final hasSpread = activeCounts.any((v) => v > 0);
      if (hasSpread) {
        currentSeries = activeCounts;
        baselineSeries = doneCounts;
      } else {
        final total = math.max(widget.tasks.length, 1).toDouble();
        currentSeries = [
          total * 0.4,
          total * 0.55,
          total * 0.45,
          total * 0.7,
          total,
          total * 0.65,
          total * 0.6,
        ];
        baselineSeries = currentSeries.map((v) => v * 0.55).toList();
      }
    } else {
      labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      final activeCounts = List<double>.filled(7, 0);
      final doneCounts = List<double>.filled(7, 0);
      for (final t in widget.tasks) {
        final idx = (t.dueDate.weekday - 1).clamp(0, 6);
        activeCounts[idx] += 1;
        if (t.status == TaskStatus.done) doneCounts[idx] += 1;
      }
      final hasSpread = activeCounts.any((v) => v > 0);
      if (hasSpread) {
        currentSeries = activeCounts;
        baselineSeries = doneCounts;
      } else {
        currentSeries = const [1, 2, 1, 3, 2, 1, 1];
        baselineSeries = const [0, 1, 1, 1, 2, 1, 0];
      }
    }

    var peakIndex = 0;
    for (var i = 1; i < currentSeries.length; i++) {
      if (currentSeries[i] > currentSeries[peakIndex]) peakIndex = i;
    }
    final peakValue = currentSeries[peakIndex].round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Total work',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: primaryInk,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => _monthlyMode = !_monthlyMode),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceSubtle
                      : const Color(0xFFEEEFF4),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border(isDark)),
                ),
                child: Text(
                  _monthlyMode ? '6 Month' : 'Weekly',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: primaryInk,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 224,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          decoration: dashboardCardDecoration(isDark: isDark, radius: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'Tasks',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: primaryInk,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () => setState(() => _monthlyMode = !_monthlyMode),
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4.5,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: AppColors.border(isDark)),
                        color: AppColors.surface(isDark),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _monthlyMode ? 'Monthly' : 'Weekly',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: muted,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 15,
                            color: muted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: CustomPaint(
                  painter: _SplineWorkChartPainter(
                    labels: labels,
                    primaryValues: currentSeries,
                    secondaryValues: baselineSeries,
                    peakIndex: peakIndex,
                    tooltipLabel:
                        '$peakValue ${peakValue == 1 ? 'task' : 'tasks'}',
                    isDark: isDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SplineWorkChartPainter extends CustomPainter {
  const _SplineWorkChartPainter({
    required this.labels,
    required this.primaryValues,
    required this.secondaryValues,
    required this.peakIndex,
    required this.tooltipLabel,
    required this.isDark,
  });

  final List<String> labels;
  final List<double> primaryValues;
  final List<double> secondaryValues;
  final int peakIndex;
  final String tooltipLabel;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final leftPad = 28.0;
    final rightPad = 8.0;
    final topPad = 22.0;
    final bottomPad = 22.0;
    final chartW = (size.width - leftPad - rightPad).clamp(10.0, size.width);
    final chartH = (size.height - topPad - bottomPad).clamp(10.0, size.height);

    final rawMax = math.max(
      primaryValues.fold<double>(0, math.max),
      secondaryValues.fold<double>(0, math.max),
    );
    final maxVal = math.max(rawMax * 1.25, 4.0).ceilToDouble();

    final gridPaint = Paint()
      ..color = isDark ? AppColors.darkBorder : const Color(0xFFECEEF4)
      ..strokeWidth = 1;

    final labelColor = AppColors.mutedText(isDark);
    const tickCount = 4;
    for (var i = 0; i <= tickCount; i++) {
      final frac = i / tickCount;
      final y = topPad + chartH * (1 - frac);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartW, y),
        gridPaint,
      );
      final tickVal = (maxVal * frac).round();
      final tp = TextPainter(
        text: TextSpan(
          text: '$tickVal',
          style: TextStyle(
            fontSize: 10,
            color: labelColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftPad - tp.width - 6, y - tp.height / 2));
    }

    final count = primaryValues.length;
    List<Offset> toPoints(List<double> values) {
      return List.generate(count, (i) {
        final x = leftPad + (count == 1 ? chartW / 2 : (chartW * i) / (count - 1));
        final y = topPad + chartH * (1 - (values[i] / maxVal).clamp(0.0, 1.0));
        return Offset(x, y);
      });
    }

    Path buildSmoothPath(List<Offset> pts) {
      final path = Path();
      if (pts.isEmpty) return path;
      path.moveTo(pts.first.dx, pts.first.dy);
      for (var i = 0; i < pts.length - 1; i++) {
        final p0 = pts[i];
        final p1 = pts[i + 1];
        final cx = (p0.dx + p1.dx) / 2;
        path.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
      }
      return path;
    }

    final secondaryPts = toPoints(secondaryValues);
    final primaryPts = toPoints(primaryValues);

    // Secondary muted baseline spline
    canvas.drawPath(
      buildSmoothPath(secondaryPts),
      Paint()
        ..color = isDark
            ? const Color(0xFF474E78)
            : const Color(0xFFDDE2EB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    // Primary cyan spline
    canvas.drawPath(
      buildSmoothPath(primaryPts),
      Paint()
        ..color = AppColors.chartCyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    // Peak highlight vertical hairline + amber node + floating tooltip pill
    if (peakIndex >= 0 && peakIndex < primaryPts.length) {
      final peak = primaryPts[peakIndex];
      canvas.drawLine(
        Offset(peak.dx, peak.dy + 6),
        Offset(peak.dx, topPad + chartH),
        Paint()
          ..color = AppColors.chartAmber.withAlpha(155)
          ..strokeWidth = 1.2,
      );

      canvas.drawCircle(
        peak,
        6.5,
        Paint()..color = isDark ? AppColors.darkSurface : Colors.white,
      );
      canvas.drawCircle(
        peak,
        5.0,
        Paint()
          ..color = AppColors.chartAmber
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );

      final tipPainter = TextPainter(
        text: TextSpan(
          text: tooltipLabel,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryText(isDark),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final tipW = tipPainter.width + 18;
      final tipH = tipPainter.height + 8;
      final tipX = (peak.dx - tipW / 2).clamp(leftPad, size.width - tipW - 2);
      final tipY = (peak.dy - tipH - 10).clamp(0.0, topPad + chartH - tipH);
      final tipRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(tipX, tipY, tipW, tipH),
        const Radius.circular(8),
      );
      canvas.drawShadow(
        Path()..addRRect(tipRect),
        Colors.black.withAlpha(isDark ? 90 : 28),
        6,
        false,
      );
      canvas.drawRRect(
        tipRect,
        Paint()..color = isDark ? AppColors.darkElevated : Colors.white,
      );
      canvas.drawRRect(
        tipRect,
        Paint()
          ..color = AppColors.border(isDark)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );
      tipPainter.paint(canvas, Offset(tipX + 9, tipY + 4));
    }

    // X-axis labels
    for (var i = 0; i < labels.length; i++) {
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            fontSize: 10.5,
            color: i == peakIndex
                ? AppColors.primaryText(isDark)
                : labelColor,
            fontWeight: i == peakIndex ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(primaryPts[i].dx - tp.width / 2, topPad + chartH + 6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SplineWorkChartPainter oldDelegate) =>
      oldDelegate.primaryValues != primaryValues ||
      oldDelegate.secondaryValues != secondaryValues ||
      oldDelegate.peakIndex != peakIndex ||
      oldDelegate.isDark != isDark ||
      oldDelegate.tooltipLabel != tooltipLabel;
}

/// "Task Percentage" concentric 3-ring radial progress gauge with dot legend.
class TaskPercentageRingCard extends StatelessWidget {
  const TaskPercentageRingCard({
    super.key,
    required this.totalCount,
    required this.runningCount,
    required this.pendingCount,
    this.onTap,
  });

  final int totalCount;
  final int runningCount;
  final int pendingCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryInk = AppColors.primaryText(isDark);
    final safeTotal = math.max(totalCount, 1);

    final runningFrac = (runningCount / safeTotal).clamp(0.18, 0.92);
    final pendingFrac = (pendingCount / safeTotal).clamp(0.14, 0.85);
    final totalFrac = totalCount > 0 ? 0.78 : 0.12;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Task Percentage',
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: primaryInk,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 224,
          decoration: dashboardCardDecoration(isDark: isDark, radius: 22),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: CustomPaint(
                            painter: _ConcentricTaskRingsPainter(
                              outerFraction: totalFrac,
                              middleFraction: runningFrac,
                              innerFraction: pendingFrac,
                              trackColor: isDark
                                  ? AppColors.darkSurfaceSubtle
                                  : const Color(0xFFF0F1F6),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _RingLegendDot(
                          color: AppColors.kpiIndigoEnd,
                          label: 'Total Task $totalCount',
                          isDark: isDark,
                        ),
                        const SizedBox(height: 10),
                        _RingLegendDot(
                          color: AppColors.chartCoral,
                          label: 'Running ${runningCount.toString().padLeft(2, '0')}',
                          isDark: isDark,
                        ),
                        const SizedBox(height: 10),
                        _RingLegendDot(
                          color: AppColors.kpiTealEnd,
                          label: 'Pending ${pendingCount.toString().padLeft(2, '0')}',
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RingLegendDot extends StatelessWidget {
  const _RingLegendDot({
    required this.color,
    required this.label,
    required this.isDark,
  });

  final Color color;
  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryText(isDark),
            fontFeatures: AppTheme.tabularFeatures,
          ),
        ),
      ],
    );
  }
}

class _ConcentricTaskRingsPainter extends CustomPainter {
  const _ConcentricTaskRingsPainter({
    required this.outerFraction,
    required this.middleFraction,
    required this.innerFraction,
    required this.trackColor,
  });

  final double outerFraction;
  final double middleFraction;
  final double innerFraction;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = (math.min(size.width, size.height) / 2) - 8;
    const strokeW = 7.5;
    const gap = 14.0;

    void drawRing(double radius, double fraction, Color color, double startAngle) {
      if (radius <= 6) return;
      final trackPaint = Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round;
      canvas.drawCircle(center, radius, trackPaint);

      final arcPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        fraction.clamp(0.05, 0.96) * 2 * math.pi,
        false,
        arcPaint,
      );
    }

    drawRing(maxR, outerFraction, AppColors.kpiIndigoEnd, -math.pi * 0.2);
    drawRing(maxR - gap, middleFraction, AppColors.chartCoral, -math.pi * 0.72);
    drawRing(maxR - gap * 2, innerFraction, AppColors.kpiTealEnd, math.pi * 0.08);
  }

  @override
  bool shouldRepaint(covariant _ConcentricTaskRingsPainter oldDelegate) =>
      oldDelegate.outerFraction != outerFraction ||
      oldDelegate.middleFraction != middleFraction ||
      oldDelegate.innerFraction != innerFraction ||
      oldDelegate.trackColor != trackColor;
}

/// Pure white "Work Progress" project card with slim indigo bar and start/end dates.
class WorkProgressCard extends StatelessWidget {
  const WorkProgressCard({
    super.key,
    required this.project,
    required this.onTap,
  });

  final Project project;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryInk = AppColors.primaryText(isDark);
    final muted = AppColors.mutedText(isDark);
    final clamped = project.progress.clamp(0, 100);
    final startEstimate = project.dueDate.subtract(const Duration(days: 28));

    return Container(
      decoration: dashboardCardDecoration(isDark: isDark, radius: 22),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Ongoing Project',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  project.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 15.5,
                    color: primaryInk,
                    height: 1.25,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: clamped / 100.0,
                    minHeight: 7,
                    backgroundColor: isDark
                        ? AppColors.darkSurfaceSubtle
                        : const Color(0xFFEEEEF3),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isDark ? AppColors.canalDark : AppColors.kpiIndigoStart,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$clamped % Complete',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: muted,
                    fontFeatures: AppTheme.tabularFeatures,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: RichText(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 10.5,
                            color: muted,
                            fontFeatures: AppTheme.tabularFeatures,
                          ),
                          children: [
                            TextSpan(
                              text: 'Start Date : ',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: primaryInk,
                              ),
                            ),
                            TextSpan(text: _shortDayMonth(startEstimate)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: RichText(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 10.5,
                            color: muted,
                            fontFeatures: AppTheme.tabularFeatures,
                          ),
                          children: [
                            TextSpan(
                              text: 'End Date : ',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: primaryInk,
                              ),
                            ),
                            TextSpan(text: _shortDayMonth(project.dueDate)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _shortDayMonth(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]}';
  }
}

/// "Working Status" thick donut gauge card showing workspace completion rate.
class WorkingStatusDonutCard extends StatelessWidget {
  const WorkingStatusDonutCard({
    super.key,
    required this.percentage,
    required this.subtitle,
    this.onTap,
  });

  final int percentage;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryInk = AppColors.primaryText(isDark);
    final clamped = percentage.clamp(0, 100);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Working Status',
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: primaryInk,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 198,
          decoration: dashboardCardDecoration(isDark: isDark, radius: 22),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Center(
                child: SizedBox(
                  width: 162,
                  height: 162,
                  child: CustomPaint(
                    painter: _ThickDonutPainter(
                      fraction: clamped / 100.0,
                      trackColor: isDark
                          ? AppColors.darkSurfaceSubtle
                          : const Color(0xFFF3F4F8),
                      arcColor:
                          isDark ? AppColors.canalDark : AppColors.kpiIndigoEnd,
                      labelText: '$clamped%',
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$clamped%',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: primaryInk,
                              fontFeatures: AppTheme.tabularFeatures,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.mutedText(isDark),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ThickDonutPainter extends CustomPainter {
  const _ThickDonutPainter({
    required this.fraction,
    required this.trackColor,
    required this.arcColor,
    required this.labelText,
  });

  final double fraction;
  final Color trackColor;
  final Color arcColor;
  final String labelText;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeW = 24.0;
    final radius = (math.min(size.width, size.height) - strokeW) / 2 - 4;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW,
    );

    final sweep = fraction.clamp(0.02, 1.0) * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..color = arcColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.butt,
    );

    if (fraction >= 0.14) {
      final midAngle = -math.pi / 2 + sweep * 0.62;
      final labelPos = Offset(
        center.dx + math.cos(midAngle) * radius,
        center.dy + math.sin(midAngle) * radius,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: labelText,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(labelPos.dx - tp.width / 2, labelPos.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _ThickDonutPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.arcColor != arcColor ||
      oldDelegate.labelText != labelText;
}

/// Right-hand month calendar card matching the reference dashboard.
class DashboardCalendarPanel extends StatelessWidget {
  const DashboardCalendarPanel({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.taskDates,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onSelectDate,
  });

  final DateTime focusedMonth;
  final DateTime selectedDate;
  final Set<String> taskDates;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onSelectDate;

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  String _key(DateTime d) => '${d.year}-${d.month}-${d.day}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryInk = AppColors.primaryText(isDark);
    final muted = AppColors.mutedText(isDark);
    final accent = AppColors.accent(isDark);

    final firstOfMonth = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final leadingBlanks = (firstOfMonth.weekday - 1) % 7;
    final daysInMonth = DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final prevMonthLastDay = DateTime(focusedMonth.year, focusedMonth.month, 0).day;

    final cells = <({DateTime date, bool inMonth})>[];
    for (var i = leadingBlanks - 1; i >= 0; i--) {
      cells.add((
        date: DateTime(focusedMonth.year, focusedMonth.month - 1, prevMonthLastDay - i),
        inMonth: false,
      ));
    }
    for (var d = 1; d <= daysInMonth; d++) {
      cells.add((
        date: DateTime(focusedMonth.year, focusedMonth.month, d),
        inMonth: true,
      ));
    }
    var nextDay = 1;
    while (cells.length % 7 != 0) {
      cells.add((
        date: DateTime(focusedMonth.year, focusedMonth.month + 1, nextDay++),
        inMonth: false,
      ));
    }

    final monthName = _months[focusedMonth.month - 1];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$monthName ${focusedMonth.year}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: primaryInk,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            _CircleArrowBtn(
              icon: Icons.chevron_left_rounded,
              tooltip: 'Previous month',
              onTap: onPrevMonth,
              isDark: isDark,
            ),
            const SizedBox(width: 6),
            _CircleArrowBtn(
              icon: Icons.chevron_right_rounded,
              tooltip: 'Next month',
              onTap: onNextMonth,
              isDark: isDark,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
          decoration: dashboardCardDecoration(isDark: isDark, radius: 22),
          child: Column(
            children: [
              Row(
                children: [
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        color: primaryInk,
                        fontFamily: theme.textTheme.titleMedium?.fontFamily,
                      ),
                      children: [
                        TextSpan(
                          text: '$monthName ',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(
                          text: '${focusedMonth.year}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            fontFeatures: AppTheme.tabularFeatures,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: onPrevMonth,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(Icons.chevron_left_rounded, size: 17, color: muted),
                    ),
                  ),
                  const SizedBox(width: 2),
                  InkWell(
                    onTap: onNextMonth,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(Icons.chevron_right_rounded, size: 17, color: muted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (var row = 0; row < cells.length ~/ 7; row++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var col = 0; col < 7; col++)
                        Builder(
                          builder: (context) {
                            final cell = cells[row * 7 + col];
                            final isSelected =
                                cell.date.year == selectedDate.year &&
                                    cell.date.month == selectedDate.month &&
                                    cell.date.day == selectedDate.day;
                            final hasTask = taskDates.contains(_key(cell.date));
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => onSelectDate(cell.date),
                                child: Center(
                                  child: Container(
                                    width: 29,
                                    height: 29,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? accent
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Text(
                                          '${cell.date.day}',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: isSelected
                                                ? FontWeight.w800
                                                : (cell.inMonth
                                                    ? FontWeight.w700
                                                    : FontWeight.w500),
                                            color: isSelected
                                                ? (isDark
                                                    ? AppColors.darkCanvas
                                                    : Colors.white)
                                                : (cell.inMonth
                                                    ? primaryInk
                                                    : muted.withAlpha(110)),
                                            fontFeatures: AppTheme.tabularFeatures,
                                          ),
                                        ),
                                        if (hasTask && !isSelected)
                                          Positioned(
                                            bottom: 2.5,
                                            child: Container(
                                              width: 3.5,
                                              height: 3.5,
                                              decoration: BoxDecoration(
                                                color: accent,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CircleArrowBtn extends StatelessWidget {
  const _CircleArrowBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    required this.isDark,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border(isDark)),
            color: AppColors.surface(isDark),
          ),
          child: Icon(icon, size: 17, color: AppColors.mutedText(isDark)),
        ),
      ),
    );
  }
}

/// "Upcoming" staggered horizontal time-axis task rail matching the reference panel.
class UpcomingScheduleRail extends StatelessWidget {
  const UpcomingScheduleRail({
    super.key,
    required this.dateLabel,
    required this.tasks,
    required this.onTaskTap,
    this.onMoreTap,
  });

  final String dateLabel;
  final List<Task> tasks;
  final ValueChanged<Task> onTaskTap;
  final VoidCallback? onMoreTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryInk = AppColors.primaryText(isDark);
    final muted = AppColors.mutedText(isDark);
    final shown = tasks.take(4).toList();
    final stripeColors = [
      AppColors.kpiIndigoEnd,
      AppColors.chartCoral,
      AppColors.kpiTealEnd,
      AppColors.kpiMintEnd,
    ];
    final horizontalAligns = [0.06, 0.56, 0.20, 0.62];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Upcoming',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: primaryInk,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dateLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),
            if (onMoreTap != null)
              TextButton(
                onPressed: onMoreTap,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                ),
                child: const Text(
                  'Schedule',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final label in const ['10 Am', '11 Am', '12 Pm', '1 Pm'])
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: primaryInk,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (shown.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: dashboardCardDecoration(isDark: isDark, radius: 16),
            child: Text(
              'No upcoming tasks scheduled for this date.',
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          )
        else
          Stack(
            children: [
              Positioned.fill(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    3,
                    (_) => Container(
                      width: 1,
                      color: isDark
                          ? AppColors.darkBorder.withAlpha(140)
                          : const Color(0xFFE5E8F0),
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  for (var i = 0; i < shown.length; i++)
                    Padding(
                      padding: EdgeInsets.only(bottom: i == shown.length - 1 ? 0 : 18),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final task = shown[i];
                          final maxCardW = (constraints.maxWidth * 0.68).clamp(150.0, 220.0);
                          final leftOffset = ((constraints.maxWidth - maxCardW) *
                                  horizontalAligns[i % horizontalAligns.length])
                              .clamp(0.0, constraints.maxWidth - maxCardW);
                          final peopleCount = math.max(task.assigneeIds.length, 1);
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: EdgeInsets.only(left: leftOffset),
                              child: SizedBox(
                                width: maxCardW,
                                child: Container(
                                  decoration: dashboardCardDecoration(
                                    isDark: isDark,
                                    radius: 12,
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: () => onTaskTap(task),
                                      child: IntrinsicHeight(
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Container(
                                              width: 3.5,
                                              color: stripeColors[
                                                  i % stripeColors.length],
                                            ),
                                            Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                  11,
                                                  10,
                                                  11,
                                                  10,
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      task.title,
                                                      style: TextStyle(
                                                        fontSize: 11.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: primaryInk,
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    const SizedBox(height: 3),
                                                    Text(
                                                      '${peopleCount.toString().padLeft(2, '0')} ${peopleCount == 1 ? 'Person' : 'People'} · ${DemoConstants.formatDate(task.dueDate)}',
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: muted,
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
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
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}
