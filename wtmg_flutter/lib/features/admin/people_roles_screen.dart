import 'package:flutter/material.dart';
import '../../core/constants/app_strings.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/academic_rank.dart';
import '../../data/models/admin_role.dart';
import '../../data/models/app_user.dart';
import '../../state/app_state.dart';

class PeopleRolesScreen extends StatelessWidget {
  const PeopleRolesScreen({super.key});

  Future<void> _editMember(
    BuildContext context,
    AppState appState,
    AppUser user,
  ) async {
    var selectedRank = user.academicRank;
    final selectedAdminRoles = Set<AdminRole>.from(user.adminRoles);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Edit ${user.displayName}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Academic Rank',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<AcademicRank>(
                  value: selectedRank,
                  isExpanded: true,
                  items: AcademicRank.values
                      .map(
                        (r) => DropdownMenuItem(
                          value: r,
                          child: Text(r.label),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => selectedRank = v);
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Admin Roles (Separate from rank)',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                ...AdminRole.values.map(
                  (role) => CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(role.label),
                    subtitle: Text(role.description),
                    value: selectedAdminRoles.contains(role),
                    onChanged: (checked) {
                      setDialogState(() {
                        if (checked == true) {
                          selectedAdminRoles.add(role);
                        } else {
                          selectedAdminRoles.remove(role);
                        }
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                appState.userState.updateMemberRoleAndRank(
                  user.id,
                  rank: selectedRank,
                  adminRoles: selectedAdminRoles.toList(),
                );
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(this.contextSafe(context)).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Updated ${user.displayName} in local demo state.',
                    ),
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  BuildContext contextSafe(BuildContext context) => context;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final hasOwner = appState.userState.currentUser.hasAdminRole(AdminRole.owner);

    return Scaffold(
      appBar: AppBar(
        title: const Text('People & Roles'),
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
              if (!hasOwner)
                AppCard(
                  backgroundColor:
                      theme.colorScheme.tertiaryContainer.withAlpha(65),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Owner Admin Role Required (Simulated)',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppStrings.simulatedRoleNotice,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      FilledButton.tonal(
                        onPressed: () => appState.userState
                            .toggleCurrentUserAdminRole(AdminRole.owner),
                        child: const Text('Enable Simulated Owner Role'),
                      ),
                    ],
                  ),
                )
              else ...[
                const AppSectionHeader(
                  title: 'Group Directory & Role Matrix',
                  subtitle:
                      'Academic rank and admin permissions are managed separately.',
                ),
                ...appState.userState.users.map(
                  (user) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: user.avatarColor,
                            foregroundColor: Colors.white,
                            child: Text(user.initials),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.displayName,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    StatusChip(
                                      label: user.academicRank.label,
                                      color: theme.colorScheme.primary,
                                    ),
                                    ...user.adminRoles.map(
                                      (r) => StatusChip(
                                        label: 'Admin: ${r.label}',
                                        color: theme.colorScheme.tertiary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Edit rank & admin roles',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () =>
                                _editMember(context, appState, user),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
