import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/navigation/route_names.dart';
import '../../../core/widgets/app_card.dart';
import '../../../data/models/work_list.dart';
import '../../../state/app_state.dart';

class ListCard extends StatelessWidget {
  const ListCard({
    super.key,
    required this.workList,
  });

  final WorkList workList;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final category = appState.listState.categoriesById[workList.categoryId];
    final owner = appState.userState.usersById[workList.ownerId];
    final taskCount =
        appState.visibleTasks.where((t) => t.listId == workList.id).length;
    final tint = category?.displayColor ?? AppColors.azurePrimary;

    return AppCard(
      padding: EdgeInsets.zero,
      showShadow: true,
      onTap: () => Navigator.of(context)
          .pushNamed(RouteNames.listDetail, arguments: workList.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: isDark ? null : AppColors.iconCircleGradient,
                    color: isDark ? tint.withAlpha(42) : null,
                    shape: BoxShape.circle,
                    boxShadow: isDark
                        ? null
                        : [
                            BoxShadow(
                              color: AppColors.azurePrimary.withAlpha(40),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                  ),
                  child: Icon(
                    workList.type == WorkListType.personal
                        ? Icons.lock_person_outlined
                        : Icons.groups_outlined,
                    size: 22,
                    color: isDark ? tint : Colors.white,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        workList.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (workList.description.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          workList.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 10, 10),
                  child: Text(
                    [
                      workList.visibilityLabel,
                      if (category != null) category.name,
                      if (owner != null) owner.displayName,
                    ].join(' · '),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.charcoalInk,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomRight: Radius.circular(18),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 11,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$taskCount ${taskCount == 1 ? 'task' : 'tasks'}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
