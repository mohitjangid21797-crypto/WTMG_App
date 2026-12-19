import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_search_field.dart';
import '../../core/widgets/app_section_header.dart';
import '../../data/models/task_comment.dart';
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
  String _scope = 'all';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = AppColors.mutedText(isDark);
    final q = _controller.text.trim().toLowerCase();

    final matchingTasks = appState.visibleTasks.where((t) {
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q);
    }).toList();

    final matchingLists = appState.visibleLists.where((l) {
      if (q.isEmpty) return true;
      return l.name.toLowerCase().contains(q) ||
          l.description.toLowerCase().contains(q);
    }).toList();

    final matchingProjects = appState.visibleProjects.where((p) {
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q);
    }).toList();

    final matchingComments = <TaskComment>[];
    for (final task in appState.visibleTasks) {
      for (final comment in appState.taskState.commentsForTask(task.id)) {
        if (q.isEmpty || comment.text.toLowerCase().contains(q)) {
          matchingComments.add(comment);
        }
      }
    }

    final showTasks = _scope == 'all' || _scope == 'tasks';
    final showLists = _scope == 'all' || _scope == 'lists';
    final showProjects = _scope == 'all' || _scope == 'projects';
    final showComments = _scope == 'all' || _scope == 'comments';

    final hasResults = (showTasks && matchingTasks.isNotEmpty) ||
        (showLists && matchingLists.isNotEmpty) ||
        (showProjects && matchingProjects.isNotEmpty) ||
        (showComments && matchingComments.isNotEmpty);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Workspace'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSearchField(
                controller: _controller,
                hintText: 'Search visible tasks, lists, projects, comments...',
                onChanged: (_) => setState(() {}),
                onClear: () => setState(() {}),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _scope == 'all',
                      onSelected: (_) => setState(() => _scope = 'all'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(
                        'Tasks (${matchingTasks.length})',
                        style: const TextStyle(
                          fontFeatures: AppTheme.tabularFeatures,
                        ),
                      ),
                      selected: _scope == 'tasks',
                      onSelected: (_) => setState(() => _scope = 'tasks'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(
                        'Lists (${matchingLists.length})',
                        style: const TextStyle(
                          fontFeatures: AppTheme.tabularFeatures,
                        ),
                      ),
                      selected: _scope == 'lists',
                      onSelected: (_) => setState(() => _scope = 'lists'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(
                        'Projects (${matchingProjects.length})',
                        style: const TextStyle(
                          fontFeatures: AppTheme.tabularFeatures,
                        ),
                      ),
                      selected: _scope == 'projects',
                      onSelected: (_) => setState(() => _scope = 'projects'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(
                        'Comments (${matchingComments.length})',
                        style: const TextStyle(
                          fontFeatures: AppTheme.tabularFeatures,
                        ),
                      ),
                      selected: _scope == 'comments',
                      onSelected: (_) => setState(() => _scope = 'comments'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (!hasResults)
                const AppCard(
                  child: AppEmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching items',
                    message:
                        'No tasks, lists, projects, or comments match your search.',
                  ),
                )
              else ...[
                if (showTasks && matchingTasks.isNotEmpty) ...[
                  AppSectionHeader(
                    title: 'Tasks',
                    subtitle: '${matchingTasks.length} matches',
                  ),
                  for (var i = 0; i < matchingTasks.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TaskTile(
                        task: matchingTasks[i],
                        usePeachTone: i.isOdd,
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
                if (showLists && matchingLists.isNotEmpty) ...[
                  AppSectionHeader(
                    title: 'Lists',
                    subtitle: '${matchingLists.length} matches',
                  ),
                  for (var i = 0; i < matchingLists.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ListCard(
                        workList: matchingLists[i],
                        usePeachTone: i.isOdd,
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
                if (showProjects && matchingProjects.isNotEmpty) ...[
                  AppSectionHeader(
                    title: 'Projects',
                    subtitle: '${matchingProjects.length} matches',
                  ),
                  for (var i = 0; i < matchingProjects.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ProjectCard(
                        project: matchingProjects[i],
                        usePeachTone: i.isOdd,
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
                if (showComments && matchingComments.isNotEmpty) ...[
                  AppSectionHeader(
                    title: 'Comments & Activity',
                    subtitle: '${matchingComments.length} matches',
                  ),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < matchingComments.length; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 1,
                              color: AppColors.border(isDark),
                            ),
                          Builder(
                            builder: (context) {
                              final c = matchingComments[i];
                              final author =
                                  appState.userState.usersById[c.authorId];
                              final task = appState.taskState.taskById(c.taskId);
                              return ListTile(
                                leading: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: author?.avatarColor ??
                                      AppColors.accent(isDark),
                                  foregroundColor: Colors.white,
                                  child: Text(
                                    author?.initials ?? 'U',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                title: Text(c.text),
                                subtitle: Text(
                                  '${author?.displayName ?? c.authorId} · ${task?.title ?? c.taskId} · ${DemoConstants.formatDateTime(c.createdAt)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: muted,
                                    fontFeatures: AppTheme.tabularFeatures,
                                  ),
                                ),
                                onTap: () => Navigator.of(context).pushNamed(
                                  RouteNames.taskDetail,
                                  arguments: c.taskId,
                                ),
                              );
                            },
                          ),
                        ],
                      ],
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
