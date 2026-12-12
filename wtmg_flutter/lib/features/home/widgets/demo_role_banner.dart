import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_card.dart';
import '../../../data/models/academic_rank.dart';
import '../../../data/models/admin_role.dart';
import '../../../state/app_state.dart';

class DemoRoleBanner extends StatelessWidget {
  const DemoRoleBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final currentUser = appState.userState.currentUser;

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: currentUser.avatarColor,
                foregroundColor: Colors.white,
                child: Text(currentUser.initials),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${currentUser.displayName} (${currentUser.academicRank.label})',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      currentUser.adminRoles.isEmpty
                          ? 'Admin roles: None · ${AppStrings.simulatedRoleNotice}'
                          : 'Admin roles: ${currentUser.adminRoles.map((r) => r.label).join(', ')} · ${AppStrings.simulatedRoleNotice}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DropdownButton<String>(
                value: currentUser.id,
                isDense: true,
                items: appState.userState.users
                    .map(
                      (u) => DropdownMenuItem(
                        value: u.id,
                        child: Text('Demo User: ${u.displayName}'),
                      ),
                    )
                    .toList(),
                onChanged: (id) {
                  if (id != null) appState.userState.switchCurrentUser(id);
                },
              ),
              DropdownButton<AcademicRank>(
                value: currentUser.academicRank,
                isDense: true,
                items: AcademicRank.values
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text('Rank: ${r.shortLabel}'),
                      ),
                    )
                    .toList(),
                onChanged: (r) {
                  if (r != null) appState.userState.setCurrentUserRank(r);
                },
              ),
              ...AdminRole.values.map((role) {
                final active = currentUser.hasAdminRole(role);
                return FilterChip(
                  label: Text(role.label),
                  selected: active,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) =>
                      appState.userState.toggleCurrentUserAdminRole(role),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }
}
