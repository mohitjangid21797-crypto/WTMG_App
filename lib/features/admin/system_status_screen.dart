import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/admin_role.dart';
import '../../state/app_state.dart';

class SystemStatusScreen extends StatelessWidget {
  const SystemStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final hasDeveloper =
        appState.userState.currentUser.hasAdminRole(AdminRole.developer);

    return Scaffold(
      appBar: AppBar(
        title: const Text('System Status'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!hasDeveloper)
                AppCard(
                  backgroundColor:
                      theme.colorScheme.tertiaryContainer.withAlpha(65),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Developer Admin Role Required',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppStrings.simulatedRoleNotice,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      FilledButton.tonal(
                        onPressed: () => appState.userState
                            .toggleCurrentUserAdminRole(AdminRole.developer),
                        child: const Text('Grant Developer Role'),
                      ),
                    ],
                  ),
                )
              else ...[
                const AppSectionHeader(
                  title: 'Workspace Diagnostics',
                  subtitle: 'Live local workspace counts and configuration',
                ),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.memory_outlined),
                        title: const Text('Local Workspace Store'),
                        subtitle: Text(
                          '${appState.userState.users.length} members · ${appState.taskState.allTasks.length} tasks · ${appState.listState.allLists.length} lists · ${appState.listState.allProjects.length} projects',
                        ),
                        trailing: const StatusChip(
                          label: 'Active',
                          color: AppColors.successGreen,
                        ),
                      ),
                      Divider(height: 1, color: theme.colorScheme.outlineVariant),
                      const ListTile(
                        leading: Icon(Icons.shield_outlined),
                        title: Text('Visibility Policy Engine'),
                        subtitle: Text(
                          'Rank, supervision, and project membership checks',
                        ),
                        trailing: StatusChip(
                          label: 'Active',
                          color: AppColors.successGreen,
                        ),
                      ),
                      Divider(height: 1, color: theme.colorScheme.outlineVariant),
                      ListTile(
                        leading: const Icon(Icons.dns_outlined),
                        title: const Text('Server Endpoint'),
                        subtitle: Text(
                          appState.placeholderServerUrl.isEmpty
                              ? 'Not configured (Local mode)'
                              : appState.placeholderServerUrl,
                        ),
                        trailing: const StatusChip(
                          label: 'Local mode',
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
