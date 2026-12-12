import 'package:material_ui/material_ui.dart';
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
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.of(context)
          .pushNamed(RouteNames.projectDetail, arguments: project.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: (project.visibleToWholeGroup
                          ? theme.colorScheme.primary
                          : theme.colorScheme.tertiary)
                      .withAlpha(24),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  project.visibleToWholeGroup
                      ? Icons.public_outlined
                      : Icons.lock_outline,
                  size: 18,
                  color: project.visibleToWholeGroup
                      ? theme.colorScheme.primary
                      : theme.colorScheme.tertiary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      project.visibilityLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: project.visibleToWholeGroup
                            ? theme.colorScheme.primary
                            : theme.colorScheme.tertiary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${project.progress}%',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            project.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: project.progress / 100,
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${DemoConstants.formatDate(project.startDate)} to ${DemoConstants.formatDate(project.dueDate)} · ${project.members.length} members',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
