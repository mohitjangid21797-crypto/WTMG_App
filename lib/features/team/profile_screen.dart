import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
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
    final isDark = theme.brightness == Brightness.dark;
    final profileUser = appState.userState.usersById[userId];

    if (profileUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Member Profile')),
        body: const ContentWidth(
          child: AppCard(
            child: AppEmptyState(
              icon: Icons.person_off_outlined,
              title: 'Profile unavailable',
              message: 'This team member could not be found.',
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
                      person?.avatarColor ?? AppColors.accent(isDark),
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
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.azureHeroGradient(isDark: isDark),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.canalDark.withAlpha(isDark ? 65 : 0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent(isDark)
                          .withAlpha(isDark ? 28 : 44),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withAlpha(210),
                              width: 2,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 26,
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
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profileUser.displayName,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                profileUser.emailPlaceholder,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withAlpha(200),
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(36),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white.withAlpha(90),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.school_outlined,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                profileUser.academicRank.label,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ...profileUser.adminRoles.map(
                          (role) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(28),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              'Admin: ${role.label}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (profileUser.researchFocus.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        'Research Focus',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: Colors.white.withAlpha(185),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profileUser.researchFocus,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (profileUser.supervisorIds.isNotEmpty ||
                  profileUser.coSupervisorIds.isNotEmpty ||
                  profileUser.mentorIds.isNotEmpty) ...[
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      linkRow('Supervisor', profileUser.supervisorIds),
                      linkRow('Co-supervisor', profileUser.coSupervisorIds),
                      linkRow('Mentor', profileUser.mentorIds),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              const AppSectionHeader(
                title: 'Visible Lists',
                subtitle:
                    'Only shared or policy-visible lists appear for the active user.',
              ),
              if (visibleListsForUser.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    icon: Icons.lock_person_outlined,
                    title: 'No visible lists',
                    message:
                        'Personal lists or unshared work lists remain hidden under workspace visibility rules.',
                  ),
                )
              else
                for (var i = 0; i < visibleListsForUser.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ListCard(
                      workList: visibleListsForUser[i],
                      usePeachTone: i.isOdd,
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
                for (var i = 0; i < visibleTasksForUser.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TaskTile(
                      task: visibleTasksForUser[i],
                      usePeachTone: i.isOdd,
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
