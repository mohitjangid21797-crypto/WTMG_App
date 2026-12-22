import 'package:material_ui/material_ui.dart';
import '../core/constants/app_colors.dart';
import '../core/layout/content_width.dart';
import '../core/layout/responsive_scaffold.dart';
import '../core/navigation/route_names.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/editorial_hero_widgets.dart';
import '../data/models/account_status.dart';
import '../features/admin/admin_screen.dart';
import '../features/auth/confirm_email_screen.dart';
import '../features/auth/pending_approval_screen.dart';
import '../features/auth/sign_in_screen.dart';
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

  void _openQuickCreateSheet(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final onAccent = AppColors.onAccent(isDark);

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            24 + MediaQuery.viewInsetsOf(sheetCtx).bottom,
          ),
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
                  color: AppColors.mutedText(isDark),
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                backgroundColor: AppColors.elevatedSurface(isDark),
                borderColor: accent.withAlpha(isDark ? 140 : 120),
                padding: EdgeInsets.zero,
                showShadow: false,
                child: ListTile(
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.add_task_rounded, color: onAccent),
                  ),
                  title: const Text(
                    'Create New Task',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('Assign deadlines, priority & reviewers'),
                  trailing: Icon(Icons.chevron_right_rounded, color: accent),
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
                          color: AppColors.subtleSurface(isDark),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.list_alt_rounded, color: accent),
                      ),
                      title: const Text(
                        'Create New List',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle:
                          const Text('Personal private or shared work list'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(sheetCtx).pop();
                        Navigator.of(context).pushNamed(RouteNames.listEdit);
                      },
                    ),
                    Divider(
                      height: 1,
                      indent: 68,
                      color: AppColors.border(isDark),
                    ),
                    ListTile(
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.subtleSurface(isDark),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.workspaces_outline, color: accent),
                      ),
                      title: const Text(
                        'Open Projects',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle:
                          const Text('Create or manage research projects'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(sheetCtx).pop();
                        Navigator.of(context).pushNamed(RouteNames.projects);
                      },
                    ),
                    Divider(
                      height: 1,
                      indent: 68,
                      color: AppColors.border(isDark),
                    ),
                    ListTile(
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.subtleSurface(isDark),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.calendar_month_outlined,
                          color: accent,
                        ),
                      ),
                      title: const Text(
                        'Schedule Calendar',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle:
                          const Text('Inspect hourly schedule & deadlines'),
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final onAccent = AppColors.onAccent(isDark);

    if (appState.isBootstrapping) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.obsidianInk,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.workspaces_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Restoring workspace...',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.6),
              ),
            ],
          ),
        ),
      );
    }

    if (!appState.isWorkspaceUnlocked) {
      switch (appState.accountState) {
        case AccountState.emailUnverified:
          return const ConfirmEmailScreen();
        case AccountState.approvalPending:
          return const PendingApprovalScreen();
        case AccountState.rejected:
        case AccountState.deactivated:
          return _BlockedAccountView(state: appState.accountState);
        case AccountState.signedOut:
        case AccountState.sessionExpired:
        case AccountState.approved:
        case AccountState.offlineCached:
          return const SignInScreen();
      }
    }

    final isTablet = ResponsiveScaffold.isTablet(context);
    final unread = appState.notificationState.unreadCount;
    final showAdminNav = appState.canAccessGroupAdmin;

    Widget wrapWithOfflineBanner(Widget child) {
      if (appState.isDemoMode) {
        return Column(
          children: [
            Material(
              color: AppColors.warning(isDark).withAlpha(isDark ? 36 : 26),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.visibility_outlined,
                        size: 16,
                        color: AppColors.warning(isDark),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Local demo mode · Not an authenticated session',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.warning(isDark),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: () {
                          setState(() => _selectedIndex = 0);
                          appState.exitDemoMode();
                        },
                        child: const Text('Exit Demo'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(child: child),
          ],
        );
      }
      if (!appState.isOfflineCached) return child;
      return Column(
        children: [
          Material(
            color: AppColors.warning(isDark).withAlpha(isDark ? 36 : 28),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      size: 16,
                      color: AppColors.warning(isDark),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Offline mode · Showing cached permitted workspace',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.warning(isDark),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => appState.refreshWorkspaceSync(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(child: child),
        ],
      );
    }

    if (isTablet) {
      final tabletPages = <Widget>[
        HomeScreen(
          onViewTasksTap: () => setState(() => _selectedIndex = 1),
          onViewListsProjectsTap: () => setState(() => _selectedIndex = 3),
          onAddTaskTap: () => _openQuickCreateSheet(context),
        ),
        const MyTasksScreen(),
        const ListsScreen(),
        const ProjectsScreen(),
        const CalendarScreen(),
        const TeamScreen(),
        const ReportsScreen(),
        const NotificationsScreen(),
        const SettingsScreen(),
        if (showAdminNav) const AdminScreen(),
      ];

      final safeIndex = _selectedIndex.clamp(0, tabletPages.length - 1);
      final currentUser = appState.userState.currentUser;

      return Scaffold(
        body: wrapWithOfflineBanner(
          Column(
            children: [
              _TopPillNavBar(
                selectedIndex: safeIndex,
                unreadCount: unread,
                showAdminNav: showAdminNav,
                userName: currentUser.displayName,
                userInitials: currentUser.initials,
                userRankLabel: currentUser.academicRank.label,
                userAvatarColor: currentUser.avatarColor,
                onSelectIndex: (i) => setState(() => _selectedIndex = i),
                onOpenProfile: () => Navigator.of(context).pushNamed(
                  RouteNames.profile,
                  arguments: currentUser.id,
                ),
                onOpenSettings: () => setState(() => _selectedIndex = 8),
                onOpenNotifications: () => setState(() => _selectedIndex = 7),
              ),
              Expanded(
                child: IndexedStack(
                  index: safeIndex,
                  children: tabletPages,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final phonePages = <Widget>[
      HomeScreen(
        onViewTasksTap: () => setState(() => _selectedIndex = 1),
        onViewListsProjectsTap: () => setState(() => _selectedIndex = 2),
        onAddTaskTap: () => _openQuickCreateSheet(context),
      ),
      const MyTasksScreen(),
      const _ListsAndProjectsHub(),
      const _WorkspaceMoreScreen(),
    ];

    final phoneIndex = _selectedIndex.clamp(0, phonePages.length - 1);
    final inactiveNavColor = AppColors.mutedText(isDark);

    Widget buildNavItem({
      required int index,
      required IconData icon,
      required IconData selectedIcon,
      required String label,
      bool showBadge = false,
    }) {
      final selected = phoneIndex == index;
      final fg = selected ? accent : inactiveNavColor;
      return Expanded(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => setState(() => _selectedIndex = index),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        selected ? selectedIcon : icon,
                        size: 22,
                        color: fg,
                      ),
                      if (showBadge && !selected)
                        Positioned(
                          top: -1,
                          right: -3,
                          child: Container(
                            width: 7.5,
                            height: 7.5,
                            decoration: BoxDecoration(
                              color: AppColors.emeraldGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: fg,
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
      body: wrapWithOfflineBanner(
        IndexedStack(
          index: phoneIndex,
          children: phonePages,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface(isDark),
          border: Border(
            top: BorderSide(color: AppColors.border(isDark)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 66),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: [
                  buildNavItem(
                    index: 0,
                    icon: Icons.dashboard_outlined,
                    selectedIcon: Icons.dashboard_rounded,
                    label: 'Dashboard',
                  ),
                  buildNavItem(
                    index: 1,
                    icon: Icons.task_alt_outlined,
                    selectedIcon: Icons.task_alt_rounded,
                    label: 'My Tasks',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Tooltip(
                      message: 'Create new',
                      child: Material(
                        color: accent,
                        borderRadius: BorderRadius.circular(12),
                        elevation: 0,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _openQuickCreateSheet(context),
                          child: SizedBox(
                            width: 46,
                            height: 46,
                            child: Icon(
                              Icons.add_rounded,
                              color: onAccent,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  buildNavItem(
                    index: 2,
                    icon: Icons.workspaces_outline,
                    selectedIcon: Icons.workspaces,
                    label: 'Projects',
                  ),
                  buildNavItem(
                    index: 3,
                    icon: Icons.menu_rounded,
                    selectedIcon: Icons.menu_rounded,
                    label: 'Workspace',
                    showBadge: unread > 0,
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

/// Sleek horizontal top pill navigation bar matching image_7c4eb086.png.
class _TopPillNavBar extends StatelessWidget {
  const _TopPillNavBar({
    required this.selectedIndex,
    required this.unreadCount,
    required this.showAdminNav,
    required this.userName,
    required this.userInitials,
    required this.userRankLabel,
    required this.userAvatarColor,
    required this.onSelectIndex,
    required this.onOpenProfile,
    required this.onOpenSettings,
    required this.onOpenNotifications,
  });

  final int selectedIndex;
  final int unreadCount;
  final bool showAdminNav;
  final String userName;
  final String userInitials;
  final String userRankLabel;
  final Color userAvatarColor;
  final ValueChanged<int> onSelectIndex;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final blue = AppColors.accent(isDark);
    final primaryInk = AppColors.primaryText(isDark);
    final muted = AppColors.mutedText(isDark);

    final navItems = <(int, String)>[
      (0, 'Dashboard'),
      (5, 'Teams'),
      (3, 'All Projects'),
      (4, 'Schedule'),
      (1, 'My Tasks'),
      (2, 'Lists'),
      (6, 'Reports'),
      if (showAdminNav) (9, 'Admin'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface(isDark),
        border: Border(
          bottom: BorderSide(color: AppColors.border(isDark)),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 60,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
            children: [
              // Brand lockup
              InkWell(
                onTap: () => onSelectIndex(0),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: blue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.workspaces_rounded,
                          size: 18,
                          color: isDark ? AppColors.darkCanvas : Colors.white,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Text(
                        'WTMG',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: primaryInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 24),
              // Clean horizontal typography nav with active underline indicator
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final item in navItems)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: InkWell(
                            onTap: () => onSelectIndex(item.$1),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              height: 60,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: selectedIndex == item.$1
                                        ? blue
                                        : Colors.transparent,
                                    width: 2.2,
                                  ),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                item.$2,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: selectedIndex == item.$1
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selectedIndex == item.$1
                                      ? primaryInk
                                      : muted,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Tooltip(
                message: 'Settings',
                child: IconButton(
                  onPressed: onOpenSettings,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.settings_outlined,
                    size: 19,
                    color: selectedIndex == 8 ? blue : muted,
                  ),
                ),
              ),
              Tooltip(
                message: 'Notifications',
                child: IconButton(
                  onPressed: onOpenNotifications,
                  visualDensity: VisualDensity.compact,
                  icon: Badge(
                    isLabelVisible: unreadCount > 0,
                    smallSize: 7,
                    backgroundColor: AppColors.emeraldGreenLight,
                    child: Icon(
                      Icons.notifications_none_rounded,
                      size: 20,
                      color: selectedIndex == 7 ? blue : muted,
                    ),
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 22,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                color: AppColors.border(isDark),
              ),
              // Right user profile trigger
              InkWell(
                onTap: onOpenProfile,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: userAvatarColor,
                        foregroundColor: Colors.white,
                        child: Text(
                          userInitials,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 140),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              userName,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: primaryInk,
                                height: 1.15,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              userRankLabel,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                                color: muted,
                                height: 1.15,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: muted,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _BlockedAccountView extends StatelessWidget {
  const _BlockedAccountView({required this.state});

  final AccountState state;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isDeactivated = state == AccountState.deactivated;

    return Scaffold(
      appBar: AppBar(title: Text(state.label)),
      body: Center(
        child: SingleChildScrollView(
          child: ContentWidth(
            maxWidth: 480,
            child: AppCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    isDeactivated ? Icons.block_rounded : Icons.cancel_outlined,
                    size: 50,
                    color: AppColors.danger(isDark),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    state.label,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    appState.statusMessage ?? state.description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.mutedText(isDark),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => appState.signOut(),
                    child: const Text('Use Another Account'),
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

class _ListsAndProjectsHub extends StatefulWidget {
  const _ListsAndProjectsHub();

  @override
  State<_ListsAndProjectsHub> createState() => _ListsAndProjectsHubState();
}

class _ListsAndProjectsHubState extends State<_ListsAndProjectsHub> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.subtleSurface(isDark),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border(isDark)),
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
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: selected ? AppColors.surface(isDark) : Colors.transparent,
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(7),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              color: selected
                  ? AppColors.primaryText(isDark)
                  : AppColors.mutedText(isDark),
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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
    final accent = AppColors.accent(isDark);
    final currentUser = appState.userState.currentUser;
    final unread = appState.notificationState.unreadCount;

    final planningEntries = [
      (
        'Schedule',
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
        'Members, roles & supervision links',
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
        'Account, profile, appearance & backup',
        Icons.settings_outlined,
        RouteNames.settings,
      ),
      if (appState.canAccessGroupAdmin)
        (
          'Group Admin',
          'Approvals, roles, categories & audit logs',
          Icons.admin_panel_settings_outlined,
          RouteNames.admin,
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
            showShadow: false,
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 68,
                      color: AppColors.border(isDark),
                    ),
                  ListTile(
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.subtleSurface(isDark),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(items[i].$3, size: 19, color: accent),
                    ),
                    title: Text(
                      items[i].$1,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(items[i].$2),
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.mutedText(isDark),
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
                    padding: EdgeInsets.fromLTRB(
                      MediaQuery.sizeOf(context).width < 360 ? 12 : 16,
                      4,
                      MediaQuery.sizeOf(context).width < 360 ? 12 : 16,
                      88,
                    ),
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
