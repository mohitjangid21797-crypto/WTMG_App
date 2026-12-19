import 'package:material_ui/material_ui.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_empty_state.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/demo/demo_data.dart';
import '../../state/app_state.dart';
import 'widgets/admin_access_denied.dart';

class AppReleasesScreen extends StatelessWidget {
  const AppReleasesScreen({super.key});

  Future<void> _showAddReleaseDialog(
    BuildContext context,
    AppState appState,
  ) async {
    final versionController = TextEditingController();
    final notesController = TextEditingController();
    var channel = 'Stable';

    final added = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          title: const Text('Add Release Note'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: versionController,
                      decoration: const InputDecoration(
                        labelText: 'Version',
                        hintText: 'e.g., 1.0.0',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: channel,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Channel'),
                      items: const [
                        DropdownMenuItem(
                          value: 'Stable',
                          child: Text('Stable'),
                        ),
                        DropdownMenuItem(value: 'Beta', child: Text('Beta')),
                        DropdownMenuItem(
                          value: 'Internal',
                          child: Text('Internal'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setDialogState(() => channel = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Release Notes (one per line)',
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Add Release'),
            ),
          ],
        ),
      ),
    );

    if (added == true && versionController.text.trim().isNotEmpty) {
      final now = DateTime.now();
      final dateStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final notes = notesController.text
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();
      appState.addRelease(
        DemoAppRelease(
          version: versionController.text.trim(),
          releasedAt: dateStr,
          channel: channel,
          notes: notes.isEmpty ? ['Workspace release published.'] : notes,
        ),
      );
    }

    versionController.dispose();
    notesController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);

    if (!appState.canViewSystemStatus) {
      return Scaffold(
        appBar: AppBar(title: const Text('App Releases')),
        body: const AdminAccessDenied(
          requiredRole: 'Verified Developer',
        ),
      );
    }

    final releases = appState.releases;

    return Scaffold(
      appBar: AppBar(
        title: const Text('App Releases'),
        actions: [
          IconButton(
            tooltip: 'Add release note',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddReleaseDialog(context, appState),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSectionHeader(
                title: 'Release History',
                subtitle: 'Workspace changelog entries',
                trailing: OutlinedButton.icon(
                  onPressed: () => _showAddReleaseDialog(context, appState),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add Entry'),
                ),
              ),
              if (releases.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    icon: Icons.new_releases_outlined,
                    title: 'No release notes yet',
                    message: 'Add a release entry to track group app versions.',
                  ),
                )
              else
                ...releases.map(
                  (rel) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'v${rel.version}',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              StatusChip(
                                label: rel.channel,
                                color: theme.colorScheme.primary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Date: ${rel.releasedAt}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...rel.notes.map(
                            (note) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('• '),
                                  Expanded(child: Text(note)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
