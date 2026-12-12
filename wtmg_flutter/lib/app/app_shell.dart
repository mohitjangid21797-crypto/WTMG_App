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
              leading: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: DemoDataBadge(label: 'WTMG', compact: true),
              ),
              destinations: [
                const NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: Text('Home'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.checklist_outlined),
                  selectedIcon: Icon(Icons.checklist),
                  label: Text('My Tasks'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.list_alt_outlined),
                  selectedIcon: Icon(Icons.list_alt),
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
                  selectedIcon: Icon(Icons.bar_chart),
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
            const VerticalDivider(width: 1),
            Expanded(child: _tabletPages[safeIndex]),
          ],
        ),
      );
    }

    final phoneIndex = _selectedIndex.clamp(0, _phonePages.length - 1);
    return Scaffold(
      body: _phonePages[phoneIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: phoneIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Lists',
          ),
          NavigationDestination(
            icon: Icon(Icons.workspaces_outline),
            selectedIcon: Icon(Icons.workspaces),
            label: 'Projects',
          ),
          NavigationDestination(
            icon: Icon(Icons.apps_outlined),
            selectedIcon: Icon(Icons.apps),
            label: 'More',
          ),
        ],
      ),
    );
  }
}

class _WorkspaceMoreScreen extends StatelessWidget {
  const _WorkspaceMoreScreen();

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final unread = appState.notificationState.unreadCount;

    final entries = [
      (
        'Calendar',
        'Monthly deadline view',
        Icons.calendar_month_outlined,
        RouteNames.calendar,
      ),
      (
        'Timeline',
        'Project work schedule view',
        Icons.view_timeline_outlined,
        RouteNames.timeline,
      ),
      (
        'Team',
        'Profiles, ranks, and supervisory links',
        Icons.groups_outlined,
        RouteNames.team,
      ),
      (
        'Search',
        'Search tasks, lists, projects, comments',
        Icons.search,
        RouteNames.search,
      ),
      (
        'Reports',
        'Completion summaries & CSV demo preview',
        Icons.bar_chart_outlined,
        RouteNames.reports,
      ),
      (
        'Notifications ($unread unread)',
        'Local demo inbox & preferences',
        Icons.notifications_outlined,
        RouteNames.notifications,
      ),
      (
        'Settings',
        'Profile, theme, server placeholder, reset demo',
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
        'Sign in, sign up, confirm email, reset password',
        Icons.login_outlined,
        RouteNames.authSignIn,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workspace Directory'),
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
            children: entries
                .map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      padding: EdgeInsets.zero,
                      child: ListTile(
                        leading: Icon(e.$3),
                        title: Text(e.$1),
                        subtitle: Text(e.$2),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).pushNamed(e.$4),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}
