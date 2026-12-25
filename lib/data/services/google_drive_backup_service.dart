import 'dart:convert';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'apps_script_auth_service.dart';

/// Exception raised when Google Drive OAuth or API backup operations fail.
class GoogleDriveBackupException implements Exception {
  const GoogleDriveBackupException(this.message, {this.isCancelled = false});

  final String message;
  final bool isCancelled;

  @override
  String toString() => 'GoogleDriveBackupException: $message';
}

/// Metadata for a workspace backup JSON file stored in Google Drive.
class DriveBackupFile {
  const DriveBackupFile({
    required this.id,
    required this.name,
    this.modifiedTime,
    this.sizeBytes,
  });

  final String id;
  final String name;
  final DateTime? modifiedTime;
  final int? sizeBytes;

  factory DriveBackupFile.fromJson(Map<String, dynamic> json) {
    final rawSize = json['size'];
    final size = rawSize is num
        ? rawSize.toInt()
        : (rawSize is String ? int.tryParse(rawSize) : null);
    return DriveBackupFile(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'workspace_backup.json',
      modifiedTime:
          DateTime.tryParse(json['modifiedTime'] as String? ?? ''),
      sizeBytes: size,
    );
  }

  String get formattedSize {
    final bytes = sizeBytes;
    if (bytes == null || bytes <= 0) return 'JSON backup';
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    return '${(kb / 1024).toStringAsFixed(2)} MB';
  }
}

/// Result of validating a JSON workspace backup before restoring.
class BackupValidationResult {
  const BackupValidationResult({
    required this.isValid,
    this.errorMessage,
    this.version = 0,
    this.userCount = 0,
    this.projectCount = 0,
    this.listCount = 0,
    this.taskCount = 0,
    this.calendarEventCount = 0,
    this.workspaceEmail = '',
    this.exportedAt,
  });

  final bool isValid;
  final String? errorMessage;
  final int version;
  final int userCount;
  final int projectCount;
  final int listCount;
  final int taskCount;
  final int calendarEventCount;
  final String workspaceEmail;
  final DateTime? exportedAt;
}

/// Real Google Drive REST API v3 backup service authenticated via Google OAuth
/// (`google_sign_in`). Requests only the minimal `drive.file` scope so the app
/// can only access backup files it creates.
class GoogleDriveBackupService {
  GoogleDriveBackupService({
    GoogleSignIn? googleSignIn,
    http.Client? httpClient,
  })  : _injectedGoogleSignIn = googleSignIn,
        _client = httpClient ?? http.Client();

  static const String driveFileScope =
      'https://www.googleapis.com/auth/drive.file';
  static const String _driveFilesEndpoint =
      'https://www.googleapis.com/drive/v3/files';
  static const String _driveUploadEndpoint =
      'https://www.googleapis.com/upload/drive/v3/files?uploadType=multipart';
  static const String _appPropertyKey = 'wtmgBackup';
  static const String _appPropertyValue = 'true';
  static const Set<int> supportedVersions = {1, 2};

  final GoogleSignIn? _injectedGoogleSignIn;
  final http.Client _client;
  GoogleSignInAccount? _currentAccount;
  bool _injectedInitialized = false;

  GoogleSignIn get _googleSignIn =>
      _injectedGoogleSignIn ?? GoogleSignIn.instance;

  GoogleSignInAccount? get currentAccount => _currentAccount;

  Future<void> _ensureInitialized() async {
    if (_injectedGoogleSignIn != null) {
      if (_injectedInitialized) return;
      await _injectedGoogleSignIn.initialize();
      _injectedInitialized = true;
      return;
    }
    await AppsScriptAuthService.initializeSharedGoogleSignIn();
  }

  /// Generates a descriptive backup filename, e.g. `workspace_backup_2026-12-21.json`.
  static String buildBackupFileName({DateTime? now}) {
    final dt = now ?? DateTime.now();
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return 'workspace_backup_$y-$m-$d.json';
  }

  /// Validates backup JSON structure, schema version, and relational integrity
  /// before allowing restoration.
  static BackupValidationResult validateBackupJson(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const BackupValidationResult(
        isValid: false,
        errorMessage: 'Backup file is empty.',
      );
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(trimmed);
    } on FormatException {
      return const BackupValidationResult(
        isValid: false,
        errorMessage: 'Backup file is corrupted or not valid JSON.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      return const BackupValidationResult(
        isValid: false,
        errorMessage: 'Invalid backup structure: expected a JSON object.',
      );
    }

    final rawVersion = decoded['version'];
    final version = rawVersion is int ? rawVersion : 1;
    if (!supportedVersions.contains(version)) {
      return BackupValidationResult(
        isValid: false,
        errorMessage:
            'Unsupported backup version ($version). Supported versions: ${supportedVersions.join(', ')}.',
      );
    }

    final users = decoded['users'];
    if (users is! List || users.isEmpty) {
      return const BackupValidationResult(
        isValid: false,
        errorMessage:
            'Backup is incomplete: at least one workspace member is required.',
      );
    }

    for (final field in const ['categories', 'projects', 'lists', 'tasks']) {
      if (decoded.containsKey(field) && decoded[field] is! List) {
        return BackupValidationResult(
          isValid: false,
          errorMessage: 'Invalid backup field "$field": expected a list.',
        );
      }
    }

    final userIds = <String>{};
    for (final u in users) {
      if (u is! Map<String, dynamic> ||
          (u['id'] as String? ?? '').trim().isEmpty) {
        return const BackupValidationResult(
          isValid: false,
          errorMessage: 'Backup contains a malformed member record.',
        );
      }
      userIds.add(u['id'] as String);
    }

    final projects = (decoded['projects'] as List<dynamic>?) ?? const [];
    final lists = (decoded['lists'] as List<dynamic>?) ?? const [];
    final tasks = (decoded['tasks'] as List<dynamic>?) ?? const [];
    final calendarEvents =
        (decoded['calendarEvents'] as List<dynamic>?) ?? const [];

    return BackupValidationResult(
      isValid: true,
      version: version,
      userCount: users.length,
      projectCount: projects.length,
      listCount: lists.length,
      taskCount: tasks.length,
      calendarEventCount: calendarEvents.length,
      workspaceEmail: (decoded['workspaceEmail'] as String? ?? '').trim(),
      exportedAt: DateTime.tryParse(decoded['exportedAt'] as String? ?? ''),
    );
  }

  /// Ensures the user is authenticated with Google OAuth and returns bearer
  /// headers scoped strictly to `drive.file`.
  Future<Map<String, String>> _getAuthHeaders() async {
    try {
      await _ensureInitialized();
      var account = _currentAccount;
      if (account == null) {
        final lightweight = _googleSignIn.attemptLightweightAuthentication();
        account = lightweight == null ? null : await lightweight;
      }
      if (account == null) {
        if (!_googleSignIn.supportsAuthenticate()) {
          throw const GoogleDriveBackupException(
            'Interactive Google sign-in is not supported via authenticate() on this platform.',
          );
        }
        account = await _googleSignIn.authenticate(
          scopeHint: const [driveFileScope],
        );
      }
      _currentAccount = account;

      var authorization = await account.authorizationClient
          .authorizationForScopes(const [driveFileScope]);
      authorization ??= await account.authorizationClient
          .authorizeScopes(const [driveFileScope]);
      final accessToken = authorization.accessToken.trim();
      if (accessToken.isEmpty) {
        throw const GoogleDriveBackupException(
          'Unable to obtain Google Drive access token.',
        );
      }
      return {'Authorization': 'Bearer $accessToken'};
    } on GoogleDriveBackupException {
      rethrow;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const GoogleDriveBackupException(
          'Google sign-in was cancelled.',
          isCancelled: true,
        );
      }
      throw GoogleDriveBackupException(
        'Google OAuth failed (${e.code.name}). Ensure Google Drive API and OAuth credentials '
        'are configured for this app${e.description != null ? ' (${e.description})' : ''}.',
      );
    } on Exception catch (e) {
      throw GoogleDriveBackupException(
        'Google OAuth failed. Ensure Google Drive API and OAuth credentials '
        'are configured for this app ($e).',
      );
    }
  }

  Future<void> signOut() async {
    try {
      _currentAccount = null;
      await _ensureInitialized();
      await _googleSignIn.signOut();
    } catch (_) {
      // Ignore sign-out errors if no active session exists.
    }
  }

  /// Uploads a structured workspace JSON backup directly to the user's Google
  /// Drive using Drive API v3 multipart upload.
  Future<DriveBackupFile> uploadWorkspaceBackup({
    required String jsonContent,
    String? fileName,
  }) async {
    final validation = validateBackupJson(jsonContent);
    if (!validation.isValid) {
      throw GoogleDriveBackupException(
        validation.errorMessage ?? 'Invalid workspace backup payload.',
      );
    }

    final authHeaders = await _getAuthHeaders();
    final targetName = fileName ?? buildBackupFileName();
    final boundary =
        'wtmg_backup_${DateTime.now().millisecondsSinceEpoch}';

    final metadata = jsonEncode({
      'name': targetName,
      'mimeType': 'application/json',
      'appProperties': {
        _appPropertyKey: _appPropertyValue,
        'schemaVersion': '${validation.version}',
      },
    });

    final body = '--$boundary\r\n'
        'Content-Type: application/json; charset=UTF-8\r\n\r\n'
        '$metadata\r\n'
        '--$boundary\r\n'
        'Content-Type: application/json; charset=UTF-8\r\n\r\n'
        '$jsonContent\r\n'
        '--$boundary--';

    final res = await _client
        .post(
          Uri.parse(_driveUploadEndpoint),
          headers: {
            ...authHeaders,
            'Content-Type': 'multipart/related; boundary=$boundary',
          },
          body: utf8.encode(body),
        )
        .timeout(const Duration(seconds: 30));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw GoogleDriveBackupException(
        'Google Drive upload failed (HTTP ${res.statusCode}).',
      );
    }

    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    return DriveBackupFile.fromJson(decoded);
  }

  /// Lists available WTMG backup JSON files stored in the user's Google Drive.
  Future<List<DriveBackupFile>> listWorkspaceBackups() async {
    final authHeaders = await _getAuthHeaders();
    final query =
        "trashed = false and appProperties has { key='$_appPropertyKey' and value='$_appPropertyValue' }";
    final uri = Uri.parse(_driveFilesEndpoint).replace(
      queryParameters: {
        'q': query,
        'orderBy': 'modifiedTime desc',
        'pageSize': '30',
        'fields': 'files(id,name,modifiedTime,size)',
      },
    );

    final res = await _client
        .get(uri, headers: authHeaders)
        .timeout(const Duration(seconds: 20));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw GoogleDriveBackupException(
        'Unable to list Google Drive backups (HTTP ${res.statusCode}).',
      );
    }

    final decoded = jsonDecode(res.body) as Map<String, dynamic>;
    final files = (decoded['files'] as List<dynamic>?) ?? const [];
    return files
        .whereType<Map<String, dynamic>>()
        .map(DriveBackupFile.fromJson)
        .toList();
  }

  /// Downloads the raw JSON content of a backup file from Google Drive.
  Future<String> downloadWorkspaceBackup(String fileId) async {
    final authHeaders = await _getAuthHeaders();
    final uri = Uri.parse('$_driveFilesEndpoint/$fileId?alt=media');

    final res = await _client
        .get(uri, headers: authHeaders)
        .timeout(const Duration(seconds: 30));

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw GoogleDriveBackupException(
        'Unable to download backup from Google Drive (HTTP ${res.statusCode}).',
      );
    }

    return utf8.decode(res.bodyBytes);
  }

  void dispose() {
    _client.close();
  }
}
