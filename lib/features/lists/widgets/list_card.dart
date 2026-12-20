import 'package:material_ui/material_ui.dart';
import '../../../app/app_theme.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/navigation/route_names.dart';
import '../../../core/widgets/editorial_hero_widgets.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/task_status.dart';
import '../../../data/models/work_list.dart';
import '../../../state/app_state.dart';

class ListCard extends StatelessWidget {
  const ListCard({
    super.key,
    required this.workList,
    this.usePeachTone = false,
  });

  final WorkList workList;
  final bool usePeachTone;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final category = appState.listState.categoriesById[workList.categoryId];
    final owner = appState.userState.usersById[workList.ownerId];
    final listTasks =
        appState.visibleTasks.where((t) => t.listId == workList.id).toList();
    final taskCount = listTasks.length;
    final doneCount =
        listTasks.where((t) => t.status == TaskStatus.done).length;
    final completionPercent =
        taskCount == 0 ? 0 : ((doneCount / taskCount) * 100).round();
    final linkedProject = workList.projectId == null
        ? null
        : appState.visibleProjects
            .where((p) => p.id == workList.projectId)
            .firstOrNull;

    final isPersonal = workList.type == WorkListType.personal;
    final accent = AppColors.accent(isDark);
    final violet = AppColors.violet(isDark);
    final success = AppColors.success(isDark);
    final accentColor = isPersonal ? violet : accent;
    final cardBg = usePeachTone && isDark
        ? AppColors.darkSurfaceSubtle
        : AppColors.surface(isDark);
    final muted = AppColors.mutedText(isDark);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark
              ? AppColors.border(isDark)
              : AppColors.lightBorder.withAlpha(220),
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(70),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : [
                BoxShadow(
                  color: const Color(0xFF14294A).withAlpha(10),
                  blurRadius: 18,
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
              .pushNamed(RouteNames.listDetail, arguments: workList.id),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 4.5, color: accentColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppColors.subtleSurface(isDark),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: accentColor.withAlpha(85),
                                ),
                              ),
                              child: Icon(
                                isPersonal
                                    ? Icons.lock_person_outlined
                                    : Icons.groups_outlined,
                                size: 20,
                                color: accentColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    workList.name,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15.5,
                                      color: AppColors.primaryText(isDark),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    [
                                      workList.visibilityLabel,
                                      ?category?.name,
                                    ].join(' · '),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: muted,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                              color: muted,
                            ),
                          ],
                        ),
                        if (workList.description.trim().isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            workList.description,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: muted,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        if (taskCount > 0) ...[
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
                                '$completionPercent%',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: accentColor,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: AppTheme.tabularFeatures,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          SegmentedProgressBar(
                            progress: completionPercent,
                            segmentCount: 14,
                            height: 6,
                            activeColor: accentColor,
                          ),
                        ],
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (owner != null)
                              Text(
                                'Owner: ${owner.displayName}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: muted,
                                ),
                              ),
                            if (linkedProject != null)
                              StatusChip(
                                label: linkedProject.name,
                                color: accent,
                                icon: Icons.workspaces_outline,
                              ),
                            StatusChip(
                              label: taskCount == 0
                                  ? '0 tasks'
                                  : '$doneCount/$taskCount done',
                              color: completionPercent >= 100 && taskCount > 0
                                  ? success
                                  : accentColor,
                              icon: Icons.task_alt_rounded,
                            ),
                          ],
                        ),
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
