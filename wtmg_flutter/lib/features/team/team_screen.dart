import 'package:flutter/material.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../state/app_state.dart';

class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final users = appState.userState.users;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Research Team'),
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
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Academic rank and admin roles are separate. Selecting a member shows only the lists and tasks allowed by current demo visibility rules.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...users.map((u) {
                final supervisors = u.supervisorIds
                    .map((id) =>
                        appState.userState.usersById[id]?.displayName ?? id)
                    .toList();
                final mentors = u.mentorIds
                    .map((id) =>
                        appState.userState.usersById[id]?.displayName ?? id)
                    .toList();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    onTap: () => Navigator.of(context)
                        .pushNamed(RouteNames.profile, arguments: u.id),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: u.avatarColor,
                          foregroundColor: Colors.white,
                          child: Text(u.initials),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                u.displayName,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                u.academicRank.label,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (u.researchFocus.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  u.researchFocus,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                              if (supervisors.isNotEmpty ||
                                  mentors.isNotEmpty ||
                                  u.adminRoles.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  [
                                    if (supervisors.isNotEmpty)
                                      'Supervisor: ${supervisors.join(', ')}',
                                    if (mentors.isNotEmpty)
                                      'Mentor: ${mentors.join(', ')}',
                                    if (u.adminRoles.isNotEmpty)
                                      'Admin: ${u.adminRoles.map((r) => r.label).join(', ')}',
                                  ].join(' · '),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
