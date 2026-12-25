import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'google_drive_backup_service.dart';

/// Outcome of saving a JSON workspace backup directly to device storage.
class LocalBackupSaveResult {
  const LocalBackupSaveResult({
    required this.saved,
    this.cancelled = false,
    this.fileName,
    this.locationLabel,
    this.errorMessage,
  });

  final bool saved;
  final bool cancelled;
  final String? fileName;
  final String? locationLabel;
  final String? errorMessage;
}

/// Saves workspace JSON backups to accessible device storage on Android, iOS,
/// desktop, and web platforms using `file_picker` with a `path_provider`
/// fallback where needed.
class LocalBackupFileService {
  static Future<LocalBackupSaveResult> saveJsonBackup({
    required String jsonContent,
    String? fileName,
  }) async {
    final targetName =
        fileName ?? GoogleDriveBackupService.buildBackupFileName();
    final bytes = Uint8List.fromList(utf8.encode(jsonContent));

    try {
      final savedUri = await FilePicker.saveFile(
        dialogTitle: 'Save Workspace Backup',
        fileName: targetName,
        mimeType: 'application/json',
        bytes: bytes,
      );

      if (savedUri == null) {
        if (kIsWeb) {
          return LocalBackupSaveResult(
            saved: true,
            fileName: targetName,
            locationLabel: 'Browser downloads folder',
          );
        }
        return const LocalBackupSaveResult(
          saved: false,
          cancelled: true,
        );
      }

      final filePath = savedUri.scheme == 'file' ? savedUri.toFilePath() : '';

      // On desktop platforms saveFile returns a file URI without writing bytes.
      if (!kIsWeb && filePath.isNotEmpty) {
        final file = File(filePath);
        if (!await file.exists() || await file.length() == 0) {
          await file.writeAsBytes(bytes, flush: true);
        }
      }

      final locationLabel =
          filePath.isNotEmpty ? filePath : savedUri.toString();

      return LocalBackupSaveResult(
        saved: true,
        fileName: targetName,
        locationLabel: locationLabel.isEmpty ? targetName : locationLabel,
      );
    } on UnsupportedError {
      return _writeToAppDocumentsFallback(targetName, bytes);
    } on Exception catch (e) {
      if (kIsWeb) {
        return LocalBackupSaveResult(
          saved: false,
          errorMessage: 'Unable to download backup file: $e',
        );
      }
      return _writeToAppDocumentsFallback(targetName, bytes);
    }
  }

  static Future<LocalBackupSaveResult> _writeToAppDocumentsFallback(
    String fileName,
    Uint8List bytes,
  ) async {
    try {
      final dir = Platform.isAndroid
          ? (await getExternalStorageDirectory() ??
              await getApplicationDocumentsDirectory())
          : await getApplicationDocumentsDirectory();
      final file = File('${dir.path}${Platform.pathSeparator}$fileName');
      await file.writeAsBytes(bytes, flush: true);
      return LocalBackupSaveResult(
        saved: true,
        fileName: fileName,
        locationLabel: file.path,
      );
    } on Exception catch (e) {
      return LocalBackupSaveResult(
        saved: false,
        errorMessage: 'Could not save backup file to device storage: $e',
      );
    }
  }
}
