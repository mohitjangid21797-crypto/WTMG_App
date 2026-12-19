import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/status_chip.dart';
import '../../state/app_state.dart';
import 'widgets/admin_access_denied.dart';

class SystemStatusScreen extends StatefulWidget {
  const SystemStatusScreen({super.key});

  @override
  State<SystemStatusScreen> createState() => _SystemStatusScreenState();
}

class _SystemStatusScreenState extends State<SystemStatusScreen> {
  bool _loading = false;
  bool _loadedOnce = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadedOnce) {
      _loadedOnce = true;
      final appState = AppStateScope.of(context);
      if (appState.canViewSystemStatus) {
        _refresh(appState);
      }
    }
  }

  Future<void> _refresh(AppState appState) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await appState.loadSystemStatus();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = err;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final success = AppColors.success(isDark);
    final warning = AppColors.warning(isDark);
    final muted = AppColors.mutedText(isDark);

    if (!appState.canViewSystemStatus) {
      return Scaffold(
        appBar: AppBar(title: const Text('System Status')),
        body: const AdminAccessDenied(
          requiredRole: 'Verified Developer',
        ),
      );
    }

    final status = appState.systemStatus;
    final counts = (status['counts'] as Map<String, dynamic>?) ?? const {};
    final dialect = status['dialect'] as String? ?? 'unknown';
    final mailConfigured = status['mailConfigured'] as bool? ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('System Status'),
        actions: [
          IconButton(
            tooltip: 'Refresh diagnostics',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loading ? null : () => _refresh(appState),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_loading) const LinearProgressIndicator(),
              if (_error != null) ...[
                const SizedBox(height: 12),
                AppCard(
                  child: Text(_error!, style: TextStyle(color: warning)),
                ),
              ],
              const AppSectionHeader(
                title: 'Server & Workspace Diagnostics',
                subtitle: 'Live database, mail transport & policy configuration',
              ),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: _DiagnosticIcon(
                        icon: Icons.storage_outlined,
                        color: accent,
                        isDark: isDark,
                      ),
                      title: const Text(
                        'Server Database',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        'Dialect: $dialect · ${counts['users'] ?? appState.userState.users.length} users · ${counts['tasks'] ?? appState.taskState.allTasks.length} tasks · ${counts['lists'] ?? appState.listState.allLists.length} lists',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                          fontFeatures: AppTheme.tabularFeatures,
                        ),
                      ),
                      trailing: StatusChip(
                        label: 'Connected',
                        icon: Icons.check_circle_outline,
                        color: success,
                      ),
                    ),
                    Divider(height: 1, color: AppColors.border(isDark)),
                    ListTile(
                      leading: _DiagnosticIcon(
                        icon: Icons.mail_outline,
                        color: mailConfigured ? success : warning,
                        isDark: isDark,
                      ),
                      title: const Text(
                        'Approval & Verification Mailer',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        mailConfigured
                            ? 'SMTP transport configured'
                            : 'SMTP env vars missing — emails queued in diagnostics only',
                        style: theme.textTheme.bodySmall?.copyWith(color: muted),
                      ),
                      trailing: StatusChip(
                        label: mailConfigured ? 'Ready' : 'Unconfigured',
                        color: mailConfigured ? success : warning,
                      ),
                    ),
                    Divider(height: 1, color: AppColors.border(isDark)),
                    ListTile(
                      leading: _DiagnosticIcon(
                        icon: Icons.dns_outlined,
                        color: muted,
                        isDark: isDark,
                      ),
                      title: const Text(
                        'Server Endpoint',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        appState.serverUrl.isEmpty
                            ? 'Not configured'
                            : appState.serverUrl,
                        style: theme.textTheme.bodySmall?.copyWith(color: muted),
                      ),
                    ),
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

class _DiagnosticIcon extends StatelessWidget {
  const _DiagnosticIcon({
    required this.icon,
    required this.color,
    required this.isDark,
  });

  final IconData icon;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 34 : 22),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, size: 19, color: color),
    );
  }
}
