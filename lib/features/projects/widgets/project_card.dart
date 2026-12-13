import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/demo_constants.dart';
import '../../../core/navigation/route_names.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/project.dart';

class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.project,
    this.usePeachTone = false,
    this.listCount,
    this.taskCount,
    this.urgentCount = 0,
  });

  final Project project;
  final bool usePeachTone;
  final int? listCount;
  final int? taskCount;
  final int urgentCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = usePeachTone
        ? (isDark ? AppColors.darkPeachCard : AppColors.peachCard)
        : theme.colorScheme.surface;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: usePeachTone && !isDark
              ? AppColors.peachRingTint
              : theme.colorScheme.outlineVariant.withAlpha(isDark ? 190 : 140),
        ),
        boxShadow: isDark
            ? null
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
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: usePeachTone
                            ? (isDark
                                ? AppColors.amberAccent.withAlpha(32)
                                : Colors.white)
                            : (isDark
                                ? AppColors.darkSurfaceSubtle
                                : AppColors.peachCard),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        project.visibleToWholeGroup
                            ? Icons.public_outlined
                            : Icons.lock_outline,
                        size: 21,
                        color: isDark
                            ? AppColors.amberAccent
                            : AppColors.tealDeep,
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
                              color:
                                  isDark ? Colors.white : AppColors.tealDeep,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            project.visibilityLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.amberDeep,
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
                          : AppColors.tealDeep,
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
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: project.progress / 100,
                    minHeight: 6,
                    color: project.progress >= 100
                        ? AppColors.successGreen
                        : AppColors.amberAccent,
                    backgroundColor: usePeachTone && !isDark
                        ? Colors.white.withAlpha(180)
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${DemoConstants.formatDate(project.startDate)} – ${DemoConstants.formatDate(project.dueDate)} · ${project.members.length} ${project.members.length == 1 ? 'member' : 'members'}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (listCount != null ||
                    taskCount != null ||
                    urgentCount > 0) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (listCount != null)
                        StatusChip(
                          label: '$listCount ${listCount == 1 ? 'list' : 'lists'}',
                          color: AppColors.secondaryTeal,
                          icon: Icons.list_alt_rounded,
                        ),
                      if (taskCount != null)
                        StatusChip(
                          label: '$taskCount ${taskCount == 1 ? 'task' : 'tasks'}',
                          color: AppColors.tealDeep,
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
      ),
    );
  }
}
