import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/status_chip.dart';
import '../../state/app_state.dart';
import 'widgets/admin_access_denied.dart';

class AuditLogsScreen extends StatefulWidget {
  const AuditLogsScreen({super.key});

  @override
  State<AuditLogsScreen> createState() => _AuditLogsScreenState();
}

class _AuditLogsScreenState extends State<AuditLogsScreen> {
  bool _loading = false;
  String? _error;
  bool _loadedOnce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadedOnce) {
      _loadedOnce = true;
      final appState = AppStateScope.of(context);
      if (appState.canManageUsersOrApprovals) {
        _refresh(appState);
      }
    }
  }

  Future<void> _refresh(AppState appState) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await appState.loadAuditLogs();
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
    final muted = AppColors.mutedText(isDark);

    if (!appState.canManageUsersOrApprovals) {
      return Scaffold(
        appBar: AppBar(title: const Text('Audit & Activity Logs')),
        body: const AdminAccessDenied(
          requiredRole: 'Verified Owner or Developer',
        ),
      );
    }

    final logs = appState.auditLogs;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Audit & Activity Logs'),
        actions: [
          IconButton(
            tooltip: 'Refresh audit logs',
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
                  child: Text(
                    _error!,
                    style: TextStyle(color: AppColors.danger(isDark)),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              if (logs.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    icon: Icons.fact_check_outlined,
                    title: 'No audit entries yet',
                    message:
                        'Registrations, approvals, role updates, and session revocations are recorded here.',
                  ),
                )
              else
                ...logs.map((entry) {
                  final eventType =
                      entry['event_type'] as String? ?? 'event';
                  final createdAt = entry['created_at'] as String? ?? '';
                  final actorId = entry['actor_user_id'] as String?;
                  final targetId = entry['target_user_id'] as String?;
                  final details = entry['details_json']?.toString() ?? '{}';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              StatusChip(label: eventType, color: accent),
                              Text(
                                createdAt,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: muted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (actorId != null || targetId != null)
                            Text(
                              [
                                if (actorId != null) 'Actor: $actorId',
                                if (targetId != null) 'Target: $targetId',
                              ].join(' · '),
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            details,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
