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

    final cardBg = AppColors.surface(isDark);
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border(isDark),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : AppColors.navyPrimary)
                .withAlpha(isDark ? 65 : 10),
            blurRadius: 18,
            offset: const Offset(0, 6),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                          if (project.description.trim().isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              project.description,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: muted,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.more_vert_rounded,
                      size: 19,
                      color: titleColor,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: members.isNotEmpty
                          ? UserAvatarStack(
                              users: members,
                              maxVisible: 3,
                              radius: 12,
                              backgroundColor: cardBg,
                            )
                          : Text(
                              '${project.members.length} ${project.members.length == 1 ? 'member' : 'members'}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: muted,
                                fontFeatures: AppTheme.tabularFeatures,
                              ),
                            ),
                    ),
                    StatusChip(
                      label: project.visibleToWholeGroup
                          ? 'Group Visible'
                          : 'Restricted',
                      color: project.visibleToWholeGroup ? accent : violet,
                      useDot: true,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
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
                        color: titleColor,
                        fontWeight: FontWeight.w800,
                        fontFeatures: AppTheme.tabularFeatures,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SegmentedProgressBar(
                  progress: project.progress,
                  height: 6.5,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      DemoConstants.formatDate(project.dueDate),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: muted,
                        fontFeatures: AppTheme.tabularFeatures,
                      ),
                    ),
                    const Spacer(),
                    if (taskCount != null) ...[
                      Icon(
                        Icons.chat_bubble_outline_rounded,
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
                      Icons.access_time_rounded,
                      size: 14,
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
                          useDot: true,
                        ),
                      if (urgentCount > 0)
                        StatusChip(
                          label: '$urgentCount attention',
                          color: danger,
                          useDot: true,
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
