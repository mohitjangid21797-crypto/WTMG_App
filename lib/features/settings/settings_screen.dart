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
  late final TextEditingController _serverController;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final appState = AppStateScope.of(context);
      _serverController =
          TextEditingController(text: appState.placeholderServerUrl);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _serverController.dispose();
    super.dispose();
  }

  Future<void> _confirmClearWorkspace(
    BuildContext context,
    AppState appState,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear All Workspace Data?'),
        content: const Text(
          'This removes all members, projects, lists, tasks, and settings from this workspace and returns to onboarding.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear Workspace'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      appState.resetAllDemoData();
      _serverController.text = appState.placeholderServerUrl;
      navigator.popUntil((route) => route.isFirst);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Workspace cleared.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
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
                        '${user.academicRank.label}${user.hasAnyAdminRole ? ' · ${user.adminRoles.map((r) => r.label).join(', ')}' : ''}',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context)
                          .pushNamed(RouteNames.profileSettings),
                    ),
                    Divider(
                      height: 1,
                      indent: 68,
                      color: theme.colorScheme.outlineVariant,
                    ),
                    ListTile(
                      leading: _SettingsIconBadge(
                        icon: Icons.notifications_outlined,
                        color: theme.brightness == Brightness.dark
                            ? AppColors.amberAccent
                            : AppColors.tealDeep,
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
                      color: theme.colorScheme.outlineVariant,
                    ),
                    ListTile(
                      leading: _SettingsIconBadge(
                        icon: Icons.backup_outlined,
                        color: AppColors.secondaryTeal,
                      ),
                      title: const Text(
                        'Backup & Data Portability',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text('Export or restore JSON backups'),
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
              const AppSectionHeader(
                title: 'Workspace Endpoint',
                subtitle: 'Local storage active; configure server endpoint when connected',
              ),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _serverController,
                      decoration: const InputDecoration(
                        labelText: 'WTMG Server URL',
                        prefixIcon: Icon(Icons.dns_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.tonal(
                        onPressed: () {
                          appState
                              .setPlaceholderServerUrl(_serverController.text);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Saved server URL preference.'),
                            ),
                          );
                        },
                        child: const Text('Save Endpoint'),
                      ),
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
                    ListTile(
                      leading: _SettingsIconBadge(
                        icon: Icons.admin_panel_settings_outlined,
                        color: AppColors.indigoAccent,
                      ),
                      title: const Text(
                        'Group Admin',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Approvals, roles, categories, and group backups',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () =>
                          Navigator.of(context).pushNamed(RouteNames.admin),
                    ),
                    Divider(
                      height: 1,
                      indent: 68,
                      color: theme.colorScheme.outlineVariant,
                    ),
                    ListTile(
                      leading: _SettingsIconBadge(
                        icon: Icons.login_outlined,
                        color: theme.brightness == Brightness.dark
                            ? AppColors.amberAccent
                            : AppColors.tealDeep,
                      ),
                      title: const Text(
                        'Account & Access',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Sign in, request group access, or update password',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context)
                          .pushNamed(RouteNames.authSignIn),
                    ),
                    Divider(
                      height: 1,
                      indent: 68,
                      color: theme.colorScheme.outlineVariant,
                    ),
                    ListTile(
                      leading: _SettingsIconBadge(
                        icon: Icons.delete_forever_outlined,
                        color: theme.colorScheme.error,
                      ),
                      title: Text(
                        'Clear All Workspace Data',
                        style: TextStyle(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: const Text(
                        'Erase all tasks, lists, members, and return to onboarding',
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
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDanger = color == Theme.of(context).colorScheme.error;
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: isDanger
            ? color.withAlpha(24)
            : (isDark ? AppColors.darkSurfaceSubtle : AppColors.peachCard),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}
