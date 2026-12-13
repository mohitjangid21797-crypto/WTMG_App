import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';

/// Clean editorial top bar matching the mockup:
/// two-line title with warm amber accent text on the left,
/// search / notification bell (with amber dot) / profile avatar on the right.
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
    final primaryInk = isDark ? Colors.white : AppColors.tealDeep;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onBackTap != null) ...[
            IconButton(
              tooltip: 'Back',
              icon: Icon(Icons.chevron_left_rounded, size: 28, color: primaryInk),
              onPressed: onBackTap,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 40),
            ),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  leadingLine,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: primaryInk,
                    height: 1.18,
                    letterSpacing: -0.4,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  accentLine,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.amberAccent,
                    height: 1.18,
                    letterSpacing: -0.4,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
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
              if (onSearchTap != null)
                IconButton(
                  tooltip: 'Search workspace',
                  icon: Icon(Icons.search_rounded, color: primaryInk, size: 22),
                  onPressed: onSearchTap,
                ),
              if (onNotificationsTap != null)
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: onNotificationsTap,
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        Icons.notifications_rounded,
                        color: primaryInk,
                        size: 23,
                      ),
                      if (unreadCount > 0)
                        Positioned(
                          top: -1,
                          right: -1,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: AppColors.amberAccent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark
                                    ? AppColors.darkCanvas
                                    : AppColors.lightCanvas,
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              if (avatarInitials != null) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: onAvatarTap,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.amberAccent,
                        width: 1.6,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: avatarColor ?? AppColors.tealDeep,
                      foregroundColor: Colors.white,
                      child: Text(
                        avatarInitials!,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Deep Petrol-Teal hero summary card with warm amber pill CTA and circular progress ring.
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

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.azureHeroGradient(isDark: isDark),
        borderRadius: BorderRadius.circular(26),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.tealDeep.withAlpha(46),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _ConcentricRingsPainter(
                ringColor: AppColors.tealRingTint.withAlpha(135),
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
                          fontWeight: FontWeight.w700,
                          fontSize: 16.5,
                          height: 1.32,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withAlpha(195),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 14),
                      Material(
                        color: AppColors.amberAccent,
                        borderRadius: BorderRadius.circular(24),
                        child: InkWell(
                          onTap: onButtonTap,
                          borderRadius: BorderRadius.circular(24),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 9,
                            ),
                            child: Text(
                              buttonLabel,
                              style: const TextStyle(
                                color: Colors.white,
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
                const SizedBox(width: 14),
                SizedBox(
                  width: 82,
                  height: 82,
                  child: CustomPaint(
                    painter: _RingProgressPainter(
                      fraction: clamped / 100.0,
                      trackColor: AppColors.tealTrack,
                      progressColor: AppColors.amberAccent,
                    ),
                    child: Center(
                      child: Text(
                        centerLabel ?? '$clamped%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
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

/// Deep Petrol-Teal rounded top showcase block matching Screen 2 of the mockup:
/// navigation header (< Title >), selectable date strip with warm amber circle,
/// optional filter strip, and full-width warm amber pill CTA button.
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

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.azureHeroGradient(isDark: isDark),
        borderRadius: BorderRadius.circular(28),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.tealDeep.withAlpha(50),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _ConcentricRingsPainter(
                ringColor: AppColors.tealRingTint.withAlpha(130),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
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
                        icon: const Icon(
                          Icons.chevron_left_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                        onPressed: onPrevTap,
                      )
                    else
                      const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            headerTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (subtitle != null && subtitle!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white.withAlpha(190),
                              ),
                              textAlign: TextAlign.center,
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
                        icon: const Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                        onPressed: onNextTap,
                      )
                    else
                      const SizedBox(width: 8),
                  ],
                ),
                if (days.isNotEmpty && onSelectDate != null) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 74,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        if (showAllDayOption)
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: _TealDayItem(
                              weekday: 'All',
                              dayText: 'All',
                              selected: selectedDate == null,
                              hasTasks: false,
                              onTap: () => onSelectDate!(null),
                            ),
                          ),
                        ...days.map((d) {
                          final selected = selectedDate != null &&
                              _sameDay(d.date, selectedDate!);
                          return Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: _TealDayItem(
                              weekday: d.weekdayShort,
                              dayText: d.dayNumber,
                              selected: selected,
                              hasTasks: d.hasTasks,
                              onTap: () =>
                                  onSelectDate!(selected ? null : d.date),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
                if (extraChild != null) ...[
                  const SizedBox(height: 12),
                  extraChild!,
                ],
                if (ctaLabel != null && onCtaTap != null) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 48,
                    child: Material(
                      color: AppColors.amberAccent,
                      borderRadius: BorderRadius.circular(24),
                      child: InkWell(
                        onTap: onCtaTap,
                        borderRadius: BorderRadius.circular(24),
                        child: Center(
                          child: Text(
                            ctaLabel!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TealDayItem extends StatelessWidget {
  const _TealDayItem({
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
    return GestureDetector(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 50),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              weekday,
              style: TextStyle(
                color: Colors.white.withAlpha(selected ? 255 : 175),
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
              maxLines: 1,
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.amberAccent : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Text(
                dayText,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
                maxLines: 1,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasTasks
                    ? (selected ? Colors.white : AppColors.amberAccent)
                    : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Signature warm amber horizontal timeline divider with hollow circle on the left.
class WarmTimeRule extends StatelessWidget {
  const WarmTimeRule({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          if (label != null) ...[
            Text(
              label!,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.amberDeep,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(width: 8),
          ],
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).scaffoldBackgroundColor,
              border: Border.all(color: AppColors.amberAccent, width: 2),
            ),
          ),
          Expanded(
            child: Container(
              height: 1.5,
              color: AppColors.amberAccent,
            ),
          ),
        ],
      ),
    );
  }
}

enum BentoTone { white, peach, teal }

/// Clean 2-column Bento schedule/summary card matching Screen 1's Today's Schedule.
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

    final Color bg;
    final Color titleColor;
    final Color subtitleColor;
    final Color ringColor;

    switch (tone) {
      case BentoTone.teal:
        bg = AppColors.tealDeep;
        titleColor = Colors.white;
        subtitleColor = Colors.white.withAlpha(190);
        ringColor = AppColors.tealRingTint.withAlpha(140);
      case BentoTone.peach:
        bg = isDark ? AppColors.darkPeachCard : AppColors.peachCard;
        titleColor = isDark ? Colors.white : AppColors.tealDeep;
        subtitleColor =
            isDark ? AppColors.darkMutedText : AppColors.slateLabel;
        ringColor = isDark
            ? AppColors.amberAccent.withAlpha(24)
            : AppColors.peachRingTint.withAlpha(190);
      case BentoTone.white:
        bg = isDark ? AppColors.darkSurface : Colors.white;
        titleColor = isDark ? Colors.white : AppColors.tealDeep;
        subtitleColor = theme.colorScheme.onSurfaceVariant;
        ringColor = Colors.transparent;
    }

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
        border: tone == BentoTone.white
            ? Border.all(
                color: theme.colorScheme.outlineVariant.withAlpha(140),
              )
            : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.charcoalInk.withAlpha(9),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              if (ringColor != Colors.transparent)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ConcentricRingsPainter(ringColor: ringColor),
                  ),
                ),
              Padding(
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
                                color: tone == BentoTone.teal
                                    ? Colors.white.withAlpha(28)
                                    : AppColors.amberAccent.withAlpha(32),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(
                                icon,
                                size: 18,
                                color: tone == BentoTone.teal
                                    ? AppColors.amberAccent
                                    : AppColors.amberDeep,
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
                                color: tone == BentoTone.teal
                                    ? AppColors.amberAccent
                                    : AppColors.tealDeep.withAlpha(16),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                badgeText!,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: tone == BentoTone.teal
                                      ? Colors.white
                                      : titleColor,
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
            ],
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
    const strokeWidth = 8.5;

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
      ..strokeWidth = 12;

    final center = Offset(size.width * 0.85, size.height * 0.78);
    canvas.drawCircle(center, 34, paint);
    canvas.drawCircle(center, 66, paint);
  }

  @override
  bool shouldRepaint(covariant _ConcentricRingsPainter oldDelegate) =>
      oldDelegate.ringColor != ringColor;
}
