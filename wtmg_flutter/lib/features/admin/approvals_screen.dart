import 'package:flutter/material.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../state/app_state.dart';

class ApprovalsScreen extends StatelessWidget {
  const ApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final approvals = appState.userState.approvals;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Member Approvals (Demo)'),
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
            children: approvals.map((req) {
              final supervisor =
                  appState.userState.usersById[req.requestedSupervisorId];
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
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Chip(
                            label: Text(req.status.toUpperCase()),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                      Text(
                        '${req.emailPlaceholder} · ${req.requestedRank.label}',
                        style: theme.textTheme.bodySmall,
                      ),
                      Text(
                        'Requested supervisor: ${supervisor?.displayName ?? req.requestedSupervisorId} · Submitted ${req.submittedAtLabel}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(req.note, style: theme.textTheme.bodyMedium),
                      if (req.status == 'pending') ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            FilledButton(
                              onPressed: () => appState.userState
                                  .resolveApproval(req.id, 'approved'),
                              child: const Text('Approve (Demo)'),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () => appState.userState
                                  .resolveApproval(req.id, 'declined'),
                              child: const Text('Decline'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
