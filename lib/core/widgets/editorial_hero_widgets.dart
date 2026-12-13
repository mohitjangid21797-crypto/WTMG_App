import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../data/models/app_user.dart';
import '../constants/app_colors.dart';

/// Smooth rounded cobalt-blue progress bar matching the Project cards
/// in the attached Task Management UI reference.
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final clamped = progress.clamp(0, 100);
    final fill = activeColor ??
        (clamped >= 100
            ? AppColors.successGreen
            : (isDark ? AppColors.royalBlueBright : AppColors.royalBlue));
    final track = inactiveColor ??
        (isDark ? AppColors.darkElevated : AppColors.iceBlueTint);

    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: clamped / 100.0,
        minHeight: height,
        color: fill,
        backgroundColor: track,
      ),
    );
  }
}

/// Overlapping circular collaborator avatars with a solid royal-blue "+N" circle badge,
/// matching the Project and Ongoing Task cards in the reference.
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
    final showPlusCircle = extra > 0;
    final totalCircles = shown.length + (showPlusCircle ? 1 : 0);
    final step = radius * 1.42;
    final stackWidth = radius * 2 + 4 + (totalCircles - 1) * step;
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
              if (showPlusCircle)
                Positioned(
                  left: shown.length * step,
                  child: Container(
                    padding: const EdgeInsets.all(1.6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ringBg,
                    ),
                    child: CircleAvatar(
                      radius: radius,
                      backgroundColor: AppColors.royalBlue,
                      foregroundColor: Colors.white,
                      child: Text(
                        '+$extra',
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

/// Top header bar matching the crisp light Task Management UI kit:
/// clean avatar on left (or Back button), bold greeting / title + muted slate subtitle,
/// and circular white notification bell & search buttons with hairline borders.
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
    final hasGreetingOnly = leadingLine.trim().isEmpty;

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
                padding: const EdgeInsets.all(1.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant,
                    width: 1.2,
                  ),
                ),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: avatarColor ?? AppColors.royalBlue,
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
                      fontWeight: FontWeight.w600,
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
                    fontSize: 19.5,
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
        color: isDark ? AppColors.darkSurface : Colors.white,
        shape: CircleBorder(
          side: BorderSide(
            color: theme.colorScheme.outlineVariant,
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
                        color: AppColors.royalBlue,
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

/// Crisp cobalt-blue hero summary card with white CTA and progress ring.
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
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.royalBlue.withAlpha(isDark ? 48 : 44),
            blurRadius: 18,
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
                ringColor: Colors.white.withAlpha(24),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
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
                            color: Colors.white.withAlpha(220),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 14),
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: onButtonTap,
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 9,
                            ),
                            child: Text(
                              buttonLabel,
                              style: const TextStyle(
                                color: AppColors.royalBlue,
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
                      trackColor: Colors.white.withAlpha(54),
                      progressColor: Colors.white,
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

/// Clean horizontal weekday + rounded-square royal-blue active day selector
/// matching the Schedule screen in the attached UI kit reference.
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
      height: 68,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          if (showAllDayOption)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: _VerticalDayPill(
                weekday: 'View',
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
              padding: const EdgeInsets.only(right: 6),
              child: _VerticalDayPill(
                weekday: d.weekdayShort,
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
    final textPrimary = isDark ? Colors.white : AppColors.charcoalInk;
    final textMuted = theme.colorScheme.onSurfaceVariant;
    final activeBlue = isDark ? AppColors.royalBlueBright : AppColors.royalBlue;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 46,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              weekday,
              style: TextStyle(
                color: selected ? activeBlue : textMuted,
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
              maxLines: 1,
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 170),
              curve: Curves.easeOutCubic,
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? activeBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: activeBlue.withAlpha(75),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                dayText,
                style: TextStyle(
                  color: selected ? Colors.white : textPrimary,
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
                maxLines: 1,
              ),
            ),
            const SizedBox(height: 3),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasTasks
                    ? (selected ? activeBlue : activeBlue.withAlpha(140))
                    : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Crisp white (or dark slate) rounded calendar/day-strip panel matching the UI kit.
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
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outlineVariant,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.charcoalInk.withAlpha(9),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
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

/// Clean royal-blue current-time badge + horizontal hairline rule.
class WarmTimeRule extends StatelessWidget {
  const WarmTimeRule({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final timeBadge = label ??
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.royalBlue,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              timeBadge,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 1.5,
              color: AppColors.royalBlue.withAlpha(180),
            ),
          ),
        ],
      ),
    );
  }
}

enum BentoTone { white, peach, teal }

/// Clean 2-column Bento schedule/summary card.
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

    switch (tone) {
      case BentoTone.teal:
        bg = isDark ? AppColors.darkPeachCard : AppColors.iceBlueSoft;
        titleColor = isDark ? Colors.white : AppColors.charcoalInk;
        subtitleColor =
            isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
      case BentoTone.peach:
        bg = isDark ? AppColors.darkSurfaceSubtle : AppColors.pastelYellow;
        titleColor = isDark ? Colors.white : AppColors.charcoalInk;
        subtitleColor =
            isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
      case BentoTone.white:
        bg = isDark ? AppColors.darkSurface : Colors.white;
        titleColor = isDark ? Colors.white : AppColors.charcoalInk;
        subtitleColor = theme.colorScheme.onSurfaceVariant;
    }

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: tone == BentoTone.teal
              ? AppColors.royalBlue.withAlpha(130)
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
                            color: AppColors.royalBlue.withAlpha(24),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            icon,
                            size: 18,
                            color: AppColors.royalBlue,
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
                            color: AppColors.royalBlue.withAlpha(24),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            badgeText!,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.royalBlue,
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
      ..strokeWidth = 10;

    final center = Offset(size.width * 0.85, size.height * 0.78);
    canvas.drawCircle(center, 34, paint);
    canvas.drawCircle(center, 66, paint);
  }

  @override
  bool shouldRepaint(covariant _ConcentricRingsPainter oldDelegate) =>
      oldDelegate.ringColor != ringColor;
}
