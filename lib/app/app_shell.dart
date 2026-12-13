import 'package:material_ui/material_ui.dart';
import '../core/constants/app_colors.dart';
import '../core/layout/responsive_scaffold.dart';
import '../core/navigation/route_names.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/editorial_hero_widgets.dart';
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

  void _openQuickCreateSheet(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetCtx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Quick Create',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Add a new research task, list, or project to your workspace.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                backgroundColor:
                    isDark ? AppColors.cyanSoft : AppColors.peachCard,
                borderColor: AppColors.cyanPrimary.withAlpha(isDark ? 120 : 90),
                padding: EdgeInsets.zero,
                showShadow: false,
                child: ListTile(
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: AppColors.cyanButtonGradient,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.add_task_rounded,
                      color: Colors.white,
                    ),
                  ),
                  title: const Text(
                    'Create New Task',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('Assign deadlines, priority & reviewers'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    Navigator.of(context).pushNamed(RouteNames.taskEdit);
                  },
                ),
              ),
              const SizedBox(height: 10),
              AppCard(
                padding: EdgeInsets.zero,
                showShadow: false,
                child: Column(
                  children: [
                    ListTile(
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceSubtle
                              : AppColors.peachCard,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(
                          Icons.list_alt_rounded,
                          color: isDark
                              ? AppColors.cyanPrimary
                              : AppColors.cyanDeep,
                        ),
                      ),
                      title: const Text(
                        'Create New List',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text('Personal private or shared work list'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(sheetCtx).pop();
                        Navigator.of(context).pushNamed(RouteNames.listEdit);
                      },
                    ),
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
                          color: isDark
                              ? AppColors.darkSurfaceSubtle
                              : AppColors.peachCard,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(
                          Icons.workspaces_outline,
                          color: isDark
                              ? AppColors.cyanPrimary
                              : AppColors.cyanDeep,
                        ),
                      ),
                      title: const Text(
                        'Open Projects',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text('Create or manage research projects'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(sheetCtx).pop();
                        Navigator.of(context).pushNamed(RouteNames.projects);
                      },
                    ),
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
                          color: isDark
                              ? AppColors.darkSurfaceSubtle
                              : AppColors.peachCard,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(
                          Icons.calendar_month_outlined,
                          color: isDark
                              ? AppColors.cyanPrimary
                              : AppColors.cyanDeep,
                        ),
                      ),
                      title: const Text(
                        'Schedule Calendar',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text('Inspect hourly schedule & deadlines'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(sheetCtx).pop();
                        Navigator.of(context).pushNamed(RouteNames.calendar);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    if (!appState.userState.hasUsers) {
      return const WorkspaceSetupScreen();
    }

    final isTablet = ResponsiveScaffold.isTablet(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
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
                        gradient: AppColors.azureHeroGradient(isDark: isDark),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.cyanPrimary.withAlpha(110),
                        ),
                      ),
                      child: const Icon(
                        Icons.water_drop_outlined,
                        color: AppColors.cyanPrimary,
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
                  icon: Icon(Icons.calendar_today_outlined),
                  selectedIcon: Icon(Icons.calendar_today_rounded),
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

    final phonePages = <Widget>[
      HomeScreen(
        onViewTasksTap: () => setState(() => _selectedIndex = 1),
        onViewListsProjectsTap: () => setState(() => _selectedIndex = 2),
      ),
      const MyTasksScreen(),
      const _ListsAndProjectsHub(),
      const _WorkspaceMoreScreen(),
    ];

    final phoneIndex = _selectedIndex.clamp(0, phonePages.length - 1);
    final activeNavColor = isDark ? AppColors.cyanPrimary : AppColors.cyanDeep;
    final inactiveNavColor = theme.colorScheme.onSurfaceVariant;

    Widget buildNavItem({
      required int index,
      required IconData icon,
      required IconData selectedIcon,
      required String label,
      required String tooltip,
      bool showBadge = false,
    }) {
      final selected = phoneIndex == index;
      return Expanded(
        child: Tooltip(
          message: tooltip,
          child: InkWell(
            onTap: () => setState(() => _selectedIndex = index),
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 62,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        selected ? selectedIcon : icon,
                        size: 22,
                        color: selected ? activeNavColor : inactiveNavColor,
                      ),
                      if (showBadge)
                        Positioned(
                          top: -2,
                          right: -4,
                          child: Container(
                            width: 7.5,
                            height: 7.5,
                            decoration: const BoxDecoration(
                              color: AppColors.cyanPrimary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? (isDark ? Colors.white : AppColors.charcoalInk)
                          : inactiveNavColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(
        index: phoneIndex,
        children: phonePages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF10151F) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          border: Border(
            top: BorderSide(
              color: isDark
                  ? AppColors.darkBorder.withAlpha(200)
                  : AppColors.lightBorder,
            ),
          ),
          boxShadow: isDark
              ? [
                  BoxShadow(
                    color: Colors.black.withAlpha(110),
                    blurRadius: 20,
                    offset: const Offset(0, -6),
                  ),
                ]
              : [
                  BoxShadow(
                    color: AppColors.charcoalInk.withAlpha(12),
                    blurRadius: 18,
                    offset: const Offset(0, -4),
                  ),
                ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 72,
            child: Row(
              children: [
                buildNavItem(
                  index: 0,
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                  label: 'Home',
                  tooltip: 'Home',
                ),
                buildNavItem(
                  index: 1,
                  icon: Icons.calendar_today_outlined,
                  selectedIcon: Icons.calendar_today_rounded,
                  label: 'Tasks',
                  tooltip: 'My Tasks',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Tooltip(
                    message: 'Create new',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _openQuickCreateSheet(context),
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 58,
                          height: 58,
                          padding: const EdgeInsets.all(4.5),
                          decoration: BoxDecoration(
                            color: AppColors.cyanPrimary
                                .withAlpha(isDark ? 36 : 42),
                            shape: BoxShape.circle,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: AppColors.cyanButtonGradient,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.cyanPrimary.withAlpha(115),
                                  blurRadius: 14,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 27,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                buildNavItem(
                  index: 2,
                  icon: Icons.list_alt_outlined,
                  selectedIcon: Icons.list_alt_rounded,
                  label: 'Lists',
                  tooltip: 'Lists & Projects',
                ),
                buildNavItem(
                  index: 3,
                  icon: Icons.person_outline_rounded,
                  selectedIcon: Icons.person_rounded,
                  label: 'Workspace',
                  tooltip: 'Workspace & More',
                  showBadge: unread > 0,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ListsAndProjectsHub extends StatefulWidget {
  const _ListsAndProjectsHub();

  @override
  State<_ListsAndProjectsHub> createState() => _ListsAndProjectsHubState();
}

class _ListsAndProjectsHubState extends State<_ListsAndProjectsHub> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _HubPillTab(
                      label: 'Work Lists',
                      selected: _tab == 0,
                      onTap: () => setState(() => _tab = 0),
                    ),
                  ),
                  Expanded(
                    child: _HubPillTab(
                      label: 'Projects',
                      selected: _tab == 1,
                      onTap: () => setState(() => _tab = 1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _tab,
            children: const [
              ListsScreen(embeddedInHub: true),
              ProjectsScreen(embeddedInHub: true),
            ],
          ),
        ),
      ],
    );
  }
}

class _HubPillTab extends StatelessWidget {
  const _HubPillTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected ? AppColors.cyanPrimary : Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              color: selected
                  ? AppColors.darkCanvas
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
            ),
          ),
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
    final isDark = theme.brightness == Brightness.dark;
    final currentUser = appState.userState.currentUser;
    final unread = appState.notificationState.unreadCount;

    final planningEntries = [
      (
        'Calendar',
        'Hourly timeline & monthly deadline grid',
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
                        color: isDark
                            ? AppColors.darkSurfaceSubtle
                            : AppColors.peachCard,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        items[i].$3,
                        size: 20,
                        color: isDark
                            ? AppColors.cyanPrimary
                            : AppColors.cyanDeep,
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

    final totalVisible = appState.visibleTasks.length;
    final doneVisible =
        appState.visibleTasks.where((t) => t.progress >= 100).length;
    final pct =
        totalVisible == 0 ? 0 : ((doneVisible / totalVisible) * 100).round();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EditorialTopBar(
                    leadingLine: 'Workspace',
                    accentLine: currentUser.displayName,
                    subtitle: currentUser.academicRank.label,
                    avatarInitials: currentUser.initials,
                    avatarColor: currentUser.avatarColor,
                    unreadCount: unread,
                    onAvatarTap: () => Navigator.of(context).pushNamed(
                      RouteNames.profile,
                      arguments: currentUser.id,
                    ),
                    onSearchTap: () =>
                        Navigator.of(context).pushNamed(RouteNames.search),
                    onNotificationsTap: () => Navigator.of(context)
                        .pushNamed(RouteNames.notifications),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TealProgressHeroCard(
                          headline: currentUser.researchFocus.isNotEmpty
                              ? currentUser.researchFocus
                              : 'Manage your team, schedule & workspace backups',
                          subtitle:
                              '${appState.userState.groupDetails.groupName} · ${appState.userState.users.length} members',
                          buttonLabel: 'View Profile',
                          onButtonTap: () => Navigator.of(context).pushNamed(
                            RouteNames.profile,
                            arguments: currentUser.id,
                          ),
                          progressPercent: pct,
                        ),
                        const SizedBox(height: 20),
                        buildSection('Planning & Insights', planningEntries),
                        const SizedBox(height: 20),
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
