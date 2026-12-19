import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../data/models/app_user.dart';
import '../constants/app_colors.dart';

/// Segmented canal-cyan pill progress bar matching the dark task-management
/// reference aesthetic.
class SegmentedProgressBar extends StatelessWidget {
  const SegmentedProgressBar({
    super.key,
    required this.progress,
    this.segmentCount = 14,
    this.height = 6.5,
    this.activeColor,
    this.inactiveColor,
  });

  final int progress;
  final int segmentCount;
  final double height;
  final Color? activeColor;
  final Color? inactiveColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final clamped = progress.clamp(0, 100);
    final fill = activeColor ?? AppColors.accent(isDark);
    final track = inactiveColor ??
        (isDark ? AppColors.canalDarkTrack : AppColors.canalLightTint);

    return Semantics(
      label: '$clamped% complete',
      value: '$clamped%',
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _SegmentedProgressPainter(
            progress: clamped / 100.0,
            segmentCount: segmentCount,
            activeColor: fill,
            inactiveColor: track,
          ),
        ),
      ),
    );
  }
}

class _SegmentedProgressPainter extends CustomPainter {
  const _SegmentedProgressPainter({
    required this.progress,
    required this.segmentCount,
    required this.activeColor,
    required this.inactiveColor,
  });

  final double progress;
  final int segmentCount;
  final Color activeColor;
  final Color inactiveColor;

  @override
  void paint(Canvas canvas, Size size) {
    final count = segmentCount.clamp(4, 30);
    const gap = 3.0;
    final totalGap = gap * (count - 1);
    final segWidth = ((size.width - totalGap) / count).clamp(2.0, size.width);
    final filledCount = (progress.clamp(0.0, 1.0) * count).round();
    final radius = Radius.circular(size.height / 2);

    final activePaint = Paint()..color = activeColor;
    final inactivePaint = Paint()..color = inactiveColor;

    var x = 0.0;
    for (var i = 0; i < count; i++) {
      final w = i == count - 1
          ? (size.width - x).clamp(2.0, size.width)
          : segWidth;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 0, w, size.height),
          radius,
        ),
        i < filledCount ? activePaint : inactivePaint,
      );
      x += w + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentedProgressPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.segmentCount != segmentCount ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.inactiveColor != inactiveColor;
}

/// Horizontal workload / status breakdown gauge painted cleanly with CustomPainter
/// and paired with an accessible icon + tabular count legend.
class WorkloadGauge extends StatelessWidget {
  const WorkloadGauge({
    super.key,
    required this.doneCount,
    required this.activeCount,
    required this.reviewCount,
    required this.overdueCount,
    this.title = 'Workload Pulse',
  });

  final int doneCount;
  final int activeCount;
  final int reviewCount;
  final int overdueCount;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final total = doneCount + activeCount + reviewCount + overdueCount;

    final entries = [
      (
        'Done',
        doneCount,
        AppColors.success(isDark),
        Icons.check_circle_outline_rounded,
      ),
      (
        'Active',
        activeCount,
        AppColors.accent(isDark),
        Icons.timelapse_rounded,
      ),
      (
        'Review / Due',
        reviewCount,
        AppColors.warning(isDark),
        Icons.rate_review_outlined,
      ),
      (
        'Overdue / Blocked',
        overdueCount,
        AppColors.danger(isDark),
        Icons.warning_amber_rounded,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryText(isDark),
                ),
              ),
            ),
            Text(
              '$total total',
              style: theme.textTheme.labelSmall?.copyWith(
                fontFeatures: AppTheme.tabularFeatures,
                color: AppColors.mutedText(isDark),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 8,
          child: CustomPaint(
            painter: _WorkloadGaugePainter(
              counts: entries.map((e) => e.$2).toList(),
              colors: entries.map((e) => e.$3).toList(),
              emptyColor: isDark
                  ? AppColors.canalDarkTrack
                  : AppColors.canalLightTint,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: entries.map((e) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(e.$4, size: 13.5, color: e.$3),
                const SizedBox(width: 4),
                Text(
                  '${e.$1}: ${e.$2}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.mutedText(isDark),
                    fontWeight: FontWeight.w700,
                    fontFeatures: AppTheme.tabularFeatures,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _WorkloadGaugePainter extends CustomPainter {
  const _WorkloadGaugePainter({
    required this.counts,
    required this.colors,
    required this.emptyColor,
  });

  final List<int> counts;
  final List<Color> colors;
  final Color emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    final total = counts.fold<int>(0, (sum, c) => sum + c);
    if (total <= 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(size.height / 2),
        ),
        Paint()..color = emptyColor,
      );
      return;
    }

    final nonZeroIndices = <int>[];
    for (var i = 0; i < counts.length; i++) {
      if (counts[i] > 0) nonZeroIndices.add(i);
    }
    const gap = 3.0;
    final availableWidth =
        (size.width - gap * (nonZeroIndices.length - 1)).clamp(1.0, size.width);

    var cursorX = 0.0;
    for (var k = 0; k < nonZeroIndices.length; k++) {
      final idx = nonZeroIndices[k];
      final w = k == nonZeroIndices.length - 1
          ? (size.width - cursorX).clamp(4.0, size.width)
          : ((counts[idx] / total) * availableWidth).clamp(6.0, availableWidth);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cursorX, 0, w, size.height),
          Radius.circular(size.height / 2),
        ),
        Paint()..color = colors[idx],
      );
      cursorX += w + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _WorkloadGaugePainter oldDelegate) =>
      oldDelegate.counts != counts ||
      oldDelegate.colors != colors ||
      oldDelegate.emptyColor != emptyColor;
}

/// Overlapping circular avatars with a canal-accent `"+N"` overflow badge.
class UserAvatarStack extends StatelessWidget {
  const UserAvatarStack({
    super.key,
    required this.users,
    this.maxVisible = 3,
    this.radius = 12,
    this.backgroundColor,
    this.suffixLabel,
  });

  final List<AppUser> users;
  final int maxVisible;
  final double radius;
  final Color? backgroundColor;
  final String? suffixLabel;

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final shown = users.take(maxVisible).toList();
    final extra = users.length - shown.length;
    final showPlusCircle = extra > 0;
    final totalCircles = shown.length + (showPlusCircle ? 1 : 0);
    final step = radius * 1.42;
    final stackWidth = radius * 2 + 4 + (totalCircles - 1) * step;
    final ringBg = backgroundColor ?? theme.colorScheme.surface;
    final accent = AppColors.accent(isDark);
    final onAccent = AppColors.onAccent(isDark);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: stackWidth,
          height: radius * 2 + 4,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < shown.length; i++)
                Positioned(
                  left: i * step,
                  child: Container(
                    padding: const EdgeInsets.all(1.8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ringBg,
                    ),
                    child: CircleAvatar(
                      radius: radius,
                      backgroundColor: shown[i].avatarColor,
                      foregroundColor: Colors.white,
                      child: Text(
                        shown[i].initials,
                        style: TextStyle(
                          fontSize: radius * 0.72,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              if (showPlusCircle)
                Positioned(
                  left: shown.length * step,
                  child: Container(
                    padding: const EdgeInsets.all(1.8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ringBg,
                    ),
                    child: CircleAvatar(
                      radius: radius,
                      backgroundColor: accent,
                      foregroundColor: onAccent,
                      child: Text(
                        '+$extra',
                        style: TextStyle(
                          fontSize: radius * 0.68,
                          fontWeight: FontWeight.w800,
                          fontFeatures: AppTheme.tabularFeatures,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (suffixLabel != null && !showPlusCircle) ...[
          const SizedBox(width: 6),
          Text(
            suffixLabel!,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}

/// Top header bar for WTMG Canal & River design system with avatar, title,
/// subtitle, optional back/search actions, and notification bell.
class EditorialTopBar extends StatelessWidget {
  const EditorialTopBar({
    super.key,
    required this.leadingLine,
    required this.accentLine,
    this.subtitle,
    this.avatarInitials,
    this.avatarColor,
    this.unreadCount = 0,
    this.onAvatarTap,
    this.onNotificationsTap,
    this.onSearchTap,
    this.onBackTap,
  });

  final String leadingLine;
  final String accentLine;
  final String? subtitle;
  final String? avatarInitials;
  final Color? avatarColor;
  final int unreadCount;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onSearchTap;
  final VoidCallback? onBackTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryInk = AppColors.primaryText(isDark);
    final hasGreetingOnly = leadingLine.trim().isEmpty;
    final accent = AppColors.accent(isDark);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (onBackTap != null) ...[
            _CircularHeaderAction(
              tooltip: 'Back',
              icon: Icons.arrow_back_rounded,
              onTap: onBackTap!,
            ),
            const SizedBox(width: 12),
          ] else if (avatarInitials != null) ...[
            GestureDetector(
              onTap: onAvatarTap,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: accent.withAlpha(isDark ? 160 : 90),
                    width: 1.4,
                  ),
                ),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: avatarColor ?? accent,
                  foregroundColor: Colors.white,
                  child: Text(
                    avatarInitials!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!hasGreetingOnly) ...[
                  Text(
                    leadingLine,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                ],
                Text(
                  accentLine,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: primaryInk,
                    height: 1.18,
                    letterSpacing: -0.4,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onSearchTap != null) ...[
                _CircularHeaderAction(
                  tooltip: 'Search workspace',
                  icon: Icons.search_rounded,
                  onTap: onSearchTap!,
                ),
                const SizedBox(width: 8),
              ],
              if (onNotificationsTap != null)
                _CircularHeaderAction(
                  tooltip: 'Notifications',
                  icon: Icons.notifications_none_rounded,
                  badgeCount: unreadCount,
                  onTap: onNotificationsTap!,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CircularHeaderAction extends StatelessWidget {
  const _CircularHeaderAction({
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.badgeCount = 0,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surface(isDark),
        shape: CircleBorder(
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: AppColors.primaryText(isDark),
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: 9,
                    right: 10,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.danger(isDark),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.surface(isDark),
                          width: 1.4,
                        ),
                      ),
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

/// Canal & River deep teal-gradient hero summary card with concentric rings
/// and crisp white/canal-cyan completion ring.
class TealProgressHeroCard extends StatelessWidget {
  const TealProgressHeroCard({
    super.key,
    required this.headline,
    this.subtitle,
    required this.buttonLabel,
    required this.onButtonTap,
    required this.progressPercent,
    this.centerLabel,
  });

  final String headline;
  final String? subtitle;
  final String buttonLabel;
  final VoidCallback onButtonTap;
  final int progressPercent;
  final String? centerLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final clamped = progressPercent.clamp(0, 100);
    final ringAccent = isDark ? AppColors.canalDark : Colors.white;

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.canalHeroGradient(isDark: isDark),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.accent(isDark).withAlpha(isDark ? 90 : 40),
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : AppColors.canalLight)
                .withAlpha(isDark ? 90 : 38),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _ConcentricRingsPainter(
                ringColor: Colors.white.withAlpha(isDark ? 12 : 18),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        headline,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16.5,
                          height: 1.28,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withAlpha(205),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 14),
                      Material(
                        color: isDark ? AppColors.canalDark : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: onButtonTap,
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 9,
                            ),
                            child: Text(
                              buttonLabel,
                              style: TextStyle(
                                color: isDark
                                    ? AppColors.darkCanvas
                                    : AppColors.canalLight,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                SizedBox(
                  width: 78,
                  height: 78,
                  child: CustomPaint(
                    painter: _RingProgressPainter(
                      fraction: clamped / 100.0,
                      trackColor: isDark
                          ? AppColors.canalDarkTrack
                          : Colors.white.withAlpha(55),
                      progressColor: ringAccent,
                    ),
                    child: Center(
                      child: Text(
                        centerLabel ?? '$clamped%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          fontFeatures: AppTheme.tabularFeatures,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EditorialDayOption {
  const EditorialDayOption({
    required this.date,
    required this.dayNumber,
    required this.weekdayShort,
    this.hasTasks = false,
  });

  final DateTime date;
  final String dayNumber;
  final String weekdayShort;
  final bool hasTasks;
}

/// Horizontal date-strip selector with canal-cyan active day tile.
class DayPillSelector extends StatelessWidget {
  const DayPillSelector({
    super.key,
    required this.days,
    required this.selectedDate,
    required this.onSelectDate,
    this.showAllDayOption = false,
    this.allowDeselect = true,
  });

  final List<EditorialDayOption> days;
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onSelectDate;
  final bool showAllDayOption;
  final bool allowDeselect;

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 74,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          if (showAllDayOption)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _VerticalDayTile(
                weekday: 'VIEW',
                dayText: 'All',
                selected: selectedDate == null,
                hasTasks: false,
                onTap: () => onSelectDate(null),
              ),
            ),
          ...days.map((d) {
            final selected =
                selectedDate != null && _sameDay(d.date, selectedDate!);
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _VerticalDayTile(
                weekday: d.weekdayShort.toUpperCase(),
                dayText: d.dayNumber,
                selected: selected,
                hasTasks: d.hasTasks,
                onTap: () => onSelectDate(
                  allowDeselect && selected ? null : d.date,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _VerticalDayTile extends StatelessWidget {
  const _VerticalDayTile({
    required this.weekday,
    required this.dayText,
    required this.selected,
    required this.hasTasks,
    required this.onTap,
  });

  final String weekday;
  final String dayText;
  final bool selected;
  final bool hasTasks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final accent = AppColors.accent(isDark);
    final onAccent = AppColors.onAccent(isDark);
    final unselectedBg =
        isDark ? AppColors.darkSurfaceSubtle : AppColors.lightCanvas;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 170),
        curve: Curves.easeOutCubic,
        width: 52,
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: selected ? accent : unselectedBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? accent : theme.colorScheme.outlineVariant,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: accent.withAlpha(isDark ? 95 : 55),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              weekday,
              style: TextStyle(
                color: selected ? onAccent : AppColors.mutedText(isDark),
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                letterSpacing: 0.4,
              ),
              maxLines: 1,
            ),
            const SizedBox(height: 3),
            Text(
              dayText,
              style: TextStyle(
                color: selected ? onAccent : AppColors.primaryText(isDark),
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                fontFeatures: AppTheme.tabularFeatures,
              ),
              maxLines: 1,
            ),
            const SizedBox(height: 3),
            Container(
              width: 4.5,
              height: 4.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasTasks
                    ? (selected ? onAccent : accent)
                    : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rounded-18 calendar/day-strip header panel for Home & My Tasks.
class TealCalendarHeaderCard extends StatelessWidget {
  const TealCalendarHeaderCard({
    super.key,
    required this.headerTitle,
    this.subtitle,
    this.onPrevTap,
    this.onNextTap,
    this.leadingIcon,
    this.trailingAction,
    this.days = const [],
    this.selectedDate,
    this.onSelectDate,
    this.showAllDayOption = false,
    this.ctaLabel,
    this.onCtaTap,
    this.extraChild,
  });

  final String headerTitle;
  final String? subtitle;
  final VoidCallback? onPrevTap;
  final VoidCallback? onNextTap;
  final Widget? leadingIcon;
  final Widget? trailingAction;
  final List<EditorialDayOption> days;
  final DateTime? selectedDate;
  final ValueChanged<DateTime?>? onSelectDate;
  final bool showAllDayOption;
  final String? ctaLabel;
  final VoidCallback? onCtaTap;
  final Widget? extraChild;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = AppColors.surface(isDark);
    final titleInk = AppColors.primaryText(isDark);

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outlineVariant,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(75),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : [
                BoxShadow(
                  color: AppColors.lightPrimaryInk.withAlpha(10),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (leadingIcon != null)
                  leadingIcon!
                else if (onPrevTap != null)
                  IconButton(
                    tooltip: 'Previous',
                    icon: Icon(
                      Icons.chevron_left_rounded,
                      color: titleInk,
                      size: 24,
                    ),
                    onPressed: onPrevTap,
                  )
                else
                  const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: (onPrevTap == null && leadingIcon == null)
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    children: [
                      Text(
                        headerTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: titleInk,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                        textAlign: (onPrevTap == null && leadingIcon == null)
                            ? TextAlign.start
                            : TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: (onPrevTap == null && leadingIcon == null)
                              ? TextAlign.start
                              : TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailingAction != null)
                  trailingAction!
                else if (onNextTap != null)
                  IconButton(
                    tooltip: 'Next',
                    icon: Icon(
                      Icons.chevron_right_rounded,
                      color: titleInk,
                      size: 24,
                    ),
                    onPressed: onNextTap,
                  )
                else
                  const SizedBox(width: 4),
              ],
            ),
            if (days.isNotEmpty && onSelectDate != null) ...[
              const SizedBox(height: 12),
              DayPillSelector(
                days: days,
                selectedDate: selectedDate,
                onSelectDate: onSelectDate!,
                showAllDayOption: showAllDayOption,
              ),
            ],
            if (extraChild != null) ...[
              const SizedBox(height: 12),
              extraChild!,
            ],
            if (ctaLabel != null && onCtaTap != null) ...[
              const SizedBox(height: 14),
              FilledButton(
                onPressed: onCtaTap,
                child: Text(ctaLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Crisp current-time canal-cyan pill badge + horizontal hairline rule.
class WarmTimeRule extends StatelessWidget {
  const WarmTimeRule({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final timeBadge = label ??
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final accent = AppColors.accent(isDark);
    final onAccent = AppColors.onAccent(isDark);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              timeBadge,
              style: TextStyle(
                color: onAccent,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                fontFeatures: AppTheme.tabularFeatures,
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 1.5,
              color: accent.withAlpha(isDark ? 165 : 90),
            ),
          ),
        ],
      ),
    );
  }
}

enum BentoTone { white, peach, teal }

class BentoScheduleCard extends StatelessWidget {
  const BentoScheduleCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.tone = BentoTone.white,
    this.icon,
    this.badgeText,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final BentoTone tone;
  final IconData? icon;
  final String? badgeText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);

    final Color bg;
    final Color titleColor = AppColors.primaryText(isDark);
    final Color subtitleColor = AppColors.mutedText(isDark);

    switch (tone) {
      case BentoTone.teal:
        bg = AppColors.elevatedSurface(isDark);
      case BentoTone.peach:
        bg = isDark ? AppColors.scheduleAmberDark : AppColors.scheduleAmberLight;
      case BentoTone.white:
        bg = AppColors.surface(isDark);
    }

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: tone == BentoTone.teal
              ? accent.withAlpha(110)
              : theme.colorScheme.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (icon != null || badgeText != null) ...[
                  Row(
                    children: [
                      if (icon != null)
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: accent.withAlpha(22),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(
                            icon,
                            size: 18,
                            color: accent,
                          ),
                        ),
                      if (badgeText != null) ...[
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withAlpha(22),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            badgeText!,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: accent,
                              fontFeatures: AppTheme.tabularFeatures,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    height: 1.25,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: subtitleColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingProgressPainter extends CustomPainter {
  const _RingProgressPainter({
    required this.fraction,
    required this.trackColor,
    required this.progressColor,
  });

  final double fraction;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 6;
    const strokeWidth = 8.0;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    final sweep = (fraction.clamp(0.0, 1.0)) * 2 * math.pi;
    if (sweep > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweep,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingProgressPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}

class _ConcentricRingsPainter extends CustomPainter {
  const _ConcentricRingsPainter({required this.ringColor});

  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9;

    final center = Offset(size.width * 0.85, size.height * 0.78);
    canvas.drawCircle(center, 34, paint);
    canvas.drawCircle(center, 66, paint);
  }

  @override
  bool shouldRepaint(covariant _ConcentricRingsPainter oldDelegate) =>
      oldDelegate.ringColor != ringColor;
}
