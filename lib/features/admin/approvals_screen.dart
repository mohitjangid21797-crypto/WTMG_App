import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/admin_role.dart';
import '../../state/app_state.dart';

class ApprovalsScreen extends StatelessWidget {
  const ApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final currentUser = appState.userState.currentUser;
    final hasOwner = currentUser.hasAdminRole(AdminRole.owner);
    final approvals = appState.userState.approvals;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Member Approvals'),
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
              if (!hasOwner)
                AppCard(
                  backgroundColor:
                      theme.colorScheme.tertiaryContainer.withAlpha(65),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Owner Admin Role Required (Simulated)',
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
                            .toggleCurrentUserAdminRole(AdminRole.owner),
                        child: const Text('Enable Simulated Owner Role'),
                      ),
                    ],
                  ),
                )
              else if (approvals.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    icon: Icons.how_to_reg_outlined,
                    title: 'No approval requests',
                    message: 'All demo onboarding requests have been handled.',
                  ),
                )
              else
                ...approvals.map((req) {
                  final supervisor =
                      appState.userState.usersById[req.requestedSupervisorId];
                  final isPending = req.status == 'pending';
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
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              StatusChip(
                                label: req.status.toUpperCase(),
                                color: req.status == 'approved'
                                    ? AppColors.successGreen
                                    : req.status == 'rejected'
                                        ? AppColors.dangerRed
                                        : AppColors.warningAmber,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${req.emailPlaceholder} · ${req.requestedRank.label}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(req.note, style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 8),
                          Text(
                            'Requested supervisor: ${supervisor?.displayName ?? req.requestedSupervisorId} · Submitted ${req.submittedAtLabel}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          if (isPending) ...[
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                OutlinedButton(
                                  onPressed: () {
                                    appState.userState
                                        .resolveApproval(req.id, 'rejected');
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Marked ${req.displayName} as rejected (Demo).',
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text('Decline'),
                                ),
                                const SizedBox(width: 8),
                                FilledButton(
                                  onPressed: () {
                                    appState.userState
                                        .resolveApproval(req.id, 'approved');
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Approved ${req.displayName} in local demo.',
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text('Approve (Demo)'),
                                ),
                              ],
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
