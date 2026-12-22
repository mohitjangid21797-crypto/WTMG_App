import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/demo_constants.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../data/services/google_drive_backup_service.dart';
import '../../data/services/local_backup_file_service.dart';
import '../../state/app_state.dart';

/// Backup & restore interface powered by Google Drive REST API v3 (`drive.file`
/// minimal OAuth scope) and direct local JSON export (`workspace_backup_YYYY-MM-DD.json`).
class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  final GoogleDriveBackupService _driveService = GoogleDriveBackupService();

  bool _isBackingUpDrive = false;
  bool _isRestoringDrive = false;
  bool _isDownloadingJson = false;
  String? _statusMessage;
  bool _isError = false;
  String? _lastBackupName;
  DateTime? _lastBackupAt;

  bool get _isBusy =>
      _isBackingUpDrive || _isRestoringDrive || _isDownloadingJson;

  @override
  void dispose() {
    _driveService.dispose();
    super.dispose();
  }

  void _setStatus(String message, {bool isError = false}) {
    if (!mounted) return;
    setState(() {
      _statusMessage = message;
      _isError = isError;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _backupToGoogleDrive(AppState appState) async {
    setState(() {
      _isBackingUpDrive = true;
      _statusMessage = null;
      _isError = false;
    });

    try {
      final jsonContent = appState.exportWorkspaceJson();
      final fileName = GoogleDriveBackupService.buildBackupFileName();
      final uploaded = await _driveService.uploadWorkspaceBackup(
        jsonContent: jsonContent,
        fileName: fileName,
      );
      if (!mounted) return;
      setState(() {
        _lastBackupName = uploaded.name;
        _lastBackupAt = uploaded.modifiedTime ?? DateTime.now();
      });
      _setStatus('Backed up "${uploaded.name}" to Google Drive.');
    } on GoogleDriveBackupException catch (e) {
      if (e.isCancelled) {
        if (mounted) {
          setState(() {
            _statusMessage = 'Google Drive backup cancelled.';
            _isError = false;
          });
        }
      } else {
        _setStatus(e.message, isError: true);
      }
    } catch (e) {
      _setStatus('Google Drive backup failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isBackingUpDrive = false);
    }
  }

  Future<void> _restoreFromGoogleDrive(AppState appState) async {
    setState(() {
      _isRestoringDrive = true;
      _statusMessage = null;
      _isError = false;
    });

    try {
      final files = await _driveService.listWorkspaceBackups();
      if (!mounted) return;

      if (files.isEmpty) {
        _setStatus(
          'No WTMG backups were found in your Google Drive.',
          isError: false,
        );
        return;
      }

      final selected = await _showBackupPickerDialog(files);
      if (selected == null || !mounted) return;

      final rawJson = await _driveService.downloadWorkspaceBackup(selected.id);
      if (!mounted) return;

      final validation = GoogleDriveBackupService.validateBackupJson(rawJson);
      if (!validation.isValid) {
        _setStatus(
          validation.errorMessage ?? 'Selected backup file is invalid.',
          isError: true,
        );
        return;
      }

      final confirmed = await _showRestoreConfirmDialog(selected, validation);
      if (confirmed != true || !mounted) return;

      final restored = appState.importWorkspaceJson(rawJson);
      if (restored) {
        _setStatus('Workspace restored from "${selected.name}".');
      } else {
        _setStatus(
          'Unable to apply the backup data. Current workspace was kept unchanged.',
          isError: true,
        );
      }
    } on GoogleDriveBackupException catch (e) {
      if (e.isCancelled) {
        if (mounted) {
          setState(() {
            _statusMessage = 'Google Drive restore cancelled.';
            _isError = false;
          });
        }
      } else {
        _setStatus(e.message, isError: true);
      }
    } catch (e) {
      _setStatus('Google Drive restore failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isRestoringDrive = false);
    }
  }

  Future<DriveBackupFile?> _showBackupPickerDialog(
    List<DriveBackupFile> files,
  ) {
    return showDialog<DriveBackupFile>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        title: const Text('Select Backup to Restore'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440, maxHeight: 340),
          child: SizedBox(
            width: double.maxFinite,
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: files.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (ctx, index) {
                final file = files[index];
                final subtitleParts = <String>[
                  if (file.modifiedTime != null)
                    DemoConstants.formatDateTime(file.modifiedTime!.toLocal()),
                  file.formattedSize,
                ];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: const Icon(Icons.description_outlined),
                  title: Text(
                    file.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    subtitleParts.join(' · '),
                    style: const TextStyle(fontSize: 12),
                  ),
                  onTap: () => Navigator.of(dialogContext).pop(file),
                );
              },
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(null),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showRestoreConfirmDialog(
    DriveBackupFile file,
    BackupValidationResult validation,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        title: const Text('Confirm Workspace Restore'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Restoring "${file.name}" will replace the current workspace data on this device.',
                ),
                const SizedBox(height: 12),
                Text(
                  'Backup contents (schema v${validation.version}):',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text('• ${validation.userCount} members'),
                Text('• ${validation.projectCount} projects'),
                Text('• ${validation.listCount} lists'),
                Text('• ${validation.taskCount} tasks'),
                if (validation.calendarEventCount > 0)
                  Text('• ${validation.calendarEventCount} calendar events'),
                if (validation.workspaceEmail.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Workspace email: ${validation.workspaceEmail}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ],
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
            child: const Text('Restore Now'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadBackupJson(AppState appState) async {
    setState(() {
      _isDownloadingJson = true;
      _statusMessage = null;
      _isError = false;
    });

    try {
      final jsonContent = appState.exportWorkspaceJson();
      final fileName = GoogleDriveBackupService.buildBackupFileName();
      final result = await LocalBackupFileService.saveJsonBackup(
        jsonContent: jsonContent,
        fileName: fileName,
      );
      if (!mounted) return;
      if (result.cancelled) {
        setState(() {
          _statusMessage = 'JSON download cancelled.';
          _isError = false;
        });
      } else if (result.saved) {
        setState(() {
          _lastBackupName = result.fileName ?? fileName;
          _lastBackupAt = DateTime.now();
        });
        final where = result.locationLabel != null
            ? ' (${result.locationLabel})'
            : '';
        _setStatus('Saved ${result.fileName ?? fileName}$where.');
      } else {
        _setStatus(
          result.errorMessage ?? 'Could not save backup file.',
          isError: true,
        );
      }
    } catch (e) {
      _setStatus('JSON export failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isDownloadingJson = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final muted = AppColors.mutedText(isDark);
    final workspaceEmail = appState.workspaceAccountEmail;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup Your Data'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 620,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: accent.withAlpha(isDark ? 36 : 18),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.cloud_done_outlined,
                            color: accent,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Backup Your Data',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                workspaceEmail.isNotEmpty
                                    ? workspaceEmail
                                    : 'Workspace backup & recovery',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Securely back up your workspace data to Google Drive and restore it whenever required.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: muted,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Divider(height: 1, color: AppColors.border(isDark)),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth < 340) {
                            return Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _CountChip(
                                        label: 'Members',
                                        value: appState.userState.users.length,
                                      ),
                                    ),
                                    Container(
                                      width: 1,
                                      height: 28,
                                      color: AppColors.border(isDark),
                                    ),
                                    Expanded(
                                      child: _CountChip(
                                        label: 'Projects',
                                        value: appState
                                            .listState.allProjects.length,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _CountChip(
                                        label: 'Lists',
                                        value:
                                            appState.listState.allLists.length,
                                      ),
                                    ),
                                    Container(
                                      width: 1,
                                      height: 28,
                                      color: AppColors.border(isDark),
                                    ),
                                    Expanded(
                                      child: _CountChip(
                                        label: 'Tasks',
                                        value:
                                            appState.taskState.allTasks.length,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(
                                child: _CountChip(
                                  label: 'Members',
                                  value: appState.userState.users.length,
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 28,
                                color: AppColors.border(isDark),
                              ),
                              Expanded(
                                child: _CountChip(
                                  label: 'Projects',
                                  value: appState.listState.allProjects.length,
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 28,
                                color: AppColors.border(isDark),
                              ),
                              Expanded(
                                child: _CountChip(
                                  label: 'Lists',
                                  value: appState.listState.allLists.length,
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 28,
                                color: AppColors.border(isDark),
                              ),
                              Expanded(
                                child: _CountChip(
                                  label: 'Tasks',
                                  value: appState.taskState.allTasks.length,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    Divider(height: 1, color: AppColors.border(isDark)),
                    if (_lastBackupAt != null && _lastBackupName != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.history_rounded,
                            size: 16,
                            color: muted,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Last backup: $_lastBackupName · ${DemoConstants.formatDateTime(_lastBackupAt!)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: muted,
                                fontFeatures: AppTheme.tabularFeatures,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: (_isError
                                  ? AppColors.danger(isDark)
                                  : AppColors.success(isDark))
                              .withAlpha(isDark ? 32 : 16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              _isError
                                  ? Icons.error_outline_rounded
                                  : Icons.check_circle_outline_rounded,
                              size: 18,
                              color: _isError
                                  ? AppColors.danger(isDark)
                                  : AppColors.success(isDark),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _statusMessage!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: _isError
                                      ? AppColors.danger(isDark)
                                      : AppColors.success(isDark),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed:
                          _isBusy ? null : () => _backupToGoogleDrive(appState),
                      icon: _isBackingUpDrive
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.cloud_upload_outlined),
                      label: Text(
                        _isBackingUpDrive
                            ? 'Backing Up...'
                            : 'Backup to Google Drive',
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _isBusy
                          ? null
                          : () => _restoreFromGoogleDrive(appState),
                      icon: _isRestoringDrive
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: accent,
                              ),
                            )
                          : const Icon(Icons.cloud_download_outlined),
                      label: Text(
                        _isRestoringDrive
                            ? 'Checking Google Drive...'
                            : 'Restore from Google Drive',
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed:
                          _isBusy ? null : () => _downloadBackupJson(appState),
                      icon: _isDownloadingJson
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: accent,
                              ),
                            )
                          : const Icon(Icons.download_rounded),
                      label: Text(
                        _isDownloadingJson
                            ? 'Saving JSON...'
                            : 'Download Backup as JSON',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                backgroundColor: AppColors.subtleSurface(isDark),
                showShadow: false,
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lock_outline_rounded, size: 18, color: muted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Uses minimal Google Drive access (drive.file) so the app only reads and writes backups it creates. Backups include tasks, projects, lists, team members, calendar events, comments, and theme preferences.',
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

class _CountChip extends StatelessWidget {
  const _CountChip({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            fontFeatures: AppTheme.tabularFeatures,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.mutedText(isDark),
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }
}
