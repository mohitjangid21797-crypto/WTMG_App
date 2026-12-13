import 'package:material_ui/material_ui.dart';
import '../core/constants/app_colors.dart';
import '../core/layout/responsive_scaffold.dart';
import '../core/navigation/route_names.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/azure_curved_layout.dart';
import '../features/admin/admin_screen.dart';
import '../features/calendar/calendar_screen.dart';
import '../features/home/home_screen.dart';
import '../features/lists/lists_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/onboarding/workspace_setup_screen.dart';
import '../features/projects/projects_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/tasks/my_tasks_screen.dart';
import '../features/team/team_screen.dart';
import '../state/app_state.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const List<Widget> _tabletPages = [
    HomeScreen(),
    MyTasksScreen(),
    ListsScreen(),
    ProjectsScreen(),
    CalendarScreen(),
    TeamScreen(),
    ReportsScreen(),
    NotificationsScreen(),
    SettingsScreen(),
    AdminScreen(),
  ];

  static const List<Widget> _phonePages = [
    HomeScreen(),
    MyTasksScreen(),
    ListsScreen(),
    ProjectsScreen(),
    _WorkspaceMoreScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    if (!appState.userState.hasUsers) {
      return const WorkspaceSetupScreen();
    }

    final isTablet = ResponsiveScaffold.isTablet(context);
    final theme = Theme.of(context);
    final unread = appState.notificationState.unreadCount;

    if (isTablet) {
      final safeIndex = _selectedIndex.clamp(0, _tabletPages.length - 1);
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: safeIndex,
              onDestinationSelected: (i) => setState(() => _selectedIndex = i),
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: AppColors.azureHeroGradient(
                          isDark: theme.brightness == Brightness.dark,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.azurePrimary.withAlpha(70),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.water_drop_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'WTMG',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
              destinations: [
                const NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: Text('Home'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.check_circle_outline),
                  selectedIcon: Icon(Icons.check_circle),
                  label: Text('My Tasks'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.list_alt_outlined),
                  selectedIcon: Icon(Icons.list_alt_rounded),
                  label: Text('Lists'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.workspaces_outline),
                  selectedIcon: Icon(Icons.workspaces),
                  label: Text('Projects'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month),
                  label: Text('Calendar'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.groups_outlined),
                  selectedIcon: Icon(Icons.groups),
                  label: Text('Team'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.bar_chart_outlined),
                  selectedIcon: Icon(Icons.bar_chart_rounded),
                  label: Text('Reports'),
                ),
                NavigationRailDestination(
                  icon: Badge(
                    isLabelVisible: unread > 0,
                    label: Text('$unread'),
                    child: const Icon(Icons.notifications_outlined),
                  ),
                  selectedIcon: const Icon(Icons.notifications),
                  label: const Text('Alerts'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: Text('Settings'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.admin_panel_settings_outlined),
                  selectedIcon: Icon(Icons.admin_panel_settings),
                  label: Text('Admin'),
                ),
              ],
            ),
            VerticalDivider(width: 1, color: theme.colorScheme.outlineVariant),
            Expanded(
              child: IndexedStack(
                index: safeIndex,
                children: _tabletPages,
              ),
            ),
          ],
        ),
      );
    }

    final phoneIndex = _selectedIndex.clamp(0, _phonePages.length - 1);
    return Scaffold(
      body: IndexedStack(
        index: phoneIndex,
        children: _phonePages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: theme.colorScheme.outlineVariant.withAlpha(150),
            ),
          ),
          boxShadow: theme.brightness == Brightness.dark
              ? null
              : [
                  BoxShadow(
                    color: AppColors.charcoalInk.withAlpha(10),
                    blurRadius: 14,
                    offset: const Offset(0, -3),
                  ),
                ],
        ),
        child: NavigationBar(
          selectedIndex: phoneIndex,
          onDestinationSelected: (i) => setState(() => _selectedIndex = i),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.check_circle_outline),
              selectedIcon: Icon(Icons.check_circle),
              label: 'Tasks',
            ),
            const NavigationDestination(
              icon: Icon(Icons.list_alt_outlined),
              selectedIcon: Icon(Icons.list_alt_rounded),
              label: 'Lists',
            ),
            const NavigationDestination(
              icon: Icon(Icons.workspaces_outline),
              selectedIcon: Icon(Icons.workspaces),
              label: 'Projects',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: unread > 0,
                label: Text('$unread'),
                child: const Icon(Icons.grid_view_outlined),
              ),
              selectedIcon: const Icon(Icons.grid_view_rounded),
              label: 'More',
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkspaceMoreScreen extends StatelessWidget {
  const _WorkspaceMoreScreen();

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final currentUser = appState.userState.currentUser;
    final unread = appState.notificationState.unreadCount;

    final planningEntries = [
      (
        'Calendar',
        'Monthly deadline grid & daily tasks',
        Icons.calendar_month_outlined,
        RouteNames.calendar,
      ),
      (
        'Timeline',
        'Project windows & chronological spans',
        Icons.view_timeline_outlined,
        RouteNames.timeline,
      ),
      (
        'Search',
        'Find tasks, lists, projects, comments',
        Icons.search_rounded,
        RouteNames.search,
      ),
      (
        'Reports',
        'Productivity metrics, CSV & PDF export',
        Icons.bar_chart_rounded,
        RouteNames.reports,
      ),
    ];

    final groupEntries = [
      (
        'Research Team',
        'Members, academic ranks & supervisors',
        Icons.groups_outlined,
        RouteNames.team,
      ),
      (
        unread > 0 ? 'Notifications ($unread unread)' : 'Notifications',
        'Workspace activity inbox & preferences',
        Icons.notifications_outlined,
        RouteNames.notifications,
      ),
      (
        'Settings',
        'Profile, appearance, backup & export',
        Icons.settings_outlined,
        RouteNames.settings,
      ),
      (
        'Group Admin',
        'Approvals, roles, categories & backups',
        Icons.admin_panel_settings_outlined,
        RouteNames.admin,
      ),
      (
        'Account & Access',
        'Sign in, membership requests & verification',
        Icons.login_outlined,
        RouteNames.authSignIn,
      ),
    ];

    Widget buildSection(
      String title,
      List<(String, String, IconData, String)> items,
    ) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          AppCard(
            padding: EdgeInsets.zero,
            showShadow: true,
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 68,
                      color: theme.colorScheme.outlineVariant,
                    ),
                  ListTile(
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: theme.brightness == Brightness.dark
                            ? null
                            : AppColors.iconCircleGradient,
                        color: theme.brightness == Brightness.dark
                            ? AppColors.darkSurfaceSubtle
                            : null,
                        shape: BoxShape.circle,
                        boxShadow: theme.brightness == Brightness.dark
                            ? null
                            : [
                                BoxShadow(
                                  color: AppColors.azurePrimary.withAlpha(38),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                      ),
                      child: Icon(
                        items[i].$3,
                        size: 20,
                        color: theme.brightness == Brightness.dark
                            ? AppColors.azurePrimary
                            : Colors.white,
                      ),
                    ),
                    title: Text(
                      items[i].$1,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(items[i].$2),
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    onTap: () => Navigator.of(context).pushNamed(items[i].$4),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AzureCurvedTopHeader(
                    title: 'Workspace',
                    subtitle: currentUser.displayName,
                    dateLabel: currentUser.academicRank.shortLabel,
                    avatarInitials: currentUser.initials,
                    avatarColor: currentUser.avatarColor,
                    onAvatarTap: () => Navigator.of(context).pushNamed(
                      RouteNames.profile,
                      arguments: currentUser.id,
                    ),
                    leadingAction: IconButton(
                      tooltip: 'Search workspace',
                      icon: const Icon(Icons.search_rounded),
                      onPressed: () =>
                          Navigator.of(context).pushNamed(RouteNames.search),
                    ),
                    secondaryAction: IconButton(
                      tooltip: 'Settings',
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () =>
                          Navigator.of(context).pushNamed(RouteNames.settings),
                    ),
                  ),
                  AzureCurvedSheet(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        buildSection('Planning & Insights', planningEntries),
                        const SizedBox(height: 22),
                        buildSection('Group & Preferences', groupEntries),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
