import 'package:flutter/material.dart';
import '../../core/constants/app_strings.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../core/widgets/status_chip.dart';

class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup & Sync'),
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
              AppCard(
                backgroundColor:
                    theme.colorScheme.tertiaryContainer.withAlpha(65),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.cloud_off_outlined,
                          color: theme.colorScheme.tertiary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            AppStrings.notConnectedNotice,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Personal workspace exports, encrypted snapshots, and server synchronization require connecting to the future WTMG backend. No files or network transfers occur in this frontend demo.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const AppSectionHeader(title: 'Demo Backup Options'),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.download_outlined),
                      title: const Text('Personal Archive Snapshot'),
                      subtitle: const Text(
                        'Demo placeholder — file download not connected',
                      ),
                      trailing: const StatusChip(
                        label: 'Demo only',
                        color: Color(0xFF64748B),
                      ),
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Personal backup export is not connected in this frontend demo.',
                          ),
                        ),
                      ),
                    ),
                    Divider(height: 1, color: theme.colorScheme.outlineVariant),
                    ListTile(
                      leading: const Icon(Icons.sync_disabled_outlined),
                      title: const Text('Background Server Sync'),
                      subtitle: const Text('Offline local demo state active'),
                      trailing: const StatusChip(
                        label: 'Offline',
                        color: Color(0xFFD97706),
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
