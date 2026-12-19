import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../data/models/app_user.dart';
import '../../data/models/project.dart';
import '../../data/models/task.dart';
import '../../data/models/task_priority.dart';
import '../constants/app_colors.dart';
import 'editorial_hero_widgets.dart';

/// Clean circular icon button matching the top header actions in all three
/// reference screens (`<`, `+`, bell with coral dot, calendar, `⋮`).
class CircularIconBadgeButton extends StatelessWidget {
  const CircularIconBadgeButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.showDot = false,
    this.size = 42,
    this.iconSize = 20,
    this.backgroundColor,
    this.iconColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final bool showDot;
  final double size;
  final double iconSize;
  final Color? backgroundColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = backgroundColor ?? AppColors.surface(isDark);
    final fg = iconColor ?? AppColors.primaryText(isDark);

    final button = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.border(isDark),
          width: 1,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.navyPrimary.withAlpha(10),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: iconSize, color: fg),
              if (showDot)
                Positioned(
                  top: 9,
                  right: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.danger(isDark),
                      shape: BoxShape.circle,
                      border: Border.all(color: bg, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

/// Solid black rounded-pill announcement banner (`You have N tasks today` + `×`).
class AnnouncementPillBanner extends StatelessWidget {
  const AnnouncementPillBanner({
    super.key,
    required this.message,
    required this.onDismiss,
    this.onTap,
    this.icon = Icons.chat_rounded,
  });

  final String message;
  final VoidCallback onDismiss;
  final VoidCallback? onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bannerColor = AppColors.banner(isDark);

    return Material(
      color: bannerColor,
      borderRadius: BorderRadius.circular(99),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(24),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 17,
                  color: AppColors.infoBubble,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    fontFeatures: AppTheme.tabularFeatures,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: 'Dismiss notice',
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onDismiss,
                    child: const SizedBox(
                      width: 34,
                      height: 34,
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.inkBanner,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Filter pill tab matching the reference row:
/// Selected = solid midnight-navy pill with white circular count badge.
/// Unselected = clean soft white pill with dark circular count badge.
class FilterCountPill extends StatelessWidget {
  const FilterCountPill({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final onAccent = AppColors.onAccent(isDark);
    final bg = selected
        ? accent
        : (isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurface);
    final fg = selected ? onAccent : AppColors.primaryText(isDark);
    final badgeBg = selected
        ? (isDark ? AppColors.darkCanvas : Colors.white)
        : (isDark ? AppColors.darkElevated : AppColors.lightPrimaryInk);
    final badgeFg = selected
        ? (isDark ? AppColors.darkPrimaryInk : AppColors.navyPrimary)
        : Colors.white;

    return Material(
      color: bg,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? accent : AppColors.border(isDark),
          width: 1,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            14,
            8,
            count != null ? 8 : 14,
            8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 7),
                Container(
                  constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color: badgeFg,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      fontFeatures: AppTheme.tabularFeatures,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Soft dot priority pill (`• High Priority`, `• Low Priority`).
class PriorityDotBadge extends StatelessWidget {
  const PriorityDotBadge({
    super.key,
    required this.priority,
  });

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color color;
    final Color bg;
    switch (priority) {
      case TaskPriority.urgent:
      case TaskPriority.high:
        color = AppColors.danger(isDark);
        bg = isDark ? const Color(0xFF341A1D) : AppColors.errorSoft;
      case TaskPriority.medium:
        color = AppColors.warning(isDark);
        bg = isDark ? const Color(0xFF332612) : AppColors.reviewSoft;
      case TaskPriority.low:
        color = AppColors.success(isDark);
        bg = isDark ? const Color(0xFF142E28) : AppColors.emeraldSoft;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5.5,
            height: 5.5,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              '${priority.label} Priority',
              style: TextStyle(
                color: AppColors.primaryText(isDark),
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Project progress card used both in the 2-column Home bento grid and
/// full-width in the Timeline / Schedule view.
class CompactProjectProgressCard extends StatelessWidget {
  const CompactProjectProgressCard({
    super.key,
    required this.project,
    required this.members,
    required this.onTap,
    this.onMenuTap,
    this.compact = false,
  });

  final Project project;
  final List<AppUser> members;
  final VoidCallback onTap;
  final VoidCallback? onMenuTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = AppColors.surface(isDark);

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border(isDark)),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(65),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ]
            : [
                BoxShadow(
                  color: AppColors.navyPrimary.withAlpha(10),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(compact ? 14 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        project.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontSize: compact ? 14.5 : 16,
                          fontWeight: FontWeight.w800,
                          height: 1.24,
                          color: AppColors.primaryText(isDark),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: onMenuTap ?? onTap,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.more_vert_rounded,
                          size: 18,
                          color: AppColors.primaryText(isDark),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  project.description.trim().isNotEmpty
                      ? project.description
                      : project.visibilityLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedText(isDark),
                    fontSize: 11.5,
                    height: 1.32,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 11),
                if (members.isNotEmpty) ...[
                  UserAvatarStack(
                    users: members,
                    maxVisible: 3,
                    radius: compact ? 11.5 : 12.5,
                    backgroundColor: bg,
                  ),
                  const SizedBox(height: 11),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.mutedText(isDark),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${project.progress}%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.primaryText(isDark),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        fontFeatures: AppTheme.tabularFeatures,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SegmentedProgressBar(
                  progress: project.progress,
                  height: 6,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact scheduled task / meeting card matching the reference 2-column cards:
/// Title + `⋮`, `Time` row, soft priority dot pill, and subtle footer link strip.
class CompactMeetingTaskCard extends StatelessWidget {
  const CompactMeetingTaskCard({
    super.key,
    required this.task,
    required this.footerLabel,
    required this.onTap,
    this.onMenuTap,
  });

  final Task task;
  final String footerLabel;
  final VoidCallback onTap;
  final VoidCallback? onMenuTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = AppColors.surface(isDark);

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border(isDark)),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(65),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ]
            : [
                BoxShadow(
                  color: AppColors.navyPrimary.withAlpha(10),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          height: 1.24,
                          color: AppColors.primaryText(isDark),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: onMenuTap ?? onTap,
                      child: Icon(
                        Icons.more_vert_rounded,
                        size: 18,
                        color: AppColors.primaryText(isDark),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Time',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.mutedText(isDark),
                        fontSize: 11,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        task.dueTimeLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.primaryText(isDark),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          fontFeatures: AppTheme.tabularFeatures,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                PriorityDotBadge(priority: task.priority),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.subtleSurface(isDark),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          footerLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.primaryText(isDark),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.open_in_new_rounded,
                        size: 13,
                        color: AppColors.primaryText(isDark),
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
