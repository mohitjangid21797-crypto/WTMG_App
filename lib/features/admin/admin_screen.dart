import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/admin_role.dart';
import '../../state/app_state.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final user = appState.userState.currentUser;
    final pendingApprovals = appState.userState.approvals
        .where((a) => a.status == 'pending')
        .length;

    final entries = [
      (
        'Member Approvals',
        '$pendingApprovals pending requests',
        Icons.how_to_reg_outlined,
        RouteNames.adminApprovals,
        user.hasAdminRole(AdminRole.owner),
        'Owner role',
      ),
      (
        'People & Academic Ranks',
        'Manage ranks and separate admin roles',
        Icons.manage_accounts_outlined,
        RouteNames.adminPeople,
        user.hasAdminRole(AdminRole.owner),
        'Owner role',
      ),
      (
        'Categories & Templates',
        '${appState.listState.categories.length} shared categories',
        Icons.category_outlined,
        RouteNames.adminCategories,
        user.hasAdminRole(AdminRole.categoryAdmin) ||
            user.hasAdminRole(AdminRole.owner),
        'Category admin / Owner',
      ),
      (
        'Group Details & Policy',
        appState.userState.groupDetails.groupName,
        Icons.account_balance_outlined,
        RouteNames.adminGroupDetails,
        user.hasAdminRole(AdminRole.owner),
        'Owner role',
      ),
      (
        'Group Backups',
        'Export and restore workspace JSON snapshots',
        Icons.cloud_sync_outlined,
        RouteNames.adminGroupBackups,
        user.hasAdminRole(AdminRole.owner),
        'Owner role',
      ),
      (
        'App Releases',
        'Version notes & release history',
        Icons.new_releases_outlined,
        RouteNames.adminAppReleases,
        user.hasAdminRole(AdminRole.developer),
        'Developer role',
      ),
      (
        'System Status',
        'Workspace counts & local diagnostics',
        Icons.monitor_heart_outlined,
        RouteNames.adminSystemStatus,
        user.hasAdminRole(AdminRole.developer),
        'Developer role',
      ),
    ];

    final isDark = theme.brightness == Brightness.dark;
    final unlockedColor = isDark ? AppColors.amberAccent : AppColors.tealDeep;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Admin'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                backgroundColor:
                    isDark ? AppColors.darkPeachCard : AppColors.peachCard,
                borderColor: isDark
                    ? AppColors.darkBorder
                    : AppColors.peachRingTint,
                showShadow: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.security_outlined,
                          size: 18,
                          color: AppColors.amberDeep,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Admin Roles',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${AppStrings.simulatedRoleNotice} Admin roles govern group settings only and never expose another researcher\'s personal lists or restricted tasks.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AdminRole.values.map((role) {
                        final selected = user.hasAdminRole(role);
                        return FilterChip(
                          label: Text(role.label),
                          selected: selected,
                          onSelected: (_) => appState.userState
                              .toggleCurrentUserAdminRole(role),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppSectionHeader(
                title: 'Administration Areas',
                subtitle: 'Active user: ${user.displayName}',
              ),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < entries.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          indent: 68,
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ListTile(
                        isThreeLine: true,
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: entries[i].$5
                                ? (isDark
                                    ? AppColors.darkSurfaceSubtle
                                    : AppColors.peachCard)
                                : theme.colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            entries[i].$3,
                            size: 20,
                            color: entries[i].$5
                                ? unlockedColor
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        title: Text(
                          entries[i].$1,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(entries[i].$2),
                              const SizedBox(height: 6),
                              StatusChip(
                                label:
                                    entries[i].$5 ? 'Unlocked' : entries[i].$6,
                                color: entries[i].$5
                                    ? unlockedColor
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () =>
                            Navigator.of(context).pushNamed(entries[i].$4),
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
