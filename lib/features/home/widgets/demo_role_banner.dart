import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/navigation/route_names.dart';
import '../../../core/widgets/app_card.dart';
import '../../../data/models/academic_rank.dart';
import '../../../data/models/admin_role.dart';
import '../../../state/app_state.dart';

class DemoRoleBanner extends StatelessWidget {
  const DemoRoleBanner({super.key});

  void _openRoleSwitcherSheet(BuildContext context) {
    final appState = AppStateScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return AnimatedBuilder(
          animation: appState,
          builder: (context, _) {
            final theme = Theme.of(context);
            final currentUser = appState.userState.currentUser;
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Switch Active User & Role',
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            Navigator.of(context).pushNamed(RouteNames.team);
                          },
                          icon: const Icon(Icons.groups_outlined, size: 18),
                          label: const Text('Manage Team'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppStrings.simulatedRoleNotice,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Workspace Member',
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    ...appState.userState.users.map((u) {
                      final selected = u.id == currentUser.id;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: AppCard(
                          padding: EdgeInsets.zero,
                          borderColor: selected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outlineVariant,
                          backgroundColor: selected
                              ? theme.colorScheme.primaryContainer
                                  .withAlpha(65)
                              : null,
                          child: ListTile(
                            dense: true,
                            leading: CircleAvatar(
                              radius: 18,
                              backgroundColor: u.avatarColor,
                              foregroundColor: Colors.white,
                              child: Text(
                                u.initials,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            title: Text(u.displayName),
                            subtitle: Text(u.academicRank.label),
                            trailing: selected
                                ? Icon(
                                    Icons.check_circle,
                                    color: theme.colorScheme.primary,
                                  )
                                : null,
                            onTap: () =>
                                appState.userState.switchCurrentUser(u.id),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<AcademicRank>(
                      key: ValueKey(
                        '${currentUser.id}-${currentUser.academicRank.name}',
                      ),
                      initialValue: currentUser.academicRank,
                      decoration: const InputDecoration(
                        labelText: 'Academic Rank',
                      ),
                      items: AcademicRank.values
                          .map(
                            (r) => DropdownMenuItem(
                              value: r,
                              child: Text(r.label),
                            ),
                          )
                          .toList(),
                      onChanged: (r) {
                        if (r != null) {
                          appState.userState.setCurrentUserRank(r);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Admin Roles (separate from rank)',
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AdminRole.values.map((role) {
                        final active = currentUser.hasAdminRole(role);
                        return FilterChip(
                          label: Text(role.label),
                          selected: active,
                          onSelected: (_) =>
                              appState.userState.toggleCurrentUserAdminRole(role),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      child: const Text('Done'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final currentUser = appState.userState.currentUser;
    final adminText = currentUser.adminRoles.isEmpty
        ? 'No admin role'
        : currentUser.adminRoles.map((r) => r.label).join(', ');

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: () => _openRoleSwitcherSheet(context),
      child: Row(
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: currentUser.avatarColor,
            foregroundColor: Colors.white,
            child: Text(
              currentUser.initials,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentUser.displayName,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${currentUser.academicRank.shortLabel} · $adminText',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () => _openRoleSwitcherSheet(context),
            icon: const Icon(Icons.swap_horiz_rounded, size: 18),
            label: const Text('Role'),
          ),
        ],
      ),
    );
  }
}
