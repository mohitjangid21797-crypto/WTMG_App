import 'package:material_ui/material_ui.dart';
import '../core/navigation/route_names.dart';
import '../data/models/task.dart';
import '../data/models/work_list.dart';
import '../features/admin/admin_screen.dart';
import '../features/admin/app_releases_screen.dart';
import '../features/admin/approvals_screen.dart';
import '../features/admin/audit_logs_screen.dart';
import '../features/admin/categories_screen.dart';
import '../features/admin/group_backups_screen.dart';
import '../features/admin/group_details_screen.dart';
import '../features/admin/people_roles_screen.dart';
import '../features/admin/system_status_screen.dart';
import '../features/auth/confirm_email_screen.dart';
import '../features/auth/pending_approval_screen.dart';
import '../features/auth/reset_password_screen.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/auth/sign_up_screen.dart';
import '../features/calendar/calendar_screen.dart';
import '../features/calendar/timeline_screen.dart';
import '../features/lists/list_detail_screen.dart';
import '../features/lists/list_edit_screen.dart';
import '../features/lists/lists_screen.dart';
import '../features/notifications/notification_settings_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/projects/project_detail_screen.dart';
import '../features/projects/projects_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/search/search_screen.dart';
import '../features/settings/account_settings_screen.dart';
import '../features/settings/backup_screen.dart';
import '../features/settings/profile_settings_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/tasks/my_tasks_screen.dart';
import '../features/tasks/task_detail_screen.dart';
import '../features/tasks/task_edit_screen.dart';
import '../features/team/profile_screen.dart';
import '../features/team/team_screen.dart';
import 'app_shell.dart';

class AppRoutes {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.home:
        return MaterialPageRoute(builder: (_) => const AppShell());
      case RouteNames.myTasks:
        return MaterialPageRoute(builder: (_) => const MyTasksScreen());
      case RouteNames.taskDetail:
        final taskId = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => TaskDetailScreen(taskId: taskId),
        );
      case RouteNames.taskEdit:
        final arg = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => TaskEditScreen(
            existingTask: arg is Task ? arg : null,
            initialListId: arg is String ? arg : null,
          ),
        );
      case RouteNames.lists:
        return MaterialPageRoute(builder: (_) => const ListsScreen());
      case RouteNames.listDetail:
        final listId = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => ListDetailScreen(listId: listId),
        );
      case RouteNames.listEdit:
        final existingList = settings.arguments as WorkList?;
        return MaterialPageRoute(
          builder: (_) => ListEditScreen(existingList: existingList),
        );
      case RouteNames.projects:
        return MaterialPageRoute(builder: (_) => const ProjectsScreen());
      case RouteNames.projectDetail:
        final projectId = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => ProjectDetailScreen(projectId: projectId),
        );
      case RouteNames.calendar:
        return MaterialPageRoute(builder: (_) => const CalendarScreen());
      case RouteNames.timeline:
        return MaterialPageRoute(builder: (_) => const TimelineScreen());
      case RouteNames.team:
        return MaterialPageRoute(builder: (_) => const TeamScreen());
      case RouteNames.profile:
        final userId = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => ProfileScreen(userId: userId),
        );
      case RouteNames.search:
        return MaterialPageRoute(builder: (_) => const SearchScreen());
      case RouteNames.reports:
        return MaterialPageRoute(builder: (_) => const ReportsScreen());
      case RouteNames.notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      case RouteNames.notificationSettings:
        return MaterialPageRoute(
          builder: (_) => const NotificationSettingsScreen(),
        );
      case RouteNames.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case RouteNames.accountSettings:
        return MaterialPageRoute(builder: (_) => const AccountSettingsScreen());
      case RouteNames.profileSettings:
        return MaterialPageRoute(
          builder: (_) => const ProfileSettingsScreen(),
        );
      case RouteNames.backup:
        return MaterialPageRoute(builder: (_) => const BackupScreen());
      case RouteNames.admin:
        return MaterialPageRoute(builder: (_) => const AdminScreen());
      case RouteNames.adminApprovals:
        return MaterialPageRoute(builder: (_) => const ApprovalsScreen());
      case RouteNames.adminPeople:
        return MaterialPageRoute(builder: (_) => const PeopleRolesScreen());
      case RouteNames.adminCategories:
        return MaterialPageRoute(builder: (_) => const CategoriesScreen());
      case RouteNames.adminGroupDetails:
        return MaterialPageRoute(builder: (_) => const GroupDetailsScreen());
      case RouteNames.adminGroupBackups:
        return MaterialPageRoute(builder: (_) => const GroupBackupsScreen());
      case RouteNames.adminAppReleases:
        return MaterialPageRoute(builder: (_) => const AppReleasesScreen());
      case RouteNames.adminSystemStatus:
        return MaterialPageRoute(builder: (_) => const SystemStatusScreen());
      case RouteNames.adminAuditLogs:
        return MaterialPageRoute(builder: (_) => const AuditLogsScreen());
      case RouteNames.authSignIn:
        return MaterialPageRoute(builder: (_) => const SignInScreen());
      case RouteNames.authSignUp:
        return MaterialPageRoute(builder: (_) => const SignUpScreen());
      case RouteNames.authConfirmEmail:
        return MaterialPageRoute(builder: (_) => const ConfirmEmailScreen());
      case RouteNames.authResetPassword:
        return MaterialPageRoute(builder: (_) => const ResetPasswordScreen());
      case RouteNames.authPendingApproval:
        return MaterialPageRoute(
          builder: (_) => const PendingApprovalScreen(),
        );
      default:
        return MaterialPageRoute(builder: (_) => const AppShell());
    }
  }
}
