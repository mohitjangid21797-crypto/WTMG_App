import 'package:flutter/material.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../state/app_state.dart';
import 'widgets/project_card.dart';

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final projects = appState.visibleProjects;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: DemoDataBadge(compact: true),
          ),
          IconButton(
            tooltip: 'Project timeline',
            icon: const Icon(Icons.view_timeline_outlined),
            onPressed: () =>
                Navigator.of(context).pushNamed(RouteNames.timeline),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: projects.isEmpty
              ? const AppEmptyState(
                  title: 'No visible projects',
                  message:
                      'Projects restricted to specific members are hidden for this demo role.',
                )
              : Column(
                  children: projects
                      .map(
                        (p) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ProjectCard(project: p),
                        ),
                      )
                      .toList(),
                ),
        ),
      ),
    );
  }
}
