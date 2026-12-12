import 'package:flutter/material.dart';
import '../core/layout/content_width.dart';
import '../core/layout/responsive_scaffold.dart';
import '../core/navigation/route_names.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/demo_data_badge.dart';
import '../features/admin/admin_screen.dart';
import '../features/calendar/calendar_screen.dart';
import '../features/home/home_screen.dart';
import '../features/lists/lists_screen.dart';
import '../features/notifications/notifications_screen.dart';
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
    final isTablet = ResponsiveScaffold.isTablet(context);
    final appState = AppStateScope.of(context);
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
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'W',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'WTMG',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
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
          border: Border(
            top: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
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
        'Completion summaries & CSV demo export',
        Icons.bar_chart_rounded,
        RouteNames.reports,
      ),
    ];

    final groupEntries = [
      (
        'Research Team',
        'Profiles, academic ranks & supervisors',
        Icons.groups_outlined,
        RouteNames.team,
      ),
      (
        unread > 0 ? 'Notifications ($unread unread)' : 'Notifications',
        'Local demo inbox & preferences',
        Icons.notifications_outlined,
        RouteNames.notifications,
      ),
      (
        'Settings',
        'Profile, appearance, server placeholder',
        Icons.settings_outlined,
        RouteNames.settings,
      ),
      (
        'Admin Simulation',
        'Role-gated group configuration demos',
        Icons.admin_panel_settings_outlined,
        RouteNames.admin,
      ),
      (
        'Auth Demo Flows',
        'Sign in, sign up, confirmation & reset',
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
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 56,
                      color: theme.colorScheme.outlineVariant,
                    ),
                  ListTile(
                    leading: Icon(
                      items[i].$3,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(items[i].$1),
                    subtitle: Text(items[i].$2),
                    trailing: const Icon(Icons.chevron_right),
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
      appBar: AppBar(
        title: const Text('Workspace'),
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
              buildSection('Planning & Insights', planningEntries),
              const SizedBox(height: 20),
              buildSection('Group & Preferences', groupEntries),
            ],
          ),
        ),
      ),
    );
  }
}
