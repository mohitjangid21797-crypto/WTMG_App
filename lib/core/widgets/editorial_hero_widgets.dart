import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../data/models/app_user.dart';
import '../constants/app_colors.dart';

/// Segmented horizontal progress bar built from short vertical cyan bars,
/// matching the My Project cards in the dark visual reference.
class SegmentedProgressBar extends StatelessWidget {
  const SegmentedProgressBar({
    super.key,
    required this.progress,
    this.segmentCount = 14,
    this.height = 11,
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final clamped = progress.clamp(0, 100);
    final filledCount =
        clamped == 0 ? 0 : ((clamped / 100.0) * segmentCount).round().clamp(1, segmentCount);
    final fill = activeColor ??
        (clamped >= 100
            ? AppColors.successGreen
            : (isDark ? AppColors.cyanPrimary : AppColors.cyanDeep));
    final track = inactiveColor ??
        (isDark ? const Color(0xFF252E42) : const Color(0xFFD9E6F0));

    return Row(
      children: List.generate(segmentCount, (index) {
        final active = index < filledCount;
        return Expanded(
          child: Container(
            height: height,
            margin: EdgeInsets.only(right: index == segmentCount - 1 ? 0 : 3.5),
            decoration: BoxDecoration(
              color: active ? fill : track,
              borderRadius: BorderRadius.circular(3),
              boxShadow: active && isDark
                  ? [
                      BoxShadow(
                        color: fill.withAlpha(55),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
          ),
        );
      }),
    );
  }
}

/// Overlapping circular collaborator avatars with an optional "+N" overflow label.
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
    final shown = users.take(maxVisible).toList();
    final extra = users.length - shown.length;
    final step = radius * 1.45;
    final stackWidth = radius * 2 + 3 + (shown.length - 1) * step;
    final ringBg = backgroundColor ?? theme.colorScheme.surface;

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
                    padding: const EdgeInsets.all(1.6),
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
            ],
          ),
        ),
        if (suffixLabel != null || extra > 0) ...[
          const SizedBox(width: 6),
          Text(
            suffixLabel ?? '+$extra',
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

/// Top header bar styled after the dark cyan mobile UI reference:
/// avatar with cyan border on left (or Back button), compact muted greeting +
/// bold display name/title, and circular dark notification/search buttons.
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
    final primaryInk = isDark ? Colors.white : AppColors.charcoalInk;
    final accentInk = isDark ? AppColors.cyanPrimary : AppColors.cyanDeep;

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
                    color: accentInk.withAlpha(190),
                    width: 1.6,
                  ),
                ),
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor: avatarColor ?? AppColors.cyanDeep,
                  foregroundColor: Colors.white,
                  child: Text(
                    avatarInitials!,
                    style: const TextStyle(
                      fontSize: 12,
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
                Text(
                  leadingLine,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  accentLine,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: primaryInk,
                    height: 1.18,
                    letterSpacing: -0.35,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: accentInk,
                      fontWeight: FontWeight.w600,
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
        color: isDark ? AppColors.darkSurface : Colors.white,
        shape: CircleBorder(
          side: BorderSide(
            color: theme.colorScheme.outlineVariant.withAlpha(isDark ? 200 : 150),
          ),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isDark ? Colors.white : AppColors.charcoalInk,
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: 8,
                    right: 9,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.cyanPrimary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? AppColors.darkSurface : Colors.white,
                          width: 1.2,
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

/// Dark charcoal/navy hero summary card with bright cyan pill CTA and glowing cyan ring.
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
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.cyanPrimary.withAlpha(isDark ? 64 : 50),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withAlpha(90)
                : AppColors.charcoalInk.withAlpha(28),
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
                ringColor: AppColors.cyanPrimary.withAlpha(24),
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
                          height: 1.3,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: const Color(0xFFB3C0D4),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 14),
                      Container(
                        decoration: BoxDecoration(
                          gradient: AppColors.cyanButtonGradient,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.cyanPrimary.withAlpha(75),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: onButtonTap,
                            borderRadius: BorderRadius.circular(14),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 9,
                              ),
                              child: Text(
                                buttonLabel,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5,
                                ),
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
                  width: 80,
                  height: 80,
                  child: CustomPaint(
                    painter: _RingProgressPainter(
                      fraction: clamped / 100.0,
                      trackColor: AppColors.tealTrack,
                      progressColor: AppColors.cyanPrimary,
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

/// Horizontally scrolling vertical day pills ("MON 08", "TUE 09", ...) matching
/// Screens 2 & 3 of the dark cyan mobile reference.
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
              padding: const EdgeInsets.only(right: 9),
              child: _VerticalDayPill(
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
              padding: const EdgeInsets.only(right: 9),
              child: _VerticalDayPill(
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

class _VerticalDayPill extends StatelessWidget {
  const _VerticalDayPill({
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
    final inactiveBg =
        isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final inactiveBorder =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark ? Colors.white : AppColors.charcoalInk;
    final textMuted = theme.colorScheme.onSurfaceVariant;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        width: 54,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.cyanButtonGradient : null,
          color: selected ? null : inactiveBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.cyanGlow.withAlpha(170) : inactiveBorder,
            width: 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.cyanPrimary.withAlpha(85),
                    blurRadius: 14,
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
                color: selected ? Colors.white.withAlpha(235) : textMuted,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
              maxLines: 1,
            ),
            const SizedBox(height: 4),
            Text(
              dayText,
              style: TextStyle(
                color: selected ? Colors.white : textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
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
                    ? (selected ? Colors.white : AppColors.cyanPrimary)
                    : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dark charcoal rounded calendar/day-strip panel matching the reference.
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
    final surface = isDark ? AppColors.darkSurface : Colors.white;
    final titleInk = isDark ? Colors.white : AppColors.charcoalInk;

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withAlpha(isDark ? 210 : 150),
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(80),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : [
                BoxShadow(
                  color: AppColors.charcoalInk.withAlpha(12),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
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
                  const SizedBox(width: 6),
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
                          fontSize: 17.5,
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
                  const SizedBox(width: 6),
              ],
            ),
            if (days.isNotEmpty && onSelectDate != null) ...[
              const SizedBox(height: 14),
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
              Container(
                height: 46,
                decoration: BoxDecoration(
                  gradient: AppColors.cyanButtonGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.cyanPrimary.withAlpha(65),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onCtaTap,
                    borderRadius: BorderRadius.circular(16),
                    child: Center(
                      child: Text(
                        ctaLabel!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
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
    );
  }
}

/// Signature bright cyan current-time line with rounded cyan time badge,
/// matching the horizontal time marker in Screen 3 of the reference.
class WarmTimeRule extends StatelessWidget {
  const WarmTimeRule({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final timeBadge = label ??
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              gradient: AppColors.cyanButtonGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cyanPrimary.withAlpha(90),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Text(
              timeBadge,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 1.6,
              decoration: BoxDecoration(
                color: AppColors.cyanPrimary,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cyanPrimary.withAlpha(110),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum BentoTone { white, peach, teal }

/// Clean 2-column Bento schedule/summary card adapted to dark charcoal/cyan-navy tones.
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
        bg = AppColors.cyanSoft;
        titleColor = isDark ? Colors.white : AppColors.tealDarker;
        subtitleColor = isDark ? const Color(0xFFB4C5DA) : AppColors.lightMutedText;
        ringColor = AppColors.cyanPrimary.withAlpha(26);
      case BentoTone.peach:
        bg = isDark ? AppColors.darkElevated : AppColors.peachCard;
        titleColor = isDark ? Colors.white : AppColors.charcoalInk;
        subtitleColor =
            isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
        ringColor = AppColors.violetAccent.withAlpha(22);
      case BentoTone.white:
        bg = isDark ? AppColors.darkSurface : Colors.white;
        titleColor = isDark ? Colors.white : AppColors.charcoalInk;
        subtitleColor = theme.colorScheme.onSurfaceVariant;
        ringColor = Colors.transparent;
    }

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: tone == BentoTone.teal
              ? AppColors.cyanPrimary.withAlpha(80)
              : theme.colorScheme.outlineVariant.withAlpha(isDark ? 200 : 145),
        ),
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
                                color: AppColors.cyanPrimary.withAlpha(28),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(
                                icon,
                                size: 18,
                                color: AppColors.cyanPrimary,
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
                                    ? AppColors.cyanPrimary
                                    : AppColors.cyanPrimary.withAlpha(28),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                badgeText!,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: tone == BentoTone.teal
                                      ? Colors.white
                                      : AppColors.cyanPrimary,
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
      ..strokeWidth = 10;

    final center = Offset(size.width * 0.85, size.height * 0.78);
    canvas.drawCircle(center, 34, paint);
    canvas.drawCircle(center, 66, paint);
  }

  @override
  bool shouldRepaint(covariant _ConcentricRingsPainter oldDelegate) =>
      oldDelegate.ringColor != ringColor;
}
