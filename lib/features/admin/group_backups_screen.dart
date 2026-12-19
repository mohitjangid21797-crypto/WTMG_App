import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../state/app_state.dart';
import 'widgets/admin_access_denied.dart';

class GroupBackupsScreen extends StatefulWidget {
  const GroupBackupsScreen({super.key});

  @override
  State<GroupBackupsScreen> createState() => _GroupBackupsScreenState();
}

class _GroupBackupsScreenState extends State<GroupBackupsScreen> {
  final TextEditingController _restoreController = TextEditingController();
  String? _statusMessage;
  bool _isError = false;

  @override
  void dispose() {
    _restoreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);

    if (!appState.canEditGroupPolicy) {
      return Scaffold(
        appBar: AppBar(title: const Text('Group Backups')),
        body: const AdminAccessDenied(
          requiredRole: 'Verified Owner',
        ),
      );
    }

    final jsonBackup = appState.exportWorkspaceJson();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Backups'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppSectionHeader(
                title: 'Full Group Snapshot',
                subtitle: 'Export workspace members, projects, lists, and tasks.',
              ),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${appState.userState.users.length} members · ${appState.listState.allProjects.length} projects · ${appState.listState.allLists.length} lists · ${appState.taskState.allTasks.length} tasks',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: jsonBackup));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content:
                                Text('Group JSON backup copied to clipboard.'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Copy Group JSON Backup'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const AppSectionHeader(
                title: 'Restore Group Snapshot',
                subtitle: 'Paste previously exported WTMG JSON to restore.',
              ),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _restoreController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Backup JSON',
                        alignLabelWithHint: true,
                      ),
                    ),
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _statusMessage!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: _isError
                              ? theme.colorScheme.error
                              : theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        final ok = appState.importWorkspaceJson(
                          _restoreController.text.trim(),
                        );
                        setState(() {
                          if (ok) {
                            _statusMessage = 'Group backup restored.';
                            _isError = false;
                            _restoreController.clear();
                          } else {
                            _statusMessage =
                                'Invalid JSON backup payload. Please verify formatting.';
                            _isError = true;
                          }
                        });
                      },
                      icon: const Icon(Icons.restore_rounded, size: 18),
                      label: const Text('Restore Group Backup'),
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
