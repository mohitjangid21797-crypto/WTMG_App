import 'dart:convert';
import 'dart:ui' show Color;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import '../models/academic_rank.dart';
import '../models/account_status.dart';
import '../models/app_user.dart';

/// Outcome statuses returned by the Google OAuth + Apps Script auth flow.
enum GoogleAuthStatus {
  approved,
  pending,
  rejected,
  roleRequired,
  cancelled,
  configurationError,
  networkError,
  platformUnsupported,
  error,
}

/// Typed result from [AppsScriptAuthService].
class GoogleAuthFlowResult {
  const GoogleAuthFlowResult({
    required this.status,
    required this.message,
    this.user,
    this.requestId = '',
    this.email = '',
    this.displayName = '',
    this.requestedRole,
    this.approvedRole,
    this.mobileNumber = '',
    this.assignedApproverLabel = '',
    this.approvalEmailSent = false,
    this.approvalEmailStatus = '',
    this.approvalEmailError,
    this.decisionNote = '',
    this.isNewRequest = false,
    this.code = '',
  });

  final GoogleAuthStatus status;
  final String message;
  final AppUser? user;
  final String requestId;
  final String email;
  final String displayName;
  final AcademicRank? requestedRole;
  final AcademicRank? approvedRole;
  final String mobileNumber;
  final String assignedApproverLabel;
  final bool approvalEmailSent;
  final String approvalEmailStatus;
  final String? approvalEmailError;
  final String decisionNote;
  final bool isNewRequest;
  final String code;

  bool get isApproved => status == GoogleAuthStatus.approved;
  bool get isPending => status == GoogleAuthStatus.pending;
  bool get isRejected => status == GoogleAuthStatus.rejected;
}

/// Free-tier Google OAuth + Google Apps Script + Google Sheets auth client.
///
/// Security invariants:
/// - All configuration comes from `--dart-define` (no hardcoded private URLs or secrets).
/// - Sends ONLY the Google ID token (never passwords or client-trusted status/approver fields).
/// - Only treats an account as approved when Apps Script explicitly returns `status: "APPROVED"`.
/// - Follows Apps Script 301/302/303 echo redirects only on allowlisted Google HTTPS hosts.
class AppsScriptAuthService {
  AppsScriptAuthService({
    String? scriptUrl,
    String? serverClientId,
    String? clientId,
    GoogleSignIn? googleSignIn,
    http.Client? httpClient,
  })  : scriptUrl = (scriptUrl ?? defaultScriptUrl)
            .trim()
            .replaceAll(RegExp(r'/+$'), ''),
        serverClientId = (serverClientId ?? defaultServerClientId).trim(),
        clientId = (clientId ?? defaultClientId).trim(),
        _injectedGoogleSignIn = googleSignIn,
        _client = httpClient ?? http.Client();

  static const String defaultScriptUrl =
      String.fromEnvironment('WTMG_APPS_SCRIPT_URL');
  static const String defaultServerClientId =
      String.fromEnvironment('WTMG_GOOGLE_SERVER_CLIENT_ID');
  static const String defaultClientId =
      String.fromEnvironment('WTMG_GOOGLE_CLIENT_ID');

  static const Set<String> _allowedRedirectHosts = {
    'script.google.com',
    'script.googleusercontent.com',
  };

  final String scriptUrl;
  final String serverClientId;
  final String clientId;
  final GoogleSignIn? _injectedGoogleSignIn;
  final http.Client _client;
  GoogleSignIn? _googleSignInInstance;

  bool get isPlatformSupported {
    if (kIsWeb) return true;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return true;
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return false;
    }
  }

  bool get isHttpsEndpointConfigured {
    final uri = Uri.tryParse(scriptUrl);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        scriptUrl.isNotEmpty;
  }

  bool get isConfigured => isHttpsEndpointConfigured;

  GoogleSignIn _getGoogleSignIn() {
    if (_injectedGoogleSignIn != null) return _injectedGoogleSignIn!;
    _googleSignInInstance ??= GoogleSignIn(
      scopes: const ['openid', 'email', 'profile'],
      clientId: clientId.isNotEmpty ? clientId : null,
      serverClientId: (!kIsWeb &&
              defaultTargetPlatform == TargetPlatform.android &&
              serverClientId.isNotEmpty)
          ? serverClientId
          : null,
    );
    return _googleSignInInstance!;
  }

  /// Signs in with Google (interactive or silent), sends the verified Google ID
  /// token to the Apps Script HTTPS endpoint, and returns the authoritative
  /// Sheet approval state.
  Future<GoogleAuthFlowResult> signInAndVerify({
    AcademicRank? requestedRole,
    String mobileNumber = '',
    String note = '',
    bool interactive = true,
    bool statusOnly = false,
  }) async {
    if (!isPlatformSupported) {
      return const GoogleAuthFlowResult(
        status: GoogleAuthStatus.platformUnsupported,
        code: 'PLATFORM_UNSUPPORTED',
        message:
            'Google Sign-In is not natively supported on this desktop platform by google_sign_in 6.x. Use Android, iOS, or Web, or sign in with email/password.',
      );
    }

    if (!isHttpsEndpointConfigured) {
      return const GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'APPS_SCRIPT_URL_MISSING',
        message:
            'Google Apps Script endpoint is not configured. Rebuild with --dart-define=WTMG_APPS_SCRIPT_URL=https://script.google.com/macros/s/<ID>/exec.',
      );
    }

    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        serverClientId.isEmpty &&
        _injectedGoogleSignIn == null) {
      return const GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'SERVER_CLIENT_ID_MISSING',
        message:
            'Missing Web OAuth Client ID for Android. Rebuild with --dart-define=WTMG_GOOGLE_SERVER_CLIENT_ID=<WEB_CLIENT_ID>.apps.googleusercontent.com.',
      );
    }

    final googleSignIn = _getGoogleSignIn();
    GoogleSignInAccount? account;
    try {
      account = await googleSignIn.signInSilently();
      if (account == null && interactive) {
        account = await googleSignIn.signIn();
      }
    } on Exception catch (e) {
      return GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'GOOGLE_SIGN_IN_FAILED',
        message:
            'Google Sign-In failed. Check your OAuth client ID, SHA-1 fingerprint (Android), or URL scheme (iOS). Details: $e',
      );
    }

    if (account == null) {
      return GoogleAuthFlowResult(
        status: GoogleAuthStatus.cancelled,
        code: 'USER_CANCELLED',
        message: interactive
            ? 'Google sign-in was cancelled.'
            : 'No active Google session found. Tap Continue with Google to sign in.',
      );
    }

    final GoogleSignInAuthentication auth;
    try {
      auth = await account.authentication;
    } on Exception catch (e) {
      return GoogleAuthFlowResult(
        status: GoogleAuthStatus.error,
        code: 'AUTH_TOKEN_ERROR',
        message: 'Unable to retrieve Google authentication tokens: $e',
      );
    }

    final idToken = (auth.idToken ?? '').trim();
    if (idToken.isEmpty) {
      return const GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'ID_TOKEN_MISSING',
        message:
            'Google did not return an ID token. Verify WTMG_GOOGLE_SERVER_CLIENT_ID (Android) or Web/iOS OAuth client configuration.',
      );
    }

    return submitIdToken(
      idToken: idToken,
      requestedRole: requestedRole,
      mobileNumber: mobileNumber,
      note: note,
      statusOnly: statusOnly,
    );
  }

  /// Sends a Google ID token directly to the Apps Script HTTPS endpoint.
  /// Exposed for unit testing without launching native Google UI.
  Future<GoogleAuthFlowResult> submitIdToken({
    required String idToken,
    AcademicRank? requestedRole,
    String mobileNumber = '',
    String note = '',
    bool statusOnly = false,
  }) async {
    if (!isHttpsEndpointConfigured) {
      return const GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'APPS_SCRIPT_URL_MISSING',
        message: 'Apps Script HTTPS URL is not configured.',
      );
    }

    final payload = <String, dynamic>{
      'action': statusOnly ? 'checkStatus' : 'googleAuth',
      'idToken': idToken,
      if (!statusOnly && requestedRole != null)
        'requestedRole': requestedRole.name,
      if (!statusOnly && mobileNumber.trim().isNotEmpty)
        'mobileNumber': mobileNumber.trim(),
      if (!statusOnly && note.trim().isNotEmpty) 'note': note.trim(),
    };

    late http.Response res;
    try {
      res = await _postFollowingSafeRedirect(
        Uri.parse(scriptUrl),
        jsonEncode(payload),
      );
    } on Exception catch (e) {
      return GoogleAuthFlowResult(
        status: GoogleAuthStatus.networkError,
        code: 'NETWORK_ERROR',
        message: 'Unable to reach Google Apps Script backend: $e',
      );
    }

    if (res.statusCode < 200 || res.statusCode >= 300) {
      return GoogleAuthFlowResult(
        status: GoogleAuthStatus.error,
        code: 'HTTP_${res.statusCode}',
        message:
            'Approval service returned HTTP ${res.statusCode}. Check Apps Script deployment access ("Anyone").',
      );
    }

    final Map<String, dynamic> decoded;
    try {
      final raw = jsonDecode(res.body);
      if (raw is! Map<String, dynamic>) {
        throw const FormatException('Expected JSON object');
      }
      decoded = raw;
    } on FormatException {
      return const GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'INVALID_RESPONSE',
        message:
            'Received an unexpected non-JSON response from Apps Script. Verify the /exec URL and deployment settings ("Execute as: Me", "Who has access: Anyone").',
      );
    }

    final ok = decoded['ok'] == true;
    final code = (decoded['code'] as String? ?? '').trim();
    final message = (decoded['message'] as String? ?? '').trim();
    final email = (decoded['email'] as String? ?? '').trim().toLowerCase();
    final displayName = (decoded['displayName'] as String? ?? '').trim();
    final requestId = (decoded['requestId'] as String? ?? '').trim();
    final mobile = (decoded['mobileNumber'] as String? ?? '').trim();
    final approverLabel =
        (decoded['assignedApproverLabel'] as String? ?? '').trim();
    final approvalEmailSent = decoded['approvalEmailSent'] == true;
    final approvalEmailStatus =
        (decoded['approvalEmailStatus'] as String? ?? '').trim();
    final approvalEmailError = decoded['approvalEmailError'] as String?;
    final decisionNote = (decoded['decisionNote'] as String? ?? '').trim();
    final isNewRequest = decoded['isNewRequest'] == true;
    final requestedRank = _parseRank(decoded['requestedRole'] as String?);
    final approvedRank = _parseRank(decoded['approvedRole'] as String?);

    if (!ok) {
      if (code == 'ROLE_REQUIRED') {
        return GoogleAuthFlowResult(
          status: GoogleAuthStatus.roleRequired,
          code: code,
          email: email,
          displayName: displayName,
          message: message.isNotEmpty
              ? message
              : 'Select your role to submit your first signup request.',
        );
      }
      if (code == 'CONFIG_ERROR') {
        return GoogleAuthFlowResult(
          status: GoogleAuthStatus.configurationError,
          code: code,
          message: message.isNotEmpty
              ? message
              : 'Apps Script Script Properties are not configured.',
        );
      }
      return GoogleAuthFlowResult(
        status: GoogleAuthStatus.error,
        code: code.isNotEmpty ? code : 'BACKEND_ERROR',
        message: message.isNotEmpty
            ? message
            : 'Unable to complete Google sign-in verification.',
      );
    }

    final backendStatus =
        (decoded['status'] as String? ?? '').trim().toUpperCase();
    if (backendStatus == 'APPROVED') {
      final effectiveRank = approvedRank ?? requestedRank ?? AcademicRank.other;
      final user = AppUser(
        id: requestId.isNotEmpty ? requestId : 'usr-google-$email',
        displayName: displayName.isNotEmpty ? displayName : email,
        emailPlaceholder: email,
        academicRank: effectiveRank,
        requestedAcademicRank: requestedRank ?? effectiveRank,
        adminRoles: const [],
        avatarColor: const Color(0xFF0A6670),
        supervisorIds: const [],
        mobileNumber: mobile,
        accountStatus: AccountState.approved,
        approvalStatus: ApprovalDecisionStatus.approved,
        emailVerified: true,
        isOwner: false,
        isDeveloper: false,
        isCategoryAdmin: false,
      );
      return GoogleAuthFlowResult(
        status: GoogleAuthStatus.approved,
        code: 'APPROVED',
        user: user,
        requestId: requestId,
        email: email,
        displayName: user.displayName,
        requestedRole: requestedRank,
        approvedRole: effectiveRank,
        mobileNumber: mobile,
        assignedApproverLabel: approverLabel,
        approvalEmailSent: approvalEmailSent,
        approvalEmailStatus: approvalEmailStatus,
        approvalEmailError: approvalEmailError,
        decisionNote: decisionNote,
        isNewRequest: isNewRequest,
        message: message.isNotEmpty
            ? message
            : 'Your WTMG account is approved.',
      );
    }

    if (backendStatus == 'REJECTED') {
      return GoogleAuthFlowResult(
        status: GoogleAuthStatus.rejected,
        code: 'REJECTED',
        requestId: requestId,
        email: email,
        displayName: displayName,
        requestedRole: requestedRank,
        mobileNumber: mobile,
        assignedApproverLabel: approverLabel,
        decisionNote: decisionNote,
        message: message.isNotEmpty
            ? message
            : 'Your signup request was rejected by an administrator.',
      );
    }

    if (backendStatus == 'UNREGISTERED') {
      return GoogleAuthFlowResult(
        status: GoogleAuthStatus.roleRequired,
        code: 'NOT_REGISTERED',
        email: email,
        displayName: displayName,
        message: message.isNotEmpty
            ? message
            : 'Select your role to submit your signup request.',
      );
    }

    return GoogleAuthFlowResult(
      status: GoogleAuthStatus.pending,
      code: 'PENDING',
      requestId: requestId,
      email: email,
      displayName: displayName,
      requestedRole: requestedRank,
      mobileNumber: mobile,
      assignedApproverLabel: approverLabel,
      approvalEmailSent: approvalEmailSent,
      approvalEmailStatus: approvalEmailStatus,
      approvalEmailError: approvalEmailError,
      isNewRequest: isNewRequest,
      message: message.isNotEmpty
          ? message
          : 'Your signup request is pending administrator approval.',
    );
  }

  Future<http.Response> _postFollowingSafeRedirect(
    Uri url,
    String jsonBody,
  ) async {
    // Use `text/plain` so Flutter Web avoids CORS OPTIONS preflight (Apps Script has no doOptions).
    final request = http.Request('POST', url)
      ..followRedirects = false
      ..headers['Content-Type'] = 'text/plain; charset=utf-8'
      ..headers['Accept'] = 'application/json'
      ..body = jsonBody;

    final streamed =
        await _client.send(request).timeout(const Duration(seconds: 25));
    var res = await http.Response.fromStream(streamed);

    if (res.statusCode == 301 || res.statusCode == 302 || res.statusCode == 303) {
      final location = res.headers['location'] ?? '';
      final redirectUri = Uri.tryParse(location);
      if (redirectUri == null ||
          redirectUri.scheme != 'https' ||
          !_allowedRedirectHosts.contains(redirectUri.host)) {
        throw const FormatException('Blocked unsafe redirect from Apps Script.');
      }
      res = await _client
          .get(redirectUri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 25));
    }

    return res;
  }

  Future<void> signOut() async {
    try {
      await _getGoogleSignIn().signOut();
    } catch (_) {
      // Ignore sign-out errors if no active Google session exists.
    }
  }

  static AcademicRank? _parseRank(String? raw) {
    final cleaned = (raw ?? '').trim().toLowerCase();
    if (cleaned.isEmpty) return null;
    if (cleaned == 'project_student') return AcademicRank.projectStudent;
    for (final rank in AcademicRank.values) {
      if (rank.name.toLowerCase() == cleaned) return rank;
    }
    return AcademicRank.other;
  }
}
