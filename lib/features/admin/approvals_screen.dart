import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/academic_rank.dart';
import '../../state/app_state.dart';
import 'widgets/admin_access_denied.dart';

class ApprovalsScreen extends StatefulWidget {
  const ApprovalsScreen({super.key});

  @override
  State<ApprovalsScreen> createState() => _ApprovalsScreenState();
}

class _ApprovalsScreenState extends State<ApprovalsScreen> {
  final Map<String, AcademicRank> _selectedRanks = {};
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
    final err = await appState.loadAdminApprovals();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = err;
    });
  }

  Future<void> _decide(
    AppState appState,
    String approvalId,
    String decision,
    AcademicRank approvedRank,
  ) async {
    setState(() => _loading = true);
    final res = await appState.decideApproval(
      approvalId: approvalId,
      decision: decision,
      approvedRank: approvedRank,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res.message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final success = AppColors.success(isDark);
    final danger = AppColors.danger(isDark);
    final warning = AppColors.warning(isDark);
    final muted = AppColors.mutedText(isDark);

    if (!appState.canManageUsersOrApprovals) {
      return Scaffold(
        appBar: AppBar(title: const Text('Member Approvals')),
        body: const AdminAccessDenied(
          requiredRole: 'Verified Owner or Developer',
        ),
      );
    }

    final approvals = appState.userState.approvals;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Member Approvals'),
        actions: [
          IconButton(
            tooltip: 'Refresh approvals',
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
                  backgroundColor: danger.withAlpha(24),
                  child: Text(
                    _error!,
                    style: TextStyle(color: danger, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              if (approvals.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    icon: Icons.how_to_reg_outlined,
                    title: 'No approval requests',
                    message:
                        'New users appear here after verifying their institutional email.',
                  ),
                )
              else
                ...approvals.map((req) {
                  final supervisor =
                      appState.userState.usersById[req.requestedSupervisorId];
                  final isPending = req.status == 'pending';
                  final statusColor = req.status == 'approved'
                      ? success
                      : req.status == 'rejected'
                          ? danger
                          : warning;
                  final statusIcon = req.status == 'approved'
                      ? Icons.check_circle_outline
                      : req.status == 'rejected'
                          ? Icons.cancel_outlined
                          : Icons.hourglass_top_rounded;
                  final assignedRank =
                      _selectedRanks[req.id] ?? req.approvedRank ?? req.requestedRank;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  req.displayName,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              StatusChip(
                                label: req.status.toUpperCase(),
                                icon: statusIcon,
                                color: statusColor,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${req.emailPlaceholder} · Requested: ${req.requestedRank.label}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: muted,
                            ),
                          ),
                          if (req.mobileNumber.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Mobile: ${req.mobileNumber}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: muted,
                              ),
                            ),
                          ],
                          if (req.note.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(req.note, style: theme.textTheme.bodyMedium),
                          ],
                          const SizedBox(height: 8),
                          Text(
                            '${req.assignedApproverLabel.isNotEmpty ? 'Approver: ${req.assignedApproverLabel} · ' : ''}Supervisor: ${supervisor?.displayName ?? (req.requestedSupervisorId.isEmpty ? 'None' : req.requestedSupervisorId)} · Submitted ${req.submittedAtLabel}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: muted,
                              fontFeatures: AppTheme.tabularFeatures,
                            ),
                          ),
                          if (isPending) ...[
                            const SizedBox(height: 12),
                            DropdownButtonFormField<AcademicRank>(
                              initialValue: assignedRank,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Approved Academic Role to Assign',
                              ),
                              items: AcademicRank.values
                                  .map(
                                    (r) => DropdownMenuItem(
                                      value: r,
                                      child: Text(r.label),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _selectedRanks[req.id] = v);
                                }
                              },
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Wrap(
                                alignment: WrapAlignment.end,
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  OutlinedButton(
                                    onPressed: _loading
                                        ? null
                                        : () => _decide(
                                              appState,
                                              req.id,
                                              'reject',
                                              assignedRank,
                                            ),
                                    child: const Text('Reject'),
                                  ),
                                  FilledButton(
                                    onPressed: _loading
                                        ? null
                                        : () => _decide(
                                              appState,
                                              req.id,
                                              'approve',
                                              assignedRank,
                                            ),
                                    child: const Text('Approve & Assign Rank'),
                                  ),
                                ],
                              ),
                            ),
                          ],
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
