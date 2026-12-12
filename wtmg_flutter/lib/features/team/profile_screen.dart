import 'package:flutter/material.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../state/app_state.dart';
import '../tasks/widgets/task_tile.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.userId,
  });

  final String userId;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final user = appState.userState.usersById[userId];

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Member Profile')),
        body: const AppEmptyState(
          title: 'Member not found',
          message: 'This demo user profile is unavailable.',
        ),
      );
    }

    final visibleAssignedTasks = appState.visibleTasks
        .where((t) => t.assigneeIds.contains(user.id) || t.ownerId == user.id)
        .toList();

    String resolveNames(List<String> ids) {
      if (ids.isEmpty) return 'None';
      return ids
          .map((id) => appState.userState.usersById[id]?.displayName ?? id)
          .join(', ');
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(user.displayName),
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
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: user.avatarColor,
                          foregroundColor: Colors.white,
                          child: Text(user.initials),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.displayName,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                user.academicRank.label,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              Text(
                                user.emailPlaceholder,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Text('Research Focus: ${user.researchFocus}'),
                    const SizedBox(height: 6),
                    Text('Supervisors: ${resolveNames(user.supervisorIds)}'),
                    Text(
                      'Co-supervisors: ${resolveNames(user.coSupervisorIds)}',
                    ),
                    Text('Mentors: ${resolveNames(user.mentorIds)}'),
                    Text(
                      'Admin roles: ${user.adminRoles.isEmpty ? 'None' : user.adminRoles.map((r) => r.label).join(', ')}',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppSectionHeader(
                title: 'Visible Work (${visibleAssignedTasks.length})',
                subtitle:
                    'Filtered by current demo role rules — personal lists and restricted tasks stay hidden unless permitted.',
              ),
              if (visibleAssignedTasks.isEmpty)
                const AppEmptyState(
                  title: 'No visible tasks for this member',
                  message:
                      'Private or restricted tasks are hidden from your active demo role.',
                )
              else
                ...visibleAssignedTasks.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TaskTile(task: t),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
