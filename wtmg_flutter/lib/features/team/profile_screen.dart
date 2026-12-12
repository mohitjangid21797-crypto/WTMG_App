import 'package:flutter/material.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../core/widgets/status_chip.dart';
import '../../state/app_state.dart';
import '../lists/widgets/list_card.dart';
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
    final profileUser = appState.userState.usersById[userId];

    if (profileUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Member Profile')),
        body: const ContentWidth(
          child: AppCard(
            child: AppEmptyState(
              icon: Icons.person_off_outlined,
              title: 'Profile unavailable',
              message: 'This demo team member could not be found.',
            ),
          ),
        ),
      );
    }

    final usersById = appState.userState.usersById;
    final visibleListsForUser = appState.visibleLists
        .where((l) => l.ownerId == profileUser.id)
        .toList();
    final visibleTasksForUser = appState.visibleTasks
        .where(
          (t) =>
              t.ownerId == profileUser.id ||
              t.assigneeIds.contains(profileUser.id),
        )
        .toList();

    Widget linkRow(String label, List<String> ids) {
      if (ids.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '$label:',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            ...ids.map((id) {
              final person = usersById[id];
              return ActionChip(
                avatar: CircleAvatar(
                  backgroundColor:
                      person?.avatarColor ?? theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  child: Text(
                    person?.initials ?? 'U',
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
                label: Text(person?.displayName ?? id),
                onPressed: person == null
                    ? null
                    : () => Navigator.of(context).pushNamed(
                          RouteNames.profile,
                          arguments: person.id,
                        ),
              );
            }),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Member Profile'),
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
                          radius: 28,
                          backgroundColor: profileUser.avatarColor,
                          foregroundColor: Colors.white,
                          child: Text(
                            profileUser.initials,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profileUser.displayName,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                profileUser.emailPlaceholder,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusChip(
                          label: profileUser.academicRank.label,
                          color: theme.colorScheme.primary,
                          icon: Icons.school_outlined,
                        ),
                        ...profileUser.adminRoles.map(
                          (role) => StatusChip(
                            label: 'Admin: ${role.label}',
                            color: theme.colorScheme.tertiary,
                            icon: Icons.admin_panel_settings_outlined,
                          ),
                        ),
                      ],
                    ),
                    if (profileUser.researchFocus.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        'Research Focus',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profileUser.researchFocus,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                    linkRow('Supervisor', profileUser.supervisorIds),
                    linkRow('Co-supervisor', profileUser.coSupervisorIds),
                    linkRow('Mentor', profileUser.mentorIds),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppSectionHeader(
                title: 'Visible Lists',
                subtitle:
                    'Only shared or policy-visible lists appear for the active demo user.',
              ),
              if (visibleListsForUser.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    icon: Icons.lock_person_outlined,
                    title: 'No visible lists',
                    message:
                        'Personal lists or unshared work lists are hidden under demo visibility rules.',
                  ),
                )
              else
                ...visibleListsForUser.map(
                  (l) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ListCard(workList: l),
                  ),
                ),
              const SizedBox(height: 20),
              AppSectionHeader(
                title: 'Visible Tasks',
                subtitle: '${visibleTasksForUser.length} accessible tasks',
              ),
              if (visibleTasksForUser.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    icon: Icons.visibility_off_outlined,
                    title: 'No visible tasks',
                    message:
                        'Restricted tasks and personal work remain private for this member.',
                  ),
                )
              else
                ...visibleTasksForUser.map(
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
