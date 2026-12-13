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
        ? (isDark ? AppColors.darkSurfaceSubtle : AppColors.peachCard)
        : theme.colorScheme.surface;
    final accentColor = urgentCount > 0
        ? AppColors.warningAmber
        : (project.visibleToWholeGroup
            ? AppColors.cyanPrimary
            : AppColors.violetAccent);
    final daysLeft = project.dueDate
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;
    final dueCountdown = daysLeft < 0
        ? '${daysLeft.abs()}d overdue'
        : (daysLeft == 0 ? 'Due today' : '$daysLeft days left');

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withAlpha(isDark ? 200 : 145),
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(65),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ]
            : [
                BoxShadow(
                  color: AppColors.charcoalInk.withAlpha(8),
                  blurRadius: 16,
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
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 4, color: accentColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.cyanSoft
                                    : AppColors.peachCard,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(
                                project.visibleToWholeGroup
                                    ? Icons.public_outlined
                                    : Icons.lock_outline,
                                size: 20,
                                color: isDark
                                    ? AppColors.cyanPrimary
                                    : AppColors.cyanDeep,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    project.name,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15.5,
                                      color: isDark
                                          ? Colors.white
                                          : AppColors.charcoalInk,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    project.visibilityLabel,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: isDark
                                          ? AppColors.cyanPrimary
                                          : AppColors.cyanDeep,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusChip(
                              label: '${project.progress}%',
                              color: project.progress >= 100
                                  ? AppColors.successGreen
                                  : AppColors.cyanPrimary,
                            ),
                          ],
                        ),
                        if (project.description.trim().isNotEmpty) ...[
                          const SizedBox(height: 10),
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
                        SegmentedProgressBar(
                          progress: project.progress,
                          segmentCount: 18,
                          height: 9,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: members.isNotEmpty
                                  ? UserAvatarStack(
                                      users: members,
                                      maxVisible: 4,
                                      radius: 10.5,
                                      backgroundColor: cardBg,
                                      suffixLabel:
                                          '${project.members.length} ${project.members.length == 1 ? 'member' : 'members'}',
                                    )
                                  : Text(
                                      '${DemoConstants.formatDate(project.startDate)} – ${DemoConstants.formatDate(project.dueDate)} · ${project.members.length} ${project.members.length == 1 ? 'member' : 'members'}',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.hourglass_bottom_rounded,
                                  size: 13,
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
                          ],
                        ),
                        if (listCount != null ||
                            taskCount != null ||
                            urgentCount > 0) ...[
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
                              if (taskCount != null)
                                StatusChip(
                                  label:
                                      '$taskCount ${taskCount == 1 ? 'task' : 'tasks'}',
                                  color: AppColors.cyanPrimary,
                                  icon: Icons.task_alt_rounded,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
