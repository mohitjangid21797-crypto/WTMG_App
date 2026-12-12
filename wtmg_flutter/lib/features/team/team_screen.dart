import 'package:flutter/material.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/academic_rank.dart';
import '../../data/models/app_user.dart';
import '../../state/app_state.dart';

class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final users = appState.userState.users;
    final usersById = appState.userState.usersById;

    String mentorSummary(AppUser user) {
      final links = <String>[];
      if (user.supervisorIds.isNotEmpty) {
        final names = user.supervisorIds
            .map((id) => usersById[id]?.displayName ?? id)
            .join(', ');
        links.add('Supervisor: $names');
      }
      if (user.coSupervisorIds.isNotEmpty) {
        final names = user.coSupervisorIds
            .map((id) => usersById[id]?.displayName ?? id)
            .join(', ');
        links.add('Co-supervisor: $names');
      }
      if (user.mentorIds.isNotEmpty) {
        final names = user.mentorIds
            .map((id) => usersById[id]?.displayName ?? id)
            .join(', ');
        links.add('Mentor: $names');
      }
      return links.isEmpty
          ? 'Group leadership · No assigned supervisor'
          : links.join(' · ');
    }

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
                backgroundColor:
                    theme.colorScheme.primaryContainer.withAlpha(42),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Academic ranks and separate admin roles are demo metadata. Personal lists and restricted tasks stay hidden when viewing teammates.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppSectionHeader(
                title: 'Members & Supervision Links',
                subtitle: '${users.length} demo researchers',
              ),
              ...users.map((user) {
                final visibleAssignedCount = appState.visibleTasks
                    .where((t) => t.assigneeIds.contains(user.id))
                    .length;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    onTap: () => Navigator.of(context)
                        .pushNamed(RouteNames.profile, arguments: user.id),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: user.avatarColor,
                          foregroundColor: Colors.white,
                          child: Text(
                            user.initials,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      user.displayName,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '$visibleAssignedCount visible tasks',
                                    style:
                                        theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  StatusChip(
                                    label: user.academicRank.label,
                                    color: user.academicRank.isSeniorRole
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.secondary,
                                  ),
                                  ...user.adminRoles.map(
                                    (role) => StatusChip(
                                      label: 'Admin: ${role.label}',
                                      color: theme.colorScheme.tertiary,
                                    ),
                                  ),
                                ],
                              ),
                              if (user.researchFocus.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  user.researchFocus,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                              const SizedBox(height: 6),
                              Text(
                                mentorSummary(user),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
              const AppSectionHeader(
                title: 'Academic Rank Reference',
                subtitle: '7 supported ranks in WTMG',
              ),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < AcademicRank.values.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          radius: 13,
                          backgroundColor: theme.colorScheme.surfaceContainerLow,
                          child: Text(
                            '${i + 1}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        title: Text(AcademicRank.values[i].label),
                        trailing: Text(
                          AcademicRank.values[i].isSeniorRole
                              ? 'Senior visibility tier'
                              : 'Standard tier',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AcademicRank.values[i].isSeniorRole
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
