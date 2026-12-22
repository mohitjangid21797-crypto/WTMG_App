import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../state/app_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {

  Future<void> _confirmClearWorkspace(
    BuildContext context,
    AppState appState,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear Local Workspace Cache?'),
        content: const Text(
          'This removes cached workspace data and saved session credentials from this device and returns to setup.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear Device Data'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      appState.resetAllDemoData();
      navigator.popUntil((route) => route.isFirst);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Device workspace cache cleared.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final success = AppColors.success(isDark);
    final violet = AppColors.violet(isDark);
    final danger = AppColors.danger(isDark);
    final user = appState.userState.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(
                        radius: 20,
                        backgroundColor: user.avatarColor,
                        foregroundColor: Colors.white,
                        child: Text(
                          user.initials,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      title: Text(
                        user.displayName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${user.academicRank.label}${user.hasAnyAdminRole ? ' · ${user.effectiveAdminRoles.map((r) => r.label).join(', ')}' : ''}',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context)
                          .pushNamed(RouteNames.profileSettings),
                    ),
                    Divider(
                      height: 1,
                      indent: 68,
                      color: AppColors.border(isDark),
                    ),
                    ListTile(
                      leading: _SettingsIconBadge(
                        icon: Icons.manage_accounts_outlined,
                        color: accent,
                      ),
                      title: const Text(
                        'Account',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        appState.isDemoMode
                            ? 'Local demo session, details & exit demo'
                            : 'Verified session, password, email & sign out',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context)
                          .pushNamed(RouteNames.accountSettings),
                    ),
                    Divider(
                      height: 1,
                      indent: 68,
                      color: AppColors.border(isDark),
                    ),
                    ListTile(
                      leading: _SettingsIconBadge(
                        icon: Icons.notifications_outlined,
                        color: accent,
                      ),
                      title: const Text(
                        'Notification Preferences',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text('Quiet hours & alert triggers'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context)
                          .pushNamed(RouteNames.notificationSettings),
                    ),
                    Divider(
                      height: 1,
                      indent: 68,
                      color: AppColors.border(isDark),
                    ),
                    ListTile(
                      leading: _SettingsIconBadge(
                        icon: Icons.backup_outlined,
                        color: success,
                      ),
                      title: const Text(
                        'Backup Your Data',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Google Drive cloud backup & JSON download',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () =>
                          Navigator.of(context).pushNamed(RouteNames.backup),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const AppSectionHeader(title: 'Appearance'),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Theme mode',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final compact = constraints.maxWidth < 340;
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: constraints.maxWidth,
                            ),
                            child: SegmentedButton<ThemeMode>(
                              showSelectedIcon: !compact,
                              segments: [
                                ButtonSegment(
                                  value: ThemeMode.system,
                                  label: const Text('System'),
                                  icon: compact
                                      ? null
                                      : const Icon(
                                          Icons.brightness_auto_outlined,
                                        ),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.light,
                                  label: const Text('Light'),
                                  icon: compact
                                      ? null
                                      : const Icon(Icons.light_mode_outlined),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.dark,
                                  label: const Text('Dark'),
                                  icon: compact
                                      ? null
                                      : const Icon(Icons.dark_mode_outlined),
                                ),
                              ],
                              selected: {appState.themeMode},
                              onSelectionChanged: (selection) {
                                appState.setThemeMode(selection.first);
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const AppSectionHeader(title: 'Administration & Data Reset'),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    if (appState.canAccessGroupAdmin) ...[
                      ListTile(
                        leading: _SettingsIconBadge(
                          icon: Icons.admin_panel_settings_outlined,
                          color: violet,
                        ),
                        title: const Text(
                          'Group Admin',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text(
                          'Approvals, roles, categories & audit logs',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () =>
                            Navigator.of(context).pushNamed(RouteNames.admin),
                      ),
                      Divider(
                        height: 1,
                        indent: 68,
                        color: AppColors.border(isDark),
                      ),
                    ],
                    ListTile(
                      leading: _SettingsIconBadge(
                        icon: Icons.delete_forever_outlined,
                        color: danger,
                        isDanger: true,
                      ),
                      title: Text(
                        'Clear Device Workspace Data',
                        style: TextStyle(
                          color: danger,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: const Text(
                        'Erase local cached data & credentials from this device',
                      ),
                      onTap: () => _confirmClearWorkspace(context, appState),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsIconBadge extends StatelessWidget {
  const _SettingsIconBadge({
    required this.icon,
    required this.color,
    this.isDanger = false,
  });

  final IconData icon;
  final Color color;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: isDanger ? color.withAlpha(24) : AppColors.subtleSurface(isDark),
        borderRadius: BorderRadius.circular(13),
        border: isDanger ? null : Border.all(color: AppColors.border(isDark)),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}
