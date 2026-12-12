import 'package:flutter/material.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../data/models/work_list.dart';
import '../../state/app_state.dart';
import 'widgets/list_card.dart';

class ListsScreen extends StatefulWidget {
  const ListsScreen({super.key});

  @override
  State<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends State<ListsScreen> {
  String _tab = 'all';

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final visibleLists = appState.visibleLists;

    final filteredLists = visibleLists.where((l) {
      if (_tab == 'personal') return l.type == WorkListType.personal;
      if (_tab == 'work') return l.type == WorkListType.work;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lists'),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 4),
            child: DemoDataBadge(compact: true),
          ),
          IconButton(
            tooltip: 'Create new list',
            icon: const Icon(Icons.add_rounded),
            onPressed: () =>
                Navigator.of(context).pushNamed(RouteNames.listEdit),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'all', label: Text('All Visible')),
                    ButtonSegment(value: 'personal', label: Text('Personal')),
                    ButtonSegment(value: 'work', label: Text('Work Lists')),
                    ButtonSegment(value: 'catalog', label: Text('Templates')),
                  ],
                  selected: {_tab},
                  onSelectionChanged: (s) => setState(() => _tab = s.first),
                ),
              ),
              const SizedBox(height: 16),
              if (_tab == 'catalog') ...[
                const AppSectionHeader(
                  title: 'List Templates',
                  subtitle:
                      'Start a local demo list pre-seeded with research tasks.',
                ),
                ...appState.listState.templates.map(
                  (tpl) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tpl.name,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  tpl.description,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${tpl.defaultType.label} list · ${tpl.sampleTaskTitles.length} starter tasks',
                                  style: theme.textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          FilledButton(
                            onPressed: () {
                              final created =
                                  appState.createListFromTemplate(tpl);
                              Navigator.of(context).pushNamed(
                                RouteNames.listDetail,
                                arguments: created.id,
                              );
                            },
                            child: const Text('Use'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const AppSectionHeader(
                  title: 'Categories',
                  subtitle: 'Shared classification tags across the group.',
                ),
                ...appState.listState.categories.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(cat.iconData, color: cat.displayColor),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cat.name,
                                  style: theme.textTheme.titleSmall,
                                ),
                                Text(
                                  cat.description,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ] else if (filteredLists.isEmpty) ...[
                AppEmptyState(
                  title: 'No lists in this view',
                  message:
                      'Personal lists belonging to other members remain private unless explicitly shared.',
                  action: FilledButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(RouteNames.listEdit),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create List'),
                  ),
                ),
              ] else ...[
                ...filteredLists.map(
                  (list) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ListCard(workList: list),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
