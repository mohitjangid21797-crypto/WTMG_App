import 'package:material_ui/material_ui.dart';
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
    final cardBg = usePeachTone
        ? (isDark ? AppColors.darkPeachCard : AppColors.iceBlueSoft)
        : (isDark ? AppColors.darkSurface : Colors.white);
    final borderColor = usePeachTone
        ? (isDark ? AppColors.royalBlueBright : AppColors.royalBlue)
        : theme.colorScheme.outlineVariant;
    final titleColor = isDark ? Colors.white : AppColors.charcoalInk;
    final blueAccent =
        isDark ? AppColors.royalBlueBright : AppColors.royalBlue;

    final daysLeft = project.dueDate
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;
    final dueCountdown = daysLeft < 0
        ? '${daysLeft.abs()}d overdue'
        : (daysLeft == 0 ? 'Due today' : '$daysLeft Day${daysLeft == 1 ? '' : 's'}');

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: borderColor,
          width: usePeachTone ? 1.25 : 1,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(60),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ]
            : [
                BoxShadow(
                  color: AppColors.charcoalInk.withAlpha(8),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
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
                      color: project.visibleToWholeGroup
                          ? blueAccent
                          : AppColors.violetAccent,
                      icon: project.visibleToWholeGroup
                          ? Icons.public_outlined
                          : Icons.lock_outline,
                    ),
                    const Spacer(),
                    if (usePeachTone)
                      Icon(
                        Icons.bookmark_border_rounded,
                        size: 18,
                        color: titleColor,
                      ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.more_vert_rounded,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  project.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: titleColor,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  DemoConstants.formatDate(project.dueDate),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (project.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    project.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${project.progress}%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: titleColor,
                        fontWeight: FontWeight.w800,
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
                    Expanded(
                      child: members.isNotEmpty
                          ? UserAvatarStack(
                              users: members,
                              maxVisible: 3,
                              radius: 11,
                              backgroundColor: cardBg,
                            )
                          : Text(
                              '${project.members.length} ${project.members.length == 1 ? 'member' : 'members'}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                    ),
                    if (taskCount != null) ...[
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 13.5,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$taskCount',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: daysLeft < 0
                          ? AppColors.dangerRed
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      dueCountdown,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: daysLeft < 0
                            ? AppColors.dangerRed
                            : theme.colorScheme.onSurfaceVariant,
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
                          color: AppColors.violetAccent,
                          icon: Icons.list_alt_rounded,
                        ),
                      if (urgentCount > 0)
                        StatusChip(
                          label: '$urgentCount attention',
                          color: AppColors.dangerRed,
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
