import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/navigation/route_names.dart';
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
    final completionRatio = taskCount == 0 ? 0.0 : doneCount / taskCount;
    final linkedProject = workList.projectId == null
        ? null
        : appState.visibleProjects
            .where((p) => p.id == workList.projectId)
            .firstOrNull;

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
              .pushNamed(RouteNames.listDetail, arguments: workList.id),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                        workList.type == WorkListType.personal
                            ? Icons.lock_person_outlined
                            : Icons.groups_outlined,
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
                            workList.name,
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
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: completionRatio,
                      minHeight: 5,
                      color: completionRatio >= 1.0
                          ? AppColors.successGreen
                          : AppColors.amberAccent,
                      backgroundColor: usePeachTone && !isDark
                          ? Colors.white.withAlpha(180)
                          : null,
                    ),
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
                        color: AppColors.tealDeep,
                        icon: Icons.workspaces_outline,
                      ),
                    StatusChip(
                      label: taskCount == 0
                          ? '0 tasks'
                          : '$doneCount/$taskCount done',
                      color: completionRatio >= 1.0 && taskCount > 0
                          ? AppColors.successGreen
                          : AppColors.amberDeep,
                      icon: Icons.check_circle_outline_rounded,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
