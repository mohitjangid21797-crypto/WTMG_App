import 'package:material_ui/material_ui.dart';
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
    final blueAccent =
        isDark ? AppColors.royalBlueBright : AppColors.royalBlue;
    final accentColor = isPersonal ? AppColors.violetAccent : blueAccent;
    final cardBg = usePeachTone
        ? (isDark ? AppColors.darkPeachCard : AppColors.iceBlueSoft)
        : (isDark ? AppColors.darkSurface : Colors.white);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: usePeachTone
              ? blueAccent.withAlpha(110)
              : theme.colorScheme.outlineVariant,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withAlpha(55),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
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
                                color: isDark
                                    ? AppColors.darkSurfaceSubtle
                                    : AppColors.iceBlueSoft,
                                borderRadius: BorderRadius.circular(12),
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
                                      color: isDark
                                          ? Colors.white
                                          : AppColors.charcoalInk,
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
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (workList.description.trim().isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            workList.description,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        if (taskCount > 0) ...[
                          const SizedBox(height: 10),
                          SegmentedProgressBar(
                            progress: completionPercent,
                            height: 6.5,
                            activeColor: completionPercent >= 100
                                ? AppColors.successGreen
                                : accentColor,
                          ),
                        ],
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (owner != null)
                              Text(
                                'Owner: ${owner.displayName}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            if (linkedProject != null)
                              StatusChip(
                                label: linkedProject.name,
                                color: blueAccent,
                                icon: Icons.workspaces_outline,
                              ),
                            StatusChip(
                              label: taskCount == 0
                                  ? '0 tasks'
                                  : '$doneCount/$taskCount done',
                              color: completionPercent >= 100 && taskCount > 0
                                  ? AppColors.successGreen
                                  : accentColor,
                              icon: Icons.check_circle_outline_rounded,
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
