import 'package:flutter/material.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_search_field.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../state/app_state.dart';
import '../lists/widgets/list_card.dart';
import '../projects/widgets/project_card.dart';
import '../tasks/widgets/task_tile.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final q = _query.trim().toLowerCase();

    final matchedTasks = appState.visibleTasks.where((t) {
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q) ||
          t.id.toLowerCase().contains(q);
    }).toList();

    final matchedLists = appState.visibleLists.where((l) {
      if (q.isEmpty) return true;
      return l.name.toLowerCase().contains(q) ||
          l.description.toLowerCase().contains(q);
    }).toList();

    final matchedProjects = appState.visibleProjects.where((p) {
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q);
    }).toList();

    final visibleTaskIds = appState.visibleTasks.map((t) => t.id).toSet();
    final matchedComments = appState.taskState.recentActivity.where((c) {
      if (!visibleTaskIds.contains(c.taskId)) return false;
      if (q.isEmpty) return false;
      return c.text.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: DemoDataBadge(compact: true),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSearchField(
                controller: _controller,
                onChanged: (v) => setState(() => _query = v),
                onClear: () => setState(() => _query = ''),
              ),
              const SizedBox(height: 16),
              if (matchedTasks.isEmpty &&
                  matchedLists.isEmpty &&
                  matchedProjects.isEmpty &&
                  matchedComments.isEmpty)
                const AppEmptyState(
                  title: 'No matching demo items',
                  message:
                      'Try searching for "hydrograph", "salinity", "Godavari", or "calibration".',
                )
              else ...[
                if (matchedTasks.isNotEmpty) ...[
                  AppSectionHeader(title: 'Tasks (${matchedTasks.length})'),
                  ...matchedTasks.map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TaskTile(task: t),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (matchedLists.isNotEmpty) ...[
                  AppSectionHeader(title: 'Lists (${matchedLists.length})'),
                  ...matchedLists.map(
                    (l) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ListCard(workList: l),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (matchedProjects.isNotEmpty) ...[
                  AppSectionHeader(
                      title: 'Projects (${matchedProjects.length})'),
                  ...matchedProjects.map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ProjectCard(project: p),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (matchedComments.isNotEmpty) ...[
                  AppSectionHeader(
                      title: 'Comments (${matchedComments.length})'),
                  ...matchedComments.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppCard(
                        onTap: () => Navigator.of(context).pushNamed(
                          RouteNames.taskDetail,
                          arguments: c.taskId,
                        ),
                        child: Text('${c.taskId}: ${c.text}'),
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
