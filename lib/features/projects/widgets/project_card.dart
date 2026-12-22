import 'package:material_ui/material_ui.dart';
import '../../../app/app_theme.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/demo_constants.dart';
import '../../../core/navigation/route_names.dart';
import '../../../core/widgets/editorial_hero_widgets.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/app_user.dart';
import '../../../data/models/project.dart';

class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.project,
    this.usePeachTone = false,
    this.listCount,
    this.taskCount,
    this.urgentCount = 0,
    this.members = const [],
  });

  final Project project;
  final bool usePeachTone;
  final int? listCount;
  final int? taskCount;
  final int urgentCount;
  final List<AppUser> members;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final today = DemoConstants.demoReferenceToday;
    final accent = AppColors.accent(isDark);
    final violet = AppColors.violet(isDark);
    final danger = AppColors.danger(isDark);

    final cardBg = usePeachTone
        ? AppColors.elevatedSurface(isDark)
        : AppColors.surface(isDark);
    final titleColor = AppColors.primaryText(isDark);
    final muted = AppColors.mutedText(isDark);

    final daysLeft = project.dueDate
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;
    final dueCountdown = daysLeft < 0
        ? '${daysLeft.abs()}d overdue'
        : (daysLeft == 0 ? 'Due today' : '$daysLeft Day${daysLeft == 1 ? '' : 's'}');

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: usePeachTone
              ? accent.withAlpha(isDark ? 125 : 95)
              : (isDark
                  ? AppColors.border(isDark)
                  : AppColors.lightBorder.withAlpha(220)),
          width: usePeachTone ? 1.2 : 1,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(70),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : [
                BoxShadow(
                  color: const Color(0xFF14294A).withAlpha(11),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: const Color(0xFF141922).withAlpha(4),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.of(context)
              .pushNamed(RouteNames.projectDetail, arguments: project.id),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    StatusChip(
                      label: project.visibleToWholeGroup
                          ? 'Group Visible'
                          : 'Restricted',
                      color: project.visibleToWholeGroup ? accent : violet,
                      icon: project.visibleToWholeGroup
                          ? Icons.public_outlined
                          : Icons.lock_outline,
                    ),
                    const Spacer(),
                    if (usePeachTone) ...[
                      Icon(
                        Icons.bookmark_outline_rounded,
                        size: 18,
                        color: accent,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Icon(
                      Icons.more_horiz_rounded,
                      size: 18,
                      color: muted,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  project.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 16.5,
                    color: titleColor,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  DemoConstants.formatDate(project.dueDate),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: muted,
                    fontFeatures: AppTheme.tabularFeatures,
                  ),
                ),
                if (project.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    project.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: muted,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${project.progress}%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w800,
                        fontFeatures: AppTheme.tabularFeatures,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SegmentedProgressBar(
                  progress: project.progress,
                  segmentCount: 14,
                  height: 6.5,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (members.isNotEmpty)
                      UserAvatarStack(
                        users: members,
                        maxVisible: 3,
                        radius: 11.5,
                        backgroundColor: cardBg,
                      )
                    else
                      Text(
                        '${project.members.length} ${project.members.length == 1 ? 'member' : 'members'}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: muted,
                          fontFeatures: AppTheme.tabularFeatures,
                        ),
                      ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (taskCount != null) ...[
                          Icon(
                            Icons.task_alt_rounded,
                            size: 13.5,
                            color: muted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$taskCount',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: muted,
                              fontWeight: FontWeight.w700,
                              fontFeatures: AppTheme.tabularFeatures,
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Icon(
                          Icons.hourglass_bottom_rounded,
                          size: 13.5,
                          color: daysLeft < 0 ? danger : muted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          dueCountdown,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: daysLeft < 0 ? danger : muted,
                            fontFeatures: AppTheme.tabularFeatures,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (listCount != null || urgentCount > 0) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (listCount != null)
                        StatusChip(
                          label:
                              '$listCount ${listCount == 1 ? 'list' : 'lists'}',
                          color: violet,
                          icon: Icons.list_alt_rounded,
                        ),
                      if (urgentCount > 0)
                        StatusChip(
                          label: '$urgentCount attention',
                          color: danger,
                          icon: Icons.warning_amber_rounded,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
