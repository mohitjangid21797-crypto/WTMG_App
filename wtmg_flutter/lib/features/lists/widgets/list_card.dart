import 'package:flutter/material.dart';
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
    final category = appState.listState.categoriesById[workList.categoryId];
    final owner = appState.userState.usersById[workList.ownerId];
    final taskCount =
        appState.visibleTasks.where((t) => t.listId == workList.id).length;

    return AppCard(
      onTap: () => Navigator.of(context)
          .pushNamed(RouteNames.listDetail, arguments: workList.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                workList.type == WorkListType.personal
                    ? Icons.person_outline
                    : Icons.groups_outlined,
                size: 20,
                color: category?.displayColor ?? theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  workList.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$taskCount tasks',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            workList.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            children: [
              Text(
                workList.visibilityLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (category != null)
                Text(
                  '· ${category.name}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              if (owner != null)
                Text(
                  '· Owner: ${owner.displayName}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
