import 'dart:convert';
import 'dart:ui' show Color;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart' show PlatformException;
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
/// - Fails closed on unknown statuses, missing ID tokens, or invalid endpoint URLs.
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

  static final RegExp _webAppUrlRegex = RegExp(
    r'^https://script\.google\.com/(?:a/[^/]+/)?macros/s/[A-Za-z0-9_-]+/exec$',
  );

  static const Set<String> _allowedRedirectHosts = {
    'script.google.com',
    'script.googleusercontent.com',
  };

  static const Set<String> _cancelCodes = {
    'sign_in_canceled',
    'sign_in_cancelled',
    'popup_closed',
    'popup_closed_by_user',
    'canceled',
    'cancelled',
  };

  final String scriptUrl;
  final String serverClientId;
  final String clientId;
  final GoogleSignIn? _injectedGoogleSignIn;
  final http.Client _client;
  bool _injectedInitialized = false;

  static bool _sharedInitialized = false;
  static Future<void>? _sharedInitFuture;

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

  /// True only when [scriptUrl] is a valid Google Apps Script HTTPS `/exec` URL.
  bool get isHttpsEndpointConfigured =>
      scriptUrl.isNotEmpty && _webAppUrlRegex.hasMatch(scriptUrl);

  bool get isConfigured {
    if (!isPlatformSupported || !isHttpsEndpointConfigured) return false;
    if (_injectedGoogleSignIn != null) return true;
    if (kIsWeb) {
      return _effectiveWebClientId.isNotEmpty;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return serverClientId.isNotEmpty;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return clientId.isNotEmpty;
    }
    return false;
  }

  String get _effectiveWebClientId =>
      clientId.isNotEmpty ? clientId : serverClientId;

  GoogleSignIn _getGoogleSignIn() {
    return _injectedGoogleSignIn ?? GoogleSignIn.instance;
  }

  /// Initializes the shared [GoogleSignIn.instance] singleton once for the
  /// current platform (safe to call from both auth and Drive backup services).
  static Future<void> initializeSharedGoogleSignIn({
    String? clientId,
    String? serverClientId,
  }) async {
    if (_sharedInitialized) return;
    final resolvedClientId = (clientId ?? defaultClientId).trim();
    final resolvedServerClientId =
        (serverClientId ?? defaultServerClientId).trim();
    final effectiveWebClientId = resolvedClientId.isNotEmpty
        ? resolvedClientId
        : resolvedServerClientId;

    await (_sharedInitFuture ??= _runInitialize(
      GoogleSignIn.instance,
      clientId: resolvedClientId,
      serverClientId: resolvedServerClientId,
      effectiveWebClientId: effectiveWebClientId,
    ).then((_) {
      _sharedInitialized = true;
    }).whenComplete(() {
      _sharedInitFuture = null;
    }));
  }

  static Future<void> _runInitialize(
    GoogleSignIn googleSignIn, {
    required String clientId,
    required String serverClientId,
    required String effectiveWebClientId,
  }) {
    if (kIsWeb) {
      return googleSignIn.initialize(
        clientId: effectiveWebClientId.isNotEmpty ? effectiveWebClientId : null,
      );
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      // On Android, google_sign_in matches the Android OAuth client by
      // package name + SHA-1 and requires `serverClientId` (the Web OAuth
      // client ID) to issue an ID token. Do NOT pass `clientId` on Android.
      return googleSignIn.initialize(
        serverClientId: serverClientId.isNotEmpty ? serverClientId : null,
      );
    }
    // iOS / macOS use the platform OAuth client ID and may optionally supply
    // `serverClientId` (Web client ID) for server audience consistency.
    return googleSignIn.initialize(
      clientId: clientId.isNotEmpty ? clientId : null,
      serverClientId: serverClientId.isNotEmpty ? serverClientId : null,
    );
  }

  Future<void> _ensureInitialized(GoogleSignIn googleSignIn) async {
    if (_injectedGoogleSignIn != null) {
      if (_injectedInitialized) return;
      await _runInitialize(
        googleSignIn,
        clientId: clientId,
        serverClientId: serverClientId,
        effectiveWebClientId: _effectiveWebClientId,
      );
      _injectedInitialized = true;
      return;
    }
    await initializeSharedGoogleSignIn(
      clientId: clientId,
      serverClientId: serverClientId,
    );
  }

  GoogleAuthFlowResult? _validatePlatformConfig() {
    if (!isPlatformSupported) {
      return const GoogleAuthFlowResult(
        status: GoogleAuthStatus.platformUnsupported,
        code: 'PLATFORM_UNSUPPORTED',
        message:
            'Google Sign-In is not natively supported on this desktop platform by google_sign_in. Use Android, iOS, macOS, or Web, or sign in with email/password.',
      );
    }

    if (scriptUrl.isEmpty) {
      return const GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'APPS_SCRIPT_URL_MISSING',
        message:
            'Google Apps Script endpoint is not configured. Rebuild with --dart-define=WTMG_APPS_SCRIPT_URL=https://script.google.com/macros/s/<DEPLOYMENT_ID>/exec.',
      );
    }

    if (!isHttpsEndpointConfigured) {
      return const GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'APPS_SCRIPT_URL_INVALID',
        message:
            'WTMG_APPS_SCRIPT_URL must be a deployed Google Apps Script HTTPS /exec URL (not /dev or HTTP).',
      );
    }

    if (_injectedGoogleSignIn != null) return null;

    if (kIsWeb && _effectiveWebClientId.isEmpty) {
      return const GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'WEB_CLIENT_ID_MISSING',
        message:
            'Missing Web OAuth Client ID for Flutter Web. Rebuild with --dart-define=WTMG_GOOGLE_CLIENT_ID=<WEB_CLIENT_ID>.apps.googleusercontent.com.',
      );
    }

    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        serverClientId.isEmpty) {
      return const GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'SERVER_CLIENT_ID_MISSING',
        message:
            'Missing Web OAuth Client ID for Android. Rebuild with --dart-define=WTMG_GOOGLE_SERVER_CLIENT_ID=<WEB_CLIENT_ID>.apps.googleusercontent.com.',
      );
    }

    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS) &&
        clientId.isEmpty) {
      return const GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'PLATFORM_CLIENT_ID_MISSING',
        message:
            'Missing iOS/macOS OAuth Client ID. Rebuild with --dart-define=WTMG_GOOGLE_CLIENT_ID=<IOS_OR_MACOS_CLIENT_ID>.apps.googleusercontent.com and configure the reversed URL scheme in Info.plist.',
      );
    }

    return null;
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
    final configError = _validatePlatformConfig();
    if (configError != null) return configError;

    final googleSignIn = _getGoogleSignIn();
    GoogleSignInAccount? account;
    bool usedSilent = false;

    try {
      await _ensureInitialized(googleSignIn);
      if (statusOnly || !interactive) {
        final lightweight = googleSignIn.attemptLightweightAuthentication();
        account = lightweight == null ? null : await lightweight;
        usedSilent = account != null;
      }
      if (account == null && interactive) {
        if (!googleSignIn.supportsAuthenticate()) {
          return const GoogleAuthFlowResult(
            status: GoogleAuthStatus.configurationError,
            code: 'INTERACTIVE_AUTH_UNSUPPORTED',
            message:
                'Interactive Google Sign-In is not supported via authenticate() on this platform. Use Android, iOS, macOS, or render a Google Identity Services button on Web.',
          );
        }
        account = await googleSignIn.authenticate(
          scopeHint: const ['openid', 'email', 'profile'],
        );
        usedSilent = false;
      }
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const GoogleAuthFlowResult(
          status: GoogleAuthStatus.cancelled,
          code: 'USER_CANCELLED',
          message: 'Google sign-in was cancelled.',
        );
      }
      final detail = (e.description ?? '').trim();
      return GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'GOOGLE_SIGN_IN_FAILED',
        message:
            'Google Sign-In failed (${e.code.name}${detail.isNotEmpty ? ': $detail' : ''}). Check your OAuth client ID, Android SHA-1 fingerprint, Web authorized origins, or iOS/macOS URL scheme.',
      );
    } on PlatformException catch (e) {
      final normalizedCode = e.code.trim().toLowerCase();
      if (_cancelCodes.contains(normalizedCode)) {
        return const GoogleAuthFlowResult(
          status: GoogleAuthStatus.cancelled,
          code: 'USER_CANCELLED',
          message: 'Google sign-in was cancelled.',
        );
      }
      return GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'GOOGLE_SIGN_IN_FAILED',
        message:
            'Google Sign-In failed (${e.code}). Check your OAuth client ID, Android SHA-1 fingerprint, Web authorized origins, or iOS/macOS URL scheme.',
      );
    } on Exception catch (e) {
      return GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'GOOGLE_SIGN_IN_FAILED',
        message:
            'Google Sign-In failed. Check your OAuth configuration and try again. Details: $e',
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

    final tokenResult = _readIdToken(account);
    if (tokenResult.error != null) return tokenResult.error!;

    var backendResult = await submitIdToken(
      idToken: tokenResult.idToken,
      requestedRole: requestedRole,
      mobileNumber: mobileNumber,
      note: note,
      statusOnly: statusOnly,
    );

    // If a cached silent token expired on status refresh, re-prompt interactively once.
    if (usedSilent &&
        interactive &&
        backendResult.code == 'TOKEN_EXPIRED') {
      try {
        await googleSignIn.signOut();
        if (!googleSignIn.supportsAuthenticate()) {
          return const GoogleAuthFlowResult(
            status: GoogleAuthStatus.configurationError,
            code: 'INTERACTIVE_AUTH_UNSUPPORTED',
            message:
                'Interactive Google Sign-In is not supported via authenticate() on this platform.',
          );
        }
        final freshAccount = await googleSignIn.authenticate(
          scopeHint: const ['openid', 'email', 'profile'],
        );
        final freshToken = _readIdToken(freshAccount);
        if (freshToken.error != null) return freshToken.error!;
        backendResult = await submitIdToken(
          idToken: freshToken.idToken,
          requestedRole: requestedRole,
          mobileNumber: mobileNumber,
          note: note,
          statusOnly: statusOnly,
        );
      } on GoogleSignInException catch (e) {
        if (e.code == GoogleSignInExceptionCode.canceled) {
          return const GoogleAuthFlowResult(
            status: GoogleAuthStatus.cancelled,
            code: 'USER_CANCELLED',
            message: 'Google sign-in was cancelled.',
          );
        }
        return GoogleAuthFlowResult(
          status: GoogleAuthStatus.configurationError,
          code: 'GOOGLE_SIGN_IN_FAILED',
          message:
              'Unable to refresh your Google sign-in token (${e.code.name}).',
        );
      } on PlatformException catch (e) {
        if (_cancelCodes.contains(e.code.trim().toLowerCase())) {
          return const GoogleAuthFlowResult(
            status: GoogleAuthStatus.cancelled,
            code: 'USER_CANCELLED',
            message: 'Google sign-in was cancelled.',
          );
        }
        return GoogleAuthFlowResult(
          status: GoogleAuthStatus.configurationError,
          code: 'GOOGLE_SIGN_IN_FAILED',
          message: 'Unable to refresh your Google sign-in token (${e.code}).',
        );
      } on Exception catch (e) {
        return GoogleAuthFlowResult(
          status: GoogleAuthStatus.error,
          code: 'AUTH_TOKEN_ERROR',
          message: 'Unable to refresh your Google sign-in token: $e',
        );
      }
    }

    return backendResult;
  }

  ({String idToken, GoogleAuthFlowResult? error}) _readIdToken(
    GoogleSignInAccount account,
  ) {
    final GoogleSignInAuthentication auth;
    try {
      auth = account.authentication;
    } on Exception catch (e) {
      return (
        idToken: '',
        error: GoogleAuthFlowResult(
          status: GoogleAuthStatus.error,
          code: 'AUTH_TOKEN_ERROR',
          message: 'Unable to retrieve Google authentication tokens: $e',
        ),
      );
    }

    final idToken = (auth.idToken ?? '').trim();
    if (idToken.isEmpty) {
      return (
        idToken: '',
        error: GoogleAuthFlowResult(
          status: GoogleAuthStatus.configurationError,
          code: 'ID_TOKEN_MISSING',
          message: kIsWeb
              ? 'Google did not return an ID token on Web. Use Android/iOS or a Google Identity Services button that emits an ID token.'
              : 'Google did not return an ID token. Verify WTMG_GOOGLE_SERVER_CLIENT_ID (Android Web Client ID) and your OAuth client configuration.',
        ),
      );
    }

    return (idToken: idToken, error: null);
  }

  /// Sends a Google ID token directly to the Apps Script HTTPS endpoint.
  /// Matches the `apps-script/Code.gs` contract (`googleAuth` / `checkStatus`).
  Future<GoogleAuthFlowResult> submitIdToken({
    required String idToken,
    AcademicRank? requestedRole,
    String mobileNumber = '',
    String note = '',
    bool statusOnly = false,
  }) async {
    if (scriptUrl.isEmpty) {
      return const GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'APPS_SCRIPT_URL_MISSING',
        message: 'Apps Script HTTPS URL is not configured.',
      );
    }
    if (!isHttpsEndpointConfigured) {
      return const GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'APPS_SCRIPT_URL_INVALID',
        message:
            'WTMG_APPS_SCRIPT_URL must be a deployed Google Apps Script HTTPS /exec URL.',
      );
    }

    final trimmedToken = idToken.trim();
    if (trimmedToken.isEmpty) {
      return const GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'ID_TOKEN_MISSING',
        message: 'A valid Google ID token is required.',
      );
    }

    final payload = <String, dynamic>{
      'action': statusOnly ? 'checkStatus' : 'googleAuth',
      'idToken': trimmedToken,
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
    } on FormatException catch (e) {
      return GoogleAuthFlowResult(
        status: GoogleAuthStatus.configurationError,
        code: 'UNSAFE_REDIRECT',
        message: 'Blocked unexpected redirect from approval service: ${e.message}',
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
      if (code == 'ROLE_REQUIRED' || code == 'NOT_REGISTERED') {
        return GoogleAuthFlowResult(
          status: GoogleAuthStatus.roleRequired,
          code: code,
          email: email,
          displayName: displayName,
          message: message.isNotEmpty
              ? message
              : 'Select your academic role to submit your first signup request.',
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
      if (email.isEmpty) {
        return const GoogleAuthFlowResult(
          status: GoogleAuthStatus.error,
          code: 'INVALID_RESPONSE',
          message:
              'Approval response did not include a verified email address.',
        );
      }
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
            : 'No signup request exists for this Google account yet. Select your role to submit a request.',
      );
    }

    if (backendStatus == 'PENDING') {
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

    // Fail closed on missing or unrecognized backend statuses.
    return GoogleAuthFlowResult(
      status: GoogleAuthStatus.error,
      code: 'UNKNOWN_STATUS',
      message: message.isNotEmpty
          ? message
          : 'Approval service returned an unrecognized status ("$backendStatus").',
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
        throw const FormatException('Redirect host is not an allowlisted Google HTTPS host.');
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
