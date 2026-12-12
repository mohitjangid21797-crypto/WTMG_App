import 'package:flutter/material.dart';
import '../../core/constants/app_strings.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../data/models/admin_role.dart';
import '../../state/app_state.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final user = appState.userState.currentUser;

    final isOwner = user.hasAdminRole(AdminRole.owner);
    final isDeveloper = user.hasAdminRole(AdminRole.developer);
    final isCategoryAdmin = user.hasAdminRole(AdminRole.categoryAdmin);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Simulation'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: DemoDataBadge(label: 'Simulated Admin', compact: true),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Visual Role Simulation Only',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${AppStrings.simulatedRoleNotice} Admin roles manage group settings and never expose someone else\'s personal lists or restricted tasks.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Active demo admin roles: ${user.adminRoles.isEmpty ? 'None' : user.adminRoles.map((r) => r.label).join(', ')}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (!user.hasAnyAdminRole)
                AppEmptyState(
                  icon: Icons.admin_panel_settings_outlined,
                  title: 'No admin role selected',
                  message:
                      'Enable Owner, Developer, or Category admin on Home to preview role-gated admin tools.',
                  action: FilledButton(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(RouteNames.home),
                    child: const Text('Switch Demo Role on Home'),
                  ),
                )
              else ...[
                if (isOwner) ...[
                  _AdminNavTile(
                    icon: Icons.how_to_reg_outlined,
                    title: 'Approvals',
                    subtitle:
                        'Review pending member requests (${appState.userState.approvals.where((a) => a.status == 'pending').length} pending)',
                    onTap: () => Navigator.of(context)
                        .pushNamed(RouteNames.adminApprovals),
                  ),
                  _AdminNavTile(
                    icon: Icons.manage_accounts_outlined,
                    title: 'People and Roles',
                    subtitle:
                        'Assign academic ranks and separate admin roles (demo)',
                    onTap: () =>
                        Navigator.of(context).pushNamed(RouteNames.adminPeople),
                  ),
                  _AdminNavTile(
                    icon: Icons.account_balance_outlined,
                    title: 'Group Details',
                    subtitle: 'Name, institution, and group visibility defaults',
                    onTap: () => Navigator.of(context)
                        .pushNamed(RouteNames.adminGroupDetails),
                  ),
                  _AdminNavTile(
                    icon: Icons.backup_outlined,
                    title: 'Group Backups',
                    subtitle: AppStrings.notConnectedNotice,
                    onTap: () => Navigator.of(context)
                        .pushNamed(RouteNames.adminGroupBackups),
                  ),
                ],
                if (isOwner || isCategoryAdmin)
                  _AdminNavTile(
                    icon: Icons.category_outlined,
                    title: 'Categories and Templates',
                    subtitle:
                        'Manage shared categories (${appState.listState.categories.length}) and templates (${appState.listState.templates.length})',
                    onTap: () => Navigator.of(context)
                        .pushNamed(RouteNames.adminCategories),
                  ),
                if (isOwner || isDeveloper) ...[
                  _AdminNavTile(
                    icon: Icons.new_releases_outlined,
                    title: 'App Releases',
                    subtitle: 'Demo release changelog and build notes',
                    onTap: () => Navigator.of(context)
                        .pushNamed(RouteNames.adminAppReleases),
                  ),
                  _AdminNavTile(
                    icon: Icons.monitor_heart_outlined,
                    title: 'System Status',
                    subtitle: AppStrings.notConnectedNotice,
                    onTap: () => Navigator.of(context)
                        .pushNamed(RouteNames.adminSystemStatus),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminNavTile extends StatelessWidget {
  const _AdminNavTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}
