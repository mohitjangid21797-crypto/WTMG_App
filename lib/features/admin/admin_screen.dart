import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/status_chip.dart';
import '../../state/app_state.dart';
import 'widgets/admin_access_denied.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final muted = AppColors.mutedText(isDark);
    final user = appState.userState.currentUser;

    if (!appState.canAccessGroupAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Group Admin')),
        body: const AdminAccessDenied(
          requiredRole: 'Verified Owner, Developer, or Category Admin',
        ),
      );
    }

    final pendingApprovals = appState.userState.approvals
        .where((a) => a.status == 'pending')
        .length;

    final entries = <(String, String, IconData, String, bool, String)>[
      (
        'Member Approvals',
        '$pendingApprovals pending requests',
        Icons.how_to_reg_outlined,
        RouteNames.adminApprovals,
        appState.canManageUsersOrApprovals,
        'Owner / Developer',
      ),
      (
        'People & Academic Ranks',
        'Manage approved ranks and account status',
        Icons.manage_accounts_outlined,
        RouteNames.adminPeople,
        appState.canManageUsersOrApprovals,
        'Owner / Developer',
      ),
      (
        'Categories & Templates',
        '${appState.listState.categories.length} shared categories',
        Icons.category_outlined,
        RouteNames.adminCategories,
        appState.canManageCategories,
        'Category Admin / Owner / Developer',
      ),
      (
        'Group Details & Policy',
        appState.userState.groupDetails.groupName.isEmpty
            ? 'Group settings & visibility defaults'
            : appState.userState.groupDetails.groupName,
        Icons.account_balance_outlined,
        RouteNames.adminGroupDetails,
        appState.canEditGroupPolicy,
        'Owner only',
      ),
      (
        'Audit & Activity Logs',
        'Registration, approval, role & deactivation history',
        Icons.fact_check_outlined,
        RouteNames.adminAuditLogs,
        appState.canManageUsersOrApprovals,
        'Owner / Developer',
      ),
      (
        'Group Backups',
        'Export and restore workspace JSON snapshots',
        Icons.cloud_sync_outlined,
        RouteNames.adminGroupBackups,
        appState.canEditGroupPolicy,
        'Owner only',
      ),
      (
        'App Releases',
        'Version notes & release history',
        Icons.new_releases_outlined,
        RouteNames.adminAppReleases,
        appState.canViewSystemStatus,
        'Developer only',
      ),
      (
        'System Status',
        'Server database, mail & workspace diagnostics',
        Icons.monitor_heart_outlined,
        RouteNames.adminSystemStatus,
        appState.canViewSystemStatus,
        'Developer only',
      ),
    ];

    final visibleEntries = entries.where((e) => e.$5).toList();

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
                backgroundColor: AppColors.elevatedSurface(isDark),
                borderColor: accent.withAlpha(isDark ? 95 : 70),
                showShadow: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: accent.withAlpha(isDark ? 38 : 24),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.verified_user_outlined,
                            size: 18,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Server-Enforced Capabilities',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user.categoryAdminReason ??
                          'Owner & Developer roles are allowlist-enforced by the server; verified approved PhD Scholars receive Category Admin automatically.',
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: user.effectiveAdminRoles
                          .map(
                            (role) => StatusChip(
                              label: role.label,
                              icon: Icons.verified_outlined,
                              color: accent,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppSectionHeader(
                title: 'Administration Areas',
                subtitle: 'Signed in as ${user.displayName}',
              ),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < visibleEntries.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          indent: 68,
                          color: AppColors.border(isDark),
                        ),
                      ListTile(
                        isThreeLine: true,
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: accent.withAlpha(isDark ? 36 : 22),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: accent.withAlpha(isDark ? 80 : 50),
                            ),
                          ),
                          child: Icon(
                            visibleEntries[i].$3,
                            size: 20,
                            color: accent,
                          ),
                        ),
                        title: Text(
                          visibleEntries[i].$1,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                visibleEntries[i].$2,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: muted,
                                  fontFeatures: AppTheme.tabularFeatures,
                                ),
                              ),
                              const SizedBox(height: 6),
                              StatusChip(
                                label: visibleEntries[i].$6,
                                icon: Icons.lock_open_rounded,
                                color: accent,
                              ),
                            ],
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: muted,
                        ),
                        onTap: () => Navigator.of(context)
                            .pushNamed(visibleEntries[i].$4),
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
