import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../state/app_state.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  final TextEditingController _restoreController = TextEditingController();
  String? _statusMessage;
  bool _isError = false;

  @override
  void dispose() {
    _restoreController.dispose();
    super.dispose();
  }

  void _copyBackup(BuildContext context, AppState appState) {
    final jsonText = appState.exportWorkspaceJson();
    Clipboard.setData(ClipboardData(text: jsonText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Workspace JSON backup copied to clipboard.'),
      ),
    );
  }

  void _restoreBackup(AppState appState) {
    final raw = _restoreController.text.trim();
    if (raw.isEmpty) {
      setState(() {
        _statusMessage = 'Paste exported JSON backup data before restoring.';
        _isError = true;
      });
      return;
    }
    final ok = appState.importWorkspaceJson(raw);
    setState(() {
      if (ok) {
        _statusMessage = 'Workspace backup restored successfully.';
        _isError = false;
        _restoreController.clear();
      } else {
        _statusMessage = 'Invalid backup format. Please paste a valid WTMG JSON export.';
        _isError = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final exportPreview = appState.exportWorkspaceJson();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup & Data Portability'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppSectionHeader(
                title: 'Export Workspace Backup',
                subtitle:
                    'Copy your complete workspace JSON snapshot (users, projects, lists, tasks, and settings).',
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
                    Container(
                      constraints: const BoxConstraints(maxHeight: 180),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: SingleChildScrollView(
                        child: SelectableText(
                          exportPreview,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => _copyBackup(context, appState),
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Copy JSON Backup'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const AppSectionHeader(
                title: 'Restore from Backup',
                subtitle: 'Paste previously exported WTMG JSON below.',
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
                        hintText: '{"version":1,"users":[...]}',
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
                      onPressed: () => _restoreBackup(appState),
                      icon: const Icon(Icons.restore_rounded, size: 18),
                      label: const Text('Restore Backup'),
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
