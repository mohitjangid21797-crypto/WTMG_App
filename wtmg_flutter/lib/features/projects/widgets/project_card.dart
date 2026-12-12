import 'package:flutter/material.dart';
import '../../../core/constants/demo_constants.dart';
import '../../../core/navigation/route_names.dart';
import '../../../core/widgets/app_card.dart';
import '../../../data/models/project.dart';

class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.project,
  });

  final Project project;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: () => Navigator.of(context)
          .pushNamed(RouteNames.projectDetail, arguments: project.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                project.visibleToWholeGroup
                    ? Icons.public_outlined
                    : Icons.lock_outline,
                size: 18,
                color: project.visibleToWholeGroup
                    ? theme.colorScheme.primary
                    : theme.colorScheme.tertiary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  project.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${project.progress}%',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            project.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(value: project.progress / 100),
          const SizedBox(height: 8),
          Text(
            '${project.visibilityLabel} · ${DemoConstants.formatDate(project.startDate)} to ${DemoConstants.formatDate(project.dueDate)} · ${project.members.length} members',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
