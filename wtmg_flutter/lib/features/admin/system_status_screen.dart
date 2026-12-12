import 'package:flutter/material.dart';
import '../../core/constants/app_strings.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../state/app_state.dart';

class SystemStatusScreen extends StatelessWidget {
  const SystemStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);

    final items = [
      ('WTMG Server API', AppStrings.notConnectedNotice),
      ('PostgreSQL Sync Queue', AppStrings.notConnectedNotice),
      ('WebSocket Poke Channel', AppStrings.notConnectedNotice),
      ('Firebase Push Notifications', AppStrings.notConnectedNotice),
      ('Placeholder Endpoint', appState.placeholderServerUrl),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('System Status (Demo)'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: DemoDataBadge(compact: true),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 720,
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Integration Status Placeholder',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'This screen does not perform network health checks. All backend services are intentionally disconnected in the frontend-first phase.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const Divider(height: 24),
                ...items.map(
                  (entry) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(entry.$1),
                    trailing: Text(
                      entry.$2,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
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
