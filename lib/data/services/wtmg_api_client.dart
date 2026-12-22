import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/academic_rank.dart';
import '../models/account_status.dart';
import '../models/app_user.dart';

class WtmgApiException implements Exception {
  const WtmgApiException({
    required this.message,
    this.statusCode = 0,
    this.code = 'UNKNOWN_ERROR',
    this.isNetworkError = false,
    this.user,
  });

  final String message;
  final int statusCode;
  final String code;
  final bool isNetworkError;
  final AppUser? user;

  @override
  String toString() => 'WtmgApiException($statusCode, $code): $message';
}

class AuthSessionPayload {
  const AuthSessionPayload({
    required this.token,
    required this.user,
    required this.groupDetails,
    this.expiresAt,
  });

  final String token;
  final AppUser user;
  final Map<String, dynamic> groupDetails;
  final String? expiresAt;
}

class WtmgApiClient {
  WtmgApiClient({http.Client? httpClient})
      : _client = httpClient ?? http.Client();

  final http.Client _client;

  Uri _uri(String serverUrl, String path) {
    final cleanBase = serverUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$cleanBase$normalizedPath');
  }

  Map<String, String> _headers({String? token}) => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  Future<Map<String, dynamic>> _requestJson(
    String method,
    String serverUrl,
    String path, {
    String? token,
    Map<String, dynamic>? body,
  }) async {
    late http.Response res;
    try {
      final uri = _uri(serverUrl, path);
      final headers = _headers(token: token);
      final encoded = body == null ? null : jsonEncode(body);
      switch (method) {
        case 'GET':
          res = await _client
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: 8));
          break;
        case 'POST':
          res = await _client
              .post(uri, headers: headers, body: encoded)
              .timeout(const Duration(seconds: 8));
          break;
        case 'PATCH':
          res = await _client
              .patch(uri, headers: headers, body: encoded)
              .timeout(const Duration(seconds: 8));
          break;
        case 'DELETE':
          res = await _client
              .delete(uri, headers: headers)
              .timeout(const Duration(seconds: 8));
          break;
        default:
          throw UnsupportedError('Unsupported HTTP method $method');
      }
    } on Exception catch (e) {
      throw WtmgApiException(
        message: 'Unable to reach workspace server: $e',
        isNetworkError: true,
        code: 'NETWORK_UNREACHABLE',
      );
    }

    Map<String, dynamic> decoded = {};
    if (res.body.isNotEmpty) {
      try {
        final raw = jsonDecode(res.body);
        if (raw is Map<String, dynamic>) decoded = raw;
      } catch (_) {}
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return decoded;
    }

    final rawUser = decoded['user'];
    throw WtmgApiException(
      statusCode: res.statusCode,
      code: (decoded['code'] as String?) ?? 'HTTP_${res.statusCode}',
      message: (decoded['message'] as String?) ??
          'Server returned status ${res.statusCode}.',
      user: rawUser is Map<String, dynamic> ? AppUser.fromServerJson(rawUser) : null,
    );
  }

  Future<bool> checkHealth(String serverUrl) async {
    try {
      final data = await _requestJson('GET', serverUrl, '/api/health');
      return data['ok'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<AuthSessionPayload> login({
    required String serverUrl,
    required String email,
    required String password,
  }) async {
    final data = await _requestJson(
      'POST',
      serverUrl,
      '/api/auth/login',
      body: {
        'email': email.trim().toLowerCase(),
        'password': password,
      },
    );
    return AuthSessionPayload(
      token: data['token'] as String? ?? '',
      expiresAt: data['expiresAt'] as String?,
      user: AppUser.fromServerJson(data['user'] as Map<String, dynamic>),
      groupDetails: (data['groupDetails'] as Map<String, dynamic>?) ?? const {},
    );
  }

  /// Registers a new user. Never sends admin flags, status fields, or approver overrides.
  Future<
      ({
        AppUser? user,
        String message,
        bool mailConfigured,
        bool verificationEmailSent,
        String? verificationEmailReason,
        bool approverConfigured,
        String approverLabel,
        bool approvalEmailSent,
        String approvalEmailStatus,
      })> register({
    required String serverUrl,
    required String displayName,
    required String email,
    required String password,
    required AcademicRank requestedAcademicRank,
    String mobileNumber = '',
    String requestedSupervisorId = '',
    String note = '',
  }) async {
    final trimmedMobile = mobileNumber.trim();
    final data = await _requestJson(
      'POST',
      serverUrl,
      '/api/auth/register',
      body: {
        'displayName': displayName.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
        'requestedAcademicRank': requestedAcademicRank.name,
        if (trimmedMobile.isNotEmpty) 'mobileNumber': trimmedMobile,
        'requestedSupervisorId': requestedSupervisorId.trim(),
        'note': note.trim(),
      },
    );
    final rawUser = data['user'];
    return (
      user: rawUser is Map<String, dynamic> ? AppUser.fromServerJson(rawUser) : null,
      message: (data['message'] as String?) ?? 'Registration submitted.',
      mailConfigured: data['mailConfigured'] as bool? ?? false,
      verificationEmailSent: data['verificationEmailSent'] as bool? ?? false,
      verificationEmailReason: data['verificationEmailReason'] as String?,
      approverConfigured: data['approverConfigured'] as bool? ?? false,
      approverLabel: (data['approverLabel'] as String?) ?? '',
      approvalEmailSent: data['approvalEmailSent'] as bool? ?? false,
      approvalEmailStatus:
          (data['approvalEmailStatus'] as String?) ?? 'awaiting_email_verification',
    );
  }

  Future<
      ({
        AppUser? user,
        String message,
        bool mailConfigured,
        bool approverConfigured,
        String approverLabel,
        bool approvalEmailSent,
        String approvalEmailStatus,
        String? approvalEmailReason,
      })> verifyEmail({
    required String serverUrl,
    required String token,
  }) async {
    final data = await _requestJson(
      'POST',
      serverUrl,
      '/api/auth/verify-email',
      body: {'token': token.trim()},
    );
    final rawUser = data['user'];
    return (
      user: rawUser is Map<String, dynamic> ? AppUser.fromServerJson(rawUser) : null,
      message: (data['message'] as String?) ?? 'Email verified.',
      mailConfigured: data['mailConfigured'] as bool? ?? false,
      approverConfigured: data['approverConfigured'] as bool? ?? false,
      approverLabel: (data['approverLabel'] as String?) ?? '',
      approvalEmailSent: data['approvalEmailSent'] as bool? ?? false,
      approvalEmailStatus: (data['approvalEmailStatus'] as String?) ?? '',
      approvalEmailReason: data['approvalEmailReason'] as String?,
    );
  }

  Future<String> resendVerification({
    required String serverUrl,
    required String email,
  }) async {
    final data = await _requestJson(
      'POST',
      serverUrl,
      '/api/auth/resend-verification',
      body: {'email': email.trim().toLowerCase()},
    );
    return (data['message'] as String?) ?? 'Verification email requested.';
  }

  Future<({AppUser user, Map<String, dynamic> groupDetails})> fetchMe({
    required String serverUrl,
    required String token,
  }) async {
    final data = await _requestJson(
      'GET',
      serverUrl,
      '/api/auth/me',
      token: token,
    );
    return (
      user: AppUser.fromServerJson(data['user'] as Map<String, dynamic>),
      groupDetails: (data['groupDetails'] as Map<String, dynamic>?) ?? const {},
    );
  }

  Future<void> logout({
    required String serverUrl,
    required String token,
    bool allDevices = false,
  }) async {
    await _requestJson(
      'POST',
      serverUrl,
      allDevices ? '/api/auth/logout-all' : '/api/auth/logout',
      token: token,
      body: const {},
    );
  }

  Future<String> changePassword({
    required String serverUrl,
    required String token,
    required String currentPassword,
    required String newPassword,
  }) async {
    final data = await _requestJson(
      'POST',
      serverUrl,
      '/api/auth/change-password',
      token: token,
      body: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
    return (data['message'] as String?) ?? 'Password updated.';
  }

  Future<String> changeEmail({
    required String serverUrl,
    required String token,
    required String currentPassword,
    required String newEmail,
  }) async {
    final data = await _requestJson(
      'POST',
      serverUrl,
      '/api/auth/change-email',
      token: token,
      body: {
        'currentPassword': currentPassword,
        'newEmail': newEmail.trim().toLowerCase(),
      },
    );
    return (data['message'] as String?) ?? 'Verification email dispatched.';
  }

  Future<String> requestPasswordReset({
    required String serverUrl,
    required String email,
  }) async {
    final data = await _requestJson(
      'POST',
      serverUrl,
      '/api/auth/request-password-reset',
      body: {'email': email.trim().toLowerCase()},
    );
    return (data['message'] as String?) ?? 'Password reset requested.';
  }

  Future<String> resetPassword({
    required String serverUrl,
    required String token,
    required String newPassword,
  }) async {
    final data = await _requestJson(
      'POST',
      serverUrl,
      '/api/auth/reset-password',
      body: {'token': token.trim(), 'newPassword': newPassword},
    );
    return (data['message'] as String?) ?? 'Password updated.';
  }

  Future<Map<String, dynamic>> fetchWorkspaceSync({
    required String serverUrl,
    required String token,
  }) {
    return _requestJson('GET', serverUrl, '/api/workspace/sync', token: token);
  }

  Future<AppUser> updateOwnProfile({
    required String serverUrl,
    required String token,
    required String displayName,
    required String researchFocus,
  }) async {
    final data = await _requestJson(
      'PATCH',
      serverUrl,
      '/api/workspace/profile',
      token: token,
      body: {
        'displayName': displayName.trim(),
        'researchFocus': researchFocus.trim(),
      },
    );
    return AppUser.fromServerJson(data['user'] as Map<String, dynamic>);
  }

  Future<List<Map<String, dynamic>>> fetchApprovals({
    required String serverUrl,
    required String token,
  }) async {
    final data = await _requestJson(
      'GET',
      serverUrl,
      '/api/admin/approvals',
      token: token,
    );
    return (data['approvals'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> decideApproval({
    required String serverUrl,
    required String token,
    required String approvalId,
    required String decision,
    AcademicRank? approvedRank,
  }) {
    return _requestJson(
      'POST',
      serverUrl,
      '/api/admin/approvals/$approvalId/decision',
      token: token,
      body: {
        'decision': decision,
        if (approvedRank != null) 'approvedAcademicRank': approvedRank.name,
      },
    );
  }

  Future<List<AppUser>> fetchAdminUsers({
    required String serverUrl,
    required String token,
  }) async {
    final data = await _requestJson(
      'GET',
      serverUrl,
      '/api/admin/users',
      token: token,
    );
    return (data['users'] as List<dynamic>? ?? [])
        .map((e) => AppUser.fromServerJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<AppUser> updateMemberRank({
    required String serverUrl,
    required String token,
    required String userId,
    required AcademicRank approvedRank,
  }) async {
    final data = await _requestJson(
      'PATCH',
      serverUrl,
      '/api/admin/users/$userId',
      token: token,
      body: {'approvedAcademicRank': approvedRank.name},
    );
    return AppUser.fromServerJson(data['user'] as Map<String, dynamic>);
  }

  Future<AppUser> deactivateMember({
    required String serverUrl,
    required String token,
    required String userId,
  }) async {
    final data = await _requestJson(
      'POST',
      serverUrl,
      '/api/admin/users/$userId/deactivate',
      token: token,
      body: const {},
    );
    return AppUser.fromServerJson(data['user'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> createCategory({
    required String serverUrl,
    required String token,
    required String name,
    required String iconLabel,
    required String description,
    required int displayColor,
  }) {
    return _requestJson(
      'POST',
      serverUrl,
      '/api/admin/categories',
      token: token,
      body: {
        'name': name,
        'iconLabel': iconLabel,
        'description': description,
        'displayColor': displayColor,
      },
    );
  }

  Future<void> deleteCategory({
    required String serverUrl,
    required String token,
    required String categoryId,
  }) async {
    await _requestJson(
      'DELETE',
      serverUrl,
      '/api/admin/categories/$categoryId',
      token: token,
    );
  }

  Future<Map<String, dynamic>> updateGroupDetails({
    required String serverUrl,
    required String token,
    required Map<String, dynamic> details,
  }) {
    return _requestJson(
      'PATCH',
      serverUrl,
      '/api/admin/group-details',
      token: token,
      body: details,
    );
  }

  Future<List<Map<String, dynamic>>> fetchAuditLogs({
    required String serverUrl,
    required String token,
  }) async {
    final data = await _requestJson(
      'GET',
      serverUrl,
      '/api/admin/audit-logs',
      token: token,
    );
    return (data['auditLogs'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> fetchSystemStatus({
    required String serverUrl,
    required String token,
  }) {
    return _requestJson(
      'GET',
      serverUrl,
      '/api/admin/system-status',
      token: token,
    );
  }

  void dispose() => _client.close();
}

AcademicRank parseAcademicRankWire(String? raw) {
  switch ((raw ?? '').trim().toLowerCase()) {
    case 'professor':
      return AcademicRank.professor;
    case 'postdoc':
      return AcademicRank.postdoc;
    case 'phd':
      return AcademicRank.phd;
    case 'mtech':
      return AcademicRank.mtech;
    case 'projectstudent':
      return AcademicRank.projectStudent;
    case 'intern':
      return AcademicRank.intern;
    default:
      return AcademicRank.other;
  }
}

AccountState parseAccountStatusWire(String? raw) =>
    AccountState.fromServerString(raw);
