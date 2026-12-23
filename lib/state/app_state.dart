import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../core/storage/session_storage.dart';
import '../data/demo/demo_data.dart';
import '../data/models/academic_rank.dart';
import '../data/models/account_status.dart';
import '../data/models/admin_role.dart';
import '../data/models/app_user.dart';
import '../data/models/category.dart';
import '../data/models/project.dart';
import '../data/models/task.dart';
import '../data/models/task_comment.dart';
import '../data/models/task_priority.dart';
import '../data/models/task_status.dart';
import '../data/models/work_list.dart';
import '../data/services/apps_script_auth_service.dart';
import '../data/services/google_drive_backup_service.dart';
import '../data/services/wtmg_api_client.dart';
import 'demo_user_state.dart';
import 'list_state.dart';
import 'notification_state.dart';
import 'task_state.dart';

class AppState extends ChangeNotifier {
  AppState({
    SessionStorage? sessionStorage,
    WtmgApiClient? apiClient,
    AppsScriptAuthService? appsScriptAuthService,
  })  : _storage = sessionStorage ?? PlatformSessionStorage(),
        _api = apiClient ?? WtmgApiClient(),
        _appsScriptAuth = appsScriptAuthService ?? AppsScriptAuthService() {
    userState.addListener(_relay);
    taskState.addListener(_relay);
    listState.addListener(_relay);
    notificationState.addListener(_relay);
  }

  static const String localModeServerMarker = '__wtmg_local_workspace__';
  static const String defaultServerUrl =
      String.fromEnvironment('WTMG_SERVER_URL');

  final SessionStorage _storage;
  final WtmgApiClient _api;
  final AppsScriptAuthService _appsScriptAuth;

  final DemoUserState userState = DemoUserState();
  final TaskState taskState = TaskState();
  final ListState listState = ListState();
  final NotificationState notificationState = NotificationState();

  ThemeMode _themeMode = ThemeMode.light;
  String _serverUrl = '';
  String? _sessionToken;
  AccountState _accountState = AccountState.signedOut;
  bool _isBootstrapping = false;
  bool _isSyncing = false;
  bool _isLocalWorkspaceMode = false;
  bool _isDemoMode = false;
  bool _isGoogleAppsScriptMode = false;
  bool _isGoogleAppsScriptPending = false;
  bool _lastAuthWasGoogleAppsScript = false;
  String _pendingRequestId = '';
  String _savedServerUrlBeforeDemo = '';
  String? _statusMessage;
  String? _pendingEmail;
  String? _pendingMobileNumber;
  AcademicRank? _pendingRequestedRank;
  String _pendingApproverLabel = '';
  bool _pendingApproverConfigured = false;
  bool _pendingMailConfigured = false;
  bool _pendingVerificationEmailSent = false;
  String? _pendingVerificationEmailReason;
  bool _pendingApprovalEmailSent = false;
  String _pendingApprovalEmailStatus = '';
  String? _pendingApprovalEmailReason;
  DateTime? _lastSyncedAt;
  List<DemoAppRelease> _releases = List<DemoAppRelease>.from(DemoData.releases);
  List<Map<String, dynamic>> _auditLogs = const [];
  Map<String, dynamic> _systemStatus = const {};

  ThemeMode get themeMode => _themeMode;
  String get serverUrl => _serverUrl;
  String get placeholderServerUrl => _serverUrl;
  String? get sessionToken => _sessionToken;
  AccountState get accountState => _accountState;
  bool get isBootstrapping => _isBootstrapping;
  bool get isSyncing => _isSyncing;
  bool get isLocalWorkspaceMode => _isLocalWorkspaceMode;
  bool get isDemoMode => _isDemoMode;
  bool get isGoogleAppsScriptMode => _isGoogleAppsScriptMode;
  bool get isGoogleAppsScriptPending => _isGoogleAppsScriptPending;
  bool get isAppsScriptConfigured => _appsScriptAuth.isConfigured;
  String get appsScriptUrl => _appsScriptAuth.scriptUrl;
  String get pendingRequestId => _pendingRequestId;
  bool get isServerConfigured =>
      !_isDemoMode &&
      !_isGoogleAppsScriptMode &&
      _serverUrl.trim().isNotEmpty &&
      _serverUrl != localModeServerMarker;
  bool get hasEmailPasswordServerConfigured {
    final active = _serverUrl.trim();
    if (active.isNotEmpty && active != localModeServerMarker) return true;
    final builtIn = defaultServerUrl.trim();
    return builtIn.isNotEmpty && builtIn != localModeServerMarker;
  }
  bool get hasWorkspaceConfigured =>
      isServerConfigured ||
      _isGoogleAppsScriptMode ||
      _isLocalWorkspaceMode ||
      _isDemoMode;
  String get workspaceAccountEmail {
    final configured = userState.groupDetails.workspaceEmail.trim();
    if (configured.isNotEmpty) return configured;
    final current = userState.currentUserOrNull?.emailPlaceholder.trim() ?? '';
    if (current.isNotEmpty) return current;
    return (_pendingEmail ?? '').trim();
  }
  bool get isOfflineCached => _accountState == AccountState.offlineCached;
  String? get statusMessage => _statusMessage;
  String? get pendingEmail => _pendingEmail;
  String? get pendingMobileNumber => _pendingMobileNumber;
  AcademicRank? get pendingRequestedRank => _pendingRequestedRank;
  String get pendingApproverLabel => _pendingApproverLabel;
  bool get pendingApproverConfigured => _pendingApproverConfigured;
  bool get pendingMailConfigured => _pendingMailConfigured;
  bool get pendingVerificationEmailSent => _pendingVerificationEmailSent;
  String? get pendingVerificationEmailReason => _pendingVerificationEmailReason;
  bool get pendingApprovalEmailSent => _pendingApprovalEmailSent;
  String get pendingApprovalEmailStatus => _pendingApprovalEmailStatus;
  String? get pendingApprovalEmailReason => _pendingApprovalEmailReason;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  List<DemoAppRelease> get releases => List<DemoAppRelease>.unmodifiable(_releases);
  List<Map<String, dynamic>> get auditLogs =>
      List<Map<String, dynamic>>.unmodifiable(_auditLogs);
  Map<String, dynamic> get systemStatus => Map<String, dynamic>.unmodifiable(_systemStatus);

  bool get isWorkspaceUnlocked =>
      userState.hasUsers &&
      (_isDemoMode ||
          _accountState == AccountState.approved ||
          _accountState == AccountState.offlineCached);

  /// Only server-verified accounts with an authorized admin role (Owner,
  /// Developer, or server-derived PhD Category Admin) may access Group Admin.
  bool get canAccessGroupAdmin {
    if (_isDemoMode ||
        !isWorkspaceUnlocked ||
        _isLocalWorkspaceMode ||
        !isServerConfigured) {
      return false;
    }
    return userState.currentUser.hasAnyAdminRole;
  }

  bool get canManageCategories {
    if (!isWorkspaceUnlocked || _isDemoMode) return false;
    if (_isLocalWorkspaceMode) return true;
    return userState.currentUser.hasAdminRole(AdminRole.categoryAdmin);
  }

  bool get canManageUsersOrApprovals =>
      canAccessGroupAdmin &&
      (userState.currentUser.isOwner || userState.currentUser.isDeveloper);

  bool get canEditGroupPolicy =>
      canAccessGroupAdmin && userState.currentUser.isOwner;

  bool get canViewSystemStatus =>
      canAccessGroupAdmin && userState.currentUser.isDeveloper;

  void _relay() => notifyListeners();

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void clearStatusMessage() {
    if (_statusMessage == null) return;
    _statusMessage = null;
    notifyListeners();
  }

  /// Restores persisted workspace URL and secure session token on startup,
  /// validates with `/api/auth/me`, and falls back to cached permitted offline
  /// mode only when a valid cached session exists and the server is unreachable.
  Future<void> bootstrapSession() async {
    if (_isBootstrapping) return;
    _isBootstrapping = true;
    notifyListeners();

    try {
      final savedUrl = await _storage.readServerUrl();
      final savedToken = await _storage.readSessionToken();
      final cachedJson = await _storage.readCachedWorkspaceJson();

      if (savedUrl == localModeServerMarker) {
        if (cachedJson != null && cachedJson.isNotEmpty) {
          final restored = importWorkspaceJson(cachedJson);
          if (restored && userState.hasUsers) {
            _isLocalWorkspaceMode = true;
            _serverUrl = '';
            _sessionToken = null;
            _accountState = AccountState.approved;
            _statusMessage = null;
            return;
          }
        }
        _isLocalWorkspaceMode = false;
        _serverUrl = '';
        _accountState = AccountState.signedOut;
        return;
      }

      if (savedUrl != null && savedUrl.trim().isNotEmpty) {
        _serverUrl = savedUrl.trim();
        _isLocalWorkspaceMode = false;
      } else if (defaultServerUrl.trim().isNotEmpty) {
        _serverUrl = defaultServerUrl.trim().replaceAll(RegExp(r'/+$'), '');
        _isLocalWorkspaceMode = false;
      } else {
        _serverUrl = '';
        _accountState = AccountState.signedOut;
        return;
      }

      if (savedToken == null || savedToken.trim().isEmpty) {
        _sessionToken = null;
        _accountState = AccountState.signedOut;
        return;
      }

      _sessionToken = savedToken.trim();
      await _validateAndHydrateSession(cachedJson: cachedJson);
    } finally {
      _isBootstrapping = false;
      notifyListeners();
    }
  }

  Future<void> _validateAndHydrateSession({String? cachedJson}) async {
    if (!isServerConfigured || _sessionToken == null) {
      _accountState = AccountState.signedOut;
      return;
    }

    try {
      final me = await _api.fetchMe(
        serverUrl: _serverUrl,
        token: _sessionToken!,
      );
      _applyGroupDetailsMap(me.groupDetails);
      userState.applyServerUserSession(
        currentUser: me.user,
        groupDetails: _groupDetailsFromMap(me.groupDetails),
      );
      _accountState = AccountState.approved;
      _statusMessage = null;
      _pendingEmail = me.user.emailPlaceholder;
      _lastSyncedAt = DateTime.now();

      await refreshWorkspaceSync(silent: true);
      await _persistWorkspaceCache();
    } on WtmgApiException catch (e) {
      if (e.isNetworkError) {
        final jsonToLoad = cachedJson ?? await _storage.readCachedWorkspaceJson();
        if (jsonToLoad != null &&
            jsonToLoad.isNotEmpty &&
            importWorkspaceJson(jsonToLoad) &&
            userState.hasUsers) {
          final offlineUser = userState.currentUser.copyWith(
            accountStatus: AccountState.offlineCached,
          );
          userState.applyServerUserSession(currentUser: offlineUser);
          _accountState = AccountState.offlineCached;
          _statusMessage =
              'Server is temporarily unreachable. Showing your cached workspace.';
          return;
        }
        _accountState = AccountState.signedOut;
        _statusMessage =
            'Unable to reach workspace server and no offline cache is saved.';
        return;
      }

      await _handleAuthRejection(e);
    }
  }

  Future<void> _handleAuthRejection(WtmgApiException e) async {
    final code = e.code.toUpperCase();
    await _storage.clearSessionAndCache(clearServerUrl: false);
    _sessionToken = null;
    userState.clearSessionUsers();
    taskState.replaceState(tasks: const [], comments: const []);
    listState.replaceState(lists: const [], categories: const [], projects: const []);
    _auditLogs = const [];
    _systemStatus = const {};

    if (code == 'EMAIL_UNVERIFIED') {
      _accountState = AccountState.emailUnverified;
      _pendingEmail = e.user?.emailPlaceholder ?? _pendingEmail;
      _pendingRequestedRank =
          e.user?.requestedAcademicRank ?? _pendingRequestedRank;
    } else if (code == 'APPROVAL_PENDING') {
      _accountState = AccountState.approvalPending;
      _pendingEmail = e.user?.emailPlaceholder ?? _pendingEmail;
      _pendingRequestedRank =
          e.user?.requestedAcademicRank ?? _pendingRequestedRank;
    } else if (code == 'ACCOUNT_REJECTED') {
      _accountState = AccountState.rejected;
      _pendingEmail = e.user?.emailPlaceholder ?? _pendingEmail;
    } else if (code == 'ACCOUNT_DEACTIVATED') {
      _accountState = AccountState.deactivated;
      _pendingEmail = e.user?.emailPlaceholder ?? _pendingEmail;
    } else {
      _accountState = AccountState.sessionExpired;
    }
    _statusMessage = e.message;
  }

  Future<void> saveServerEndpoint(String rawUrl) async {
    final cleaned = rawUrl.trim().replaceAll(RegExp(r'/+$'), '');
    _serverUrl = cleaned;
    _isLocalWorkspaceMode = false;
    _isDemoMode = false;
    _savedServerUrlBeforeDemo = '';
    await _storage.writeServerUrl(cleaned);
    notifyListeners();
  }

  Future<void> connectToServer(String rawUrl) async {
    final cleaned = rawUrl.trim().replaceAll(RegExp(r'/+$'), '');
    _serverUrl = cleaned;
    _isLocalWorkspaceMode = false;
    _isDemoMode = false;
    _savedServerUrlBeforeDemo = '';
    _statusMessage = null;
    if (_sessionToken == null) {
      _accountState = AccountState.signedOut;
    }
    await _storage.writeServerUrl(cleaned);
    notifyListeners();
  }

  /// Enters a purely local, in-memory demo dashboard session without contacting
  /// any workspace server, persisting fake credentials, or granting admin access.
  void enterDemoDashboard({
    String? displayName,
    String? email,
    AcademicRank? academicRank,
  }) {
    if (!_isDemoMode) {
      _savedServerUrlBeforeDemo = _serverUrl;
    }
    _isDemoMode = true;
    _isLocalWorkspaceMode = true;
    _isGoogleAppsScriptMode = false;
    _isGoogleAppsScriptPending = false;
    _serverUrl = '';
    _sessionToken = null;
    _accountState = AccountState.signedOut;
    _statusMessage = null;
    _auditLogs = const [];
    _systemStatus = const {};

    userState.initializeDemoUser(
      displayName: displayName,
      email: email,
      academicRank: academicRank,
    );
    taskState.replaceState(tasks: const [], comments: const []);
    listState.replaceState(
      lists: const [],
      categories: const [],
      projects: const [],
    );
    notificationState.reset();
    notifyListeners();
  }

  /// Exits local demo mode, clears in-memory demo data, restores any prior
  /// configured server URL, and returns to the login screen.
  void exitDemoMode() {
    if (!_isDemoMode) return;
    _serverUrl = _savedServerUrlBeforeDemo;
    _savedServerUrlBeforeDemo = '';
    _isDemoMode = false;
    _isLocalWorkspaceMode = false;
    _isGoogleAppsScriptMode = false;
    _isGoogleAppsScriptPending = false;
    _sessionToken = null;
    _accountState = AccountState.signedOut;
    _statusMessage = null;
    _clearPendingRegistrationState();
    _auditLogs = const [];
    _systemStatus = const {};

    userState.clearSessionUsers();
    taskState.replaceState(tasks: const [], comments: const []);
    listState.replaceState(
      lists: const [],
      categories: const [],
      projects: const [],
    );
    notificationState.reset();
    notifyListeners();
  }

  Future<void> createLocalOfflineWorkspace({
    required String displayName,
    required String email,
    required AcademicRank academicRank,
    required String researchFocus,
    required String groupName,
    required String institution,
    required String department,
  }) async {
    _isDemoMode = false;
    _isGoogleAppsScriptMode = false;
    _isGoogleAppsScriptPending = false;
    _savedServerUrlBeforeDemo = '';
    _isLocalWorkspaceMode = true;
    _serverUrl = '';
    _sessionToken = null;
    _statusMessage = null;
    _accountState = AccountState.approved;
    userState.initializeLocalWorkspace(
      displayName: displayName,
      email: email,
      academicRank: academicRank,
      researchFocus: researchFocus,
      groupName: groupName,
      institution: institution,
      department: department,
    );
    await _storage.writeServerUrl(localModeServerMarker);
    await _storage.deleteSessionToken();
    await _persistWorkspaceCache();
    notifyListeners();
  }

  Future<({bool ok, String? errorMessage, AccountState nextState})> signIn({
    required String email,
    required String password,
    AcademicRank? expectedRole,
    String? overrideServerUrl,
  }) async {
    final candidateServer = (overrideServerUrl ??
            (_serverUrl.trim().isNotEmpty ? _serverUrl : defaultServerUrl))
        .trim()
        .replaceAll(RegExp(r'/+$'), '');
    if (candidateServer.isEmpty || candidateServer == localModeServerMarker) {
      return (
        ok: false,
        errorMessage:
            'Workspace server is not configured. Rebuild with --dart-define=WTMG_SERVER_URL=<your-server-url>.',
        nextState: AccountState.signedOut,
      );
    }

    _serverUrl = candidateServer;
    _isDemoMode = false;
    _isGoogleAppsScriptMode = false;
    _isGoogleAppsScriptPending = false;
    _savedServerUrlBeforeDemo = '';
    _isLocalWorkspaceMode = false;
    await _storage.writeServerUrl(candidateServer);

    try {
      final session = await _api.login(
        serverUrl: candidateServer,
        email: email,
        password: password,
      );

      if (expectedRole != null && session.user.academicRank != expectedRole) {
        try {
          await _api.logout(
            serverUrl: candidateServer,
            token: session.token,
            allDevices: false,
          );
        } catch (_) {
          // Best-effort revocation if role does not match.
        }
        await _storage.deleteSessionToken();
        _sessionToken = null;
        _accountState = AccountState.signedOut;
        final mismatchMsg =
            'Selected role (${expectedRole.label}) does not match your approved account role (${session.user.academicRank.label}).';
        _statusMessage = mismatchMsg;
        notifyListeners();
        return (
          ok: false,
          errorMessage: mismatchMsg,
          nextState: AccountState.signedOut,
        );
      }

      _sessionToken = session.token;
      _pendingEmail = session.user.emailPlaceholder;
      await _storage.writeSessionToken(session.token);

      final gd = _groupDetailsFromMap(session.groupDetails);
      final normalizedEmail = session.user.emailPlaceholder.trim().toLowerCase();
      final effectiveGroupDetails = (gd ?? userState.groupDetails).copyWith(
        workspaceEmail: (gd?.workspaceEmail.isNotEmpty ?? false)
            ? gd!.workspaceEmail
            : (userState.groupDetails.workspaceEmail.isNotEmpty
                ? userState.groupDetails.workspaceEmail
                : normalizedEmail),
      );
      userState.applyServerUserSession(
        currentUser: session.user,
        groupDetails: effectiveGroupDetails,
      );
      _accountState = AccountState.approved;
      _statusMessage = null;
      _lastSyncedAt = DateTime.now();

      await refreshWorkspaceSync(silent: true);
      await _persistWorkspaceCache();
      notifyListeners();
      return (ok: true, errorMessage: null, nextState: AccountState.approved);
    } on WtmgApiException catch (e) {
      final code = e.code.toUpperCase();
      _pendingEmail = e.user?.emailPlaceholder ?? email.trim().toLowerCase();
      _pendingRequestedRank = e.user?.requestedAcademicRank;

      if (code == 'EMAIL_UNVERIFIED') {
        _accountState = AccountState.emailUnverified;
      } else if (code == 'APPROVAL_PENDING') {
        _accountState = AccountState.approvalPending;
      } else if (code == 'ACCOUNT_REJECTED') {
        _accountState = AccountState.rejected;
      } else if (code == 'ACCOUNT_DEACTIVATED') {
        _accountState = AccountState.deactivated;
      } else {
        _accountState = AccountState.signedOut;
      }
      _statusMessage = e.message;
      notifyListeners();
      return (ok: false, errorMessage: e.message, nextState: _accountState);
    }
  }

  void _clearPendingRegistrationState() {
    _pendingMobileNumber = null;
    _pendingRequestId = '';
    _isGoogleAppsScriptPending = false;
    _pendingApproverLabel = '';
    _pendingApproverConfigured = false;
    _pendingMailConfigured = false;
    _pendingVerificationEmailSent = false;
    _pendingVerificationEmailReason = null;
    _pendingApprovalEmailSent = false;
    _pendingApprovalEmailStatus = '';
    _pendingApprovalEmailReason = null;
  }

  /// Signs in with Google OAuth and validates approval strictly against the
  /// configured Google Apps Script + Google Sheets backend.
  /// Never trusts local state or grants admin roles client-side.
  Future<GoogleAuthFlowResult> signInWithGoogleAppsScript({
    AcademicRank? requestedRole,
    String mobileNumber = '',
    String note = '',
    bool interactive = true,
    bool statusOnly = false,
  }) async {
    final result = await _appsScriptAuth.signInAndVerify(
      requestedRole: requestedRole,
      mobileNumber: mobileNumber,
      note: note,
      interactive: interactive,
      statusOnly: statusOnly,
    );
    _applyGoogleAppsScriptResult(result);
    if (result.isApproved ||
        result.isPending ||
        result.isRejected ||
        result.code == 'NOT_REGISTERED') {
      await _storage.deleteSessionToken();
    }
    notifyListeners();
    return result;
  }

  /// Re-checks the applicant's status against Google Apps Script using a fresh
  /// Google ID token. Dashboard stays locked unless Apps Script returns APPROVED.
  Future<GoogleAuthFlowResult> refreshGoogleApprovalStatus() async {
    return signInWithGoogleAppsScript(
      requestedRole: _pendingRequestedRank,
      interactive: true,
      statusOnly: true,
    );
  }

  void _applyGoogleAppsScriptResult(GoogleAuthFlowResult result) {
    if (result.status == GoogleAuthStatus.cancelled ||
        result.status == GoogleAuthStatus.configurationError ||
        result.status == GoogleAuthStatus.networkError ||
        result.status == GoogleAuthStatus.platformUnsupported ||
        result.status == GoogleAuthStatus.error) {
      if (result.email.isNotEmpty) {
        _pendingEmail = result.email;
      }
      _statusMessage = result.message;
      return;
    }

    if (result.status == GoogleAuthStatus.roleRequired) {
      _lastAuthWasGoogleAppsScript = true;
      _isGoogleAppsScriptMode = false;
      _isGoogleAppsScriptPending = false;
      if (result.code == 'NOT_REGISTERED') {
        _pendingRequestId = '';
        _accountState = AccountState.signedOut;
        userState.clearSessionUsers();
      }
      if (result.email.isNotEmpty) {
        _pendingEmail = result.email;
      }
      _statusMessage = result.message;
      return;
    }

    if (result.isApproved && result.user == null) {
      _isGoogleAppsScriptMode = false;
      _isGoogleAppsScriptPending = false;
      _accountState = AccountState.signedOut;
      _statusMessage =
          'Approval response was missing verified user profile details.';
      userState.clearSessionUsers();
      return;
    }

    _isDemoMode = false;
    _savedServerUrlBeforeDemo = '';
    _isLocalWorkspaceMode = false;
    _lastAuthWasGoogleAppsScript = true;
    _sessionToken = null;
    _pendingEmail = result.email.isNotEmpty ? result.email : _pendingEmail;
    _pendingMobileNumber =
        result.mobileNumber.isNotEmpty ? result.mobileNumber : _pendingMobileNumber;
    _pendingRequestedRank = result.requestedRole ?? _pendingRequestedRank;
    _pendingRequestId = result.requestId;
    _pendingApproverLabel = result.assignedApproverLabel;
    _pendingApproverConfigured = result.assignedApproverLabel.isNotEmpty;
    _pendingMailConfigured = result.approvalEmailStatus != 'not_configured';
    _pendingApprovalEmailSent = result.approvalEmailSent;
    _pendingApprovalEmailStatus = result.approvalEmailStatus;
    _pendingApprovalEmailReason = result.approvalEmailError;
    _statusMessage = result.message;

    if (result.isApproved && result.user != null) {
      _isGoogleAppsScriptMode = true;
      _isGoogleAppsScriptPending = false;
      _accountState = AccountState.approved;
      userState.applyServerUserSession(
        currentUser: result.user!,
        groupDetails: userState.groupDetails.copyWith(
          workspaceEmail: result.user!.emailPlaceholder,
        ),
      );
      taskState.replaceState(tasks: const [], comments: const []);
      listState.replaceState(
        lists: const [],
        categories: const [],
        projects: const [],
      );
      notificationState.reset();
      _lastSyncedAt = DateTime.now();
      return;
    }

    if (result.isRejected) {
      _isGoogleAppsScriptMode = false;
      _isGoogleAppsScriptPending = false;
      _accountState = AccountState.rejected;
      userState.clearSessionUsers();
      return;
    }

    if (result.isPending) {
      // Pending approval — strictly block dashboard entry.
      _isGoogleAppsScriptMode = false;
      _isGoogleAppsScriptPending = true;
      _accountState = AccountState.approvalPending;
      userState.clearSessionUsers();
      return;
    }

    // Fail closed for any unexpected outcome.
    _isGoogleAppsScriptMode = false;
    _isGoogleAppsScriptPending = false;
    _accountState = AccountState.signedOut;
    userState.clearSessionUsers();
  }

  Future<
      ({
        bool ok,
        String message,
        bool mailConfigured,
        bool verificationEmailSent,
        bool approverConfigured,
        String approverLabel,
      })> registerAccount({
    required String displayName,
    required String email,
    required String password,
    required AcademicRank requestedAcademicRank,
    String mobileNumber = '',
    String requestedSupervisorId = '',
    String note = '',
  }) async {
    final targetServer =
        (_serverUrl.trim().isNotEmpty ? _serverUrl : defaultServerUrl)
            .trim()
            .replaceAll(RegExp(r'/+$'), '');
    if (targetServer.isEmpty || targetServer == localModeServerMarker) {
      return (
        ok: false,
        message:
            'Workspace server is not configured. Rebuild with --dart-define=WTMG_SERVER_URL=<your-server-url>.',
        mailConfigured: false,
        verificationEmailSent: false,
        approverConfigured: false,
        approverLabel: '',
      );
    }
    if (_serverUrl != targetServer) {
      _serverUrl = targetServer;
      await _storage.writeServerUrl(targetServer);
    }
    try {
      final res = await _api.register(
        serverUrl: targetServer,
        displayName: displayName,
        email: email,
        password: password,
        requestedAcademicRank: requestedAcademicRank,
        mobileNumber: mobileNumber,
        requestedSupervisorId: requestedSupervisorId,
        note: note,
      );
      _pendingEmail = email.trim().toLowerCase();
      _pendingMobileNumber = mobileNumber.trim();
      _pendingRequestedRank = requestedAcademicRank;
      _pendingMailConfigured = res.mailConfigured;
      _pendingVerificationEmailSent = res.verificationEmailSent;
      _pendingVerificationEmailReason = res.verificationEmailReason;
      _pendingApproverConfigured = res.approverConfigured;
      _pendingApproverLabel = res.approverLabel;
      _pendingApprovalEmailSent = res.approvalEmailSent;
      _pendingApprovalEmailStatus = res.approvalEmailStatus;
      _pendingApprovalEmailReason = null;
      _accountState = AccountState.emailUnverified;
      _statusMessage = res.message;
      notifyListeners();
      return (
        ok: true,
        message: res.message,
        mailConfigured: res.mailConfigured,
        verificationEmailSent: res.verificationEmailSent,
        approverConfigured: res.approverConfigured,
        approverLabel: res.approverLabel,
      );
    } on WtmgApiException catch (e) {
      return (
        ok: false,
        message: e.message,
        mailConfigured: false,
        verificationEmailSent: false,
        approverConfigured: false,
        approverLabel: '',
      );
    }
  }

  Future<({bool ok, String message, AccountState nextState})> verifyEmailToken(
    String token,
  ) async {
    if (!isServerConfigured) {
      return (
        ok: false,
        message: 'No server configured.',
        nextState: _accountState,
      );
    }
    try {
      final res = await _api.verifyEmail(serverUrl: _serverUrl, token: token);
      final user = res.user;
      _pendingMailConfigured = res.mailConfigured;
      _pendingApproverConfigured = res.approverConfigured;
      _pendingApproverLabel = res.approverLabel;
      _pendingApprovalEmailSent = res.approvalEmailSent;
      _pendingApprovalEmailStatus = res.approvalEmailStatus;
      _pendingApprovalEmailReason = res.approvalEmailReason;
      if (user != null) {
        _pendingEmail = user.emailPlaceholder;
        if (user.mobileNumber.isNotEmpty) {
          _pendingMobileNumber = user.mobileNumber;
        }
        _pendingRequestedRank = user.requestedAcademicRank;
        _accountState = user.accountStatus;
        if (user.accountStatus == AccountState.approved &&
            _sessionToken != null &&
            userState.hasUsers) {
          userState.applyServerUserSession(currentUser: user);
          await _persistWorkspaceCache();
        }
      } else {
        _accountState = AccountState.approvalPending;
      }
      _statusMessage = res.message;
      notifyListeners();
      return (ok: true, message: res.message, nextState: _accountState);
    } on WtmgApiException catch (e) {
      return (ok: false, message: e.message, nextState: _accountState);
    }
  }

  Future<String> resendVerification(String email) async {
    if (!isServerConfigured) return 'No server configured.';
    try {
      return await _api.resendVerification(serverUrl: _serverUrl, email: email);
    } on WtmgApiException catch (e) {
      return e.message;
    }
  }

  Future<void> refreshSessionStatus() async {
    if (!isServerConfigured || _sessionToken == null) return;
    await _validateAndHydrateSession();
    notifyListeners();
  }

  Future<void> refreshWorkspaceSync({bool silent = false}) async {
    if (!isServerConfigured || _sessionToken == null) return;
    _isSyncing = true;
    if (!silent) notifyListeners();
    try {
      final payload = await _api.fetchWorkspaceSync(
        serverUrl: _serverUrl,
        token: _sessionToken!,
      );
      _applyServerSyncPayload(payload);
      _accountState = AccountState.approved;
      _statusMessage = null;
      _lastSyncedAt = DateTime.now();
      await _persistWorkspaceCache();
    } on WtmgApiException catch (e) {
      if (e.isNetworkError) {
        if (userState.hasUsers) {
          _accountState = AccountState.offlineCached;
          _statusMessage = 'Offline — synced changes will wait for reconnection.';
        }
      } else {
        await _handleAuthRejection(e);
      }
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  void _applyServerSyncPayload(Map<String, dynamic> payload) {
    final rawCurrent = payload['currentUser'];
    final rawUsers = payload['users'] as List<dynamic>? ?? const [];
    final parsedUsers = rawUsers
        .map((e) => AppUser.fromServerJson(e as Map<String, dynamic>))
        .toList();
    final gdMap = payload['groupDetails'] as Map<String, dynamic>?;
    final gd = _groupDetailsFromMap(gdMap);

    if (rawCurrent is Map<String, dynamic>) {
      final current = AppUser.fromServerJson(rawCurrent);
      userState.applyServerUserSession(
        currentUser: current,
        directoryUsers: parsedUsers,
        groupDetails: gd,
      );
    } else if (parsedUsers.isNotEmpty) {
      userState.setUsersFromServer(parsedUsers);
      if (gd != null) userState.updateGroupDetails(gd);
    }

    final parsedCats = (payload['categories'] as List<dynamic>? ?? const []).map((c) {
      final m = c as Map<String, dynamic>;
      return Category(
        id: m['id'] as String? ?? '',
        name: m['name'] as String? ?? 'Category',
        iconLabel:
            (m['iconLabel'] as String?) ?? (m['icon_label'] as String?) ?? 'folder',
        displayColor: Color(
          ((m['displayColor'] ?? m['display_color']) as num?)?.toInt() ?? 0xFF0A6670,
        ),
        description: m['description'] as String? ?? '',
      );
    }).toList();

    final parsedProjects =
        (payload['projects'] as List<dynamic>? ?? const []).map((item) {
      final m = item as Map<String, dynamic>;
      final members = (m['members'] as List<dynamic>? ?? const []).map((mm) {
        final mem = mm as Map<String, dynamic>;
        final role = ProjectMemberRole.values.firstWhere(
          (r) => r.name == (mem['role'] as String? ?? 'member'),
          orElse: () => ProjectMemberRole.member,
        );
        return ProjectMemberAssignment(
          userId: mem['userId'] as String? ?? '',
          role: role,
        );
      }).toList();
      return Project(
        id: m['id'] as String? ?? '',
        name: m['name'] as String? ?? 'Project',
        description: m['description'] as String? ?? '',
        ownerId: m['ownerId'] as String? ?? '',
        startDate: DateTime.tryParse(m['startDate'] as String? ?? '') ?? DateTime.now(),
        dueDate: DateTime.tryParse(m['dueDate'] as String? ?? '') ?? DateTime.now(),
        progress: (m['progress'] as num?)?.toInt() ?? 0,
        visibleToWholeGroup: m['visibleToWholeGroup'] as bool? ?? true,
        visibilityLabel: m['visibilityLabel'] as String? ?? '',
        members: members,
      );
    }).toList();

    final parsedLists = (payload['lists'] as List<dynamic>? ?? const []).map((item) {
      final m = item as Map<String, dynamic>;
      final type = (m['type'] as String?) == 'personal'
          ? WorkListType.personal
          : WorkListType.work;
      return WorkList(
        id: m['id'] as String? ?? '',
        name: m['name'] as String? ?? 'List',
        description: m['description'] as String? ?? '',
        type: type,
        ownerId: m['ownerId'] as String? ?? '',
        categoryId: m['categoryId'] as String? ?? '',
        projectId: m['projectId'] as String?,
        visibilityLabel: m['visibilityLabel'] as String? ?? '',
        sharedWithUserIds:
            (m['sharedWithUserIds'] as List<dynamic>? ?? const []).cast<String>(),
        seniorVisibilityEnabled: m['seniorVisibilityEnabled'] as bool? ?? false,
      );
    }).toList();

    final parsedTasks = (payload['tasks'] as List<dynamic>? ?? const []).map((item) {
      final m = item as Map<String, dynamic>;
      final status = TaskStatus.values.firstWhere(
        (s) => s.name == (m['status'] as String? ?? 'todo'),
        orElse: () => TaskStatus.todo,
      );
      final priority = TaskPriority.values.firstWhere(
        (p) => p.name == (m['priority'] as String? ?? 'medium'),
        orElse: () => TaskPriority.medium,
      );
      final decision = ReviewDecision.values.firstWhere(
        (d) => d.name == (m['reviewDecision'] as String? ?? 'pending'),
        orElse: () => ReviewDecision.pending,
      );
      return Task(
        id: m['id'] as String? ?? '',
        title: m['title'] as String? ?? 'Task',
        description: m['description'] as String? ?? '',
        listId: m['listId'] as String? ?? '',
        projectId: m['projectId'] as String?,
        ownerId: m['ownerId'] as String? ?? '',
        status: status,
        priority: priority,
        categoryId: m['categoryId'] as String? ?? '',
        startDate: DateTime.tryParse(m['startDate'] as String? ?? '') ?? DateTime.now(),
        dueDate: DateTime.tryParse(m['dueDate'] as String? ?? '') ?? DateTime.now(),
        dueTimeLabel: m['dueTimeLabel'] as String? ?? '17:00',
        assigneeIds: (m['assigneeIds'] as List<dynamic>? ?? const []).cast<String>(),
        collaboratorIds:
            (m['collaboratorIds'] as List<dynamic>? ?? const []).cast<String>(),
        reviewerIds: (m['reviewerIds'] as List<dynamic>? ?? const []).cast<String>(),
        watcherIds: (m['watcherIds'] as List<dynamic>? ?? const []).cast<String>(),
        dependencyIds:
            (m['dependencyIds'] as List<dynamic>? ?? const []).cast<String>(),
        restricted: m['restricted'] as bool? ?? false,
        progress: (m['progress'] as num?)?.toInt() ?? 0,
        reviewDecision: decision,
        reviewNotes: m['reviewNotes'] as String?,
      );
    }).toList();

    listState.replaceState(
      lists: parsedLists,
      categories: parsedCats,
      projects: parsedProjects,
    );
    taskState.replaceState(
      tasks: parsedTasks,
      comments: taskState.allTasks.isEmpty ? const [] : const <TaskComment>[],
    );
  }

  DemoGroupDetails? _groupDetailsFromMap(Map<String, dynamic>? gd) {
    if (gd == null || gd.isEmpty) return null;
    return userState.groupDetails.copyWith(
      groupName: gd['groupName'] as String?,
      institution: gd['institution'] as String?,
      department: gd['department'] as String?,
      policySummary: gd['policySummary'] as String?,
      seniorVisibilityDefault: gd['seniorVisibilityDefault'] as bool?,
      requireApprovalForNewMembers: gd['requireApprovalForNewMembers'] as bool?,
      workspaceEmail: gd['workspaceEmail'] as String?,
    );
  }

  void _applyGroupDetailsMap(Map<String, dynamic>? gd) {
    final parsed = _groupDetailsFromMap(gd);
    if (parsed != null) {
      userState.updateGroupDetails(parsed);
    }
  }

  /// Signs out cleanly, clearing secure token and user-scoped cached data while
  /// keeping the saved server URL intact unless [clearServerUrl] is requested.
  Future<void> signOut({
    bool allDevices = false,
    bool clearServerUrl = false,
  }) async {
    if (_isDemoMode) {
      exitDemoMode();
      return;
    }
    final wasGoogleMode = _isGoogleAppsScriptMode ||
        _isGoogleAppsScriptPending ||
        _lastAuthWasGoogleAppsScript;
    final token = _sessionToken;
    final srv = _serverUrl;
    if (wasGoogleMode) {
      await _appsScriptAuth.signOut();
    }
    if (isServerConfigured && token != null && token.isNotEmpty) {
      try {
        await _api.logout(serverUrl: srv, token: token, allDevices: allDevices);
      } catch (_) {
        // Best effort server revocation; always clear local credentials.
      }
    }

    await _storage.clearSessionAndCache(
      clearServerUrl: clearServerUrl || _isLocalWorkspaceMode,
    );

    _sessionToken = null;
    if (clearServerUrl || _isLocalWorkspaceMode) {
      _serverUrl = '';
    }
    _isLocalWorkspaceMode = false;
    _isDemoMode = false;
    _isGoogleAppsScriptMode = false;
    _isGoogleAppsScriptPending = false;
    _lastAuthWasGoogleAppsScript = false;
    _savedServerUrlBeforeDemo = '';
    _accountState = AccountState.signedOut;
    _statusMessage = null;
    _clearPendingRegistrationState();
    _auditLogs = const [];
    _systemStatus = const {};
    userState.clearSessionUsers();
    taskState.replaceState(tasks: const [], comments: const []);
    listState.replaceState(lists: const [], categories: const [], projects: const []);
    notificationState.reset();
    notifyListeners();
  }

  Future<({bool ok, String message})> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (!isServerConfigured || _sessionToken == null) {
      return (ok: false, message: 'Active server session required.');
    }
    try {
      final msg = await _api.changePassword(
        serverUrl: _serverUrl,
        token: _sessionToken!,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return (ok: true, message: msg);
    } on WtmgApiException catch (e) {
      return (ok: false, message: e.message);
    }
  }

  Future<({bool ok, String message})> changeEmail({
    required String currentPassword,
    required String newEmail,
  }) async {
    if (!isServerConfigured || _sessionToken == null) {
      return (ok: false, message: 'Active server session required.');
    }
    try {
      final msg = await _api.changeEmail(
        serverUrl: _serverUrl,
        token: _sessionToken!,
        currentPassword: currentPassword,
        newEmail: newEmail,
      );
      return (ok: true, message: msg);
    } on WtmgApiException catch (e) {
      return (ok: false, message: e.message);
    }
  }

  Future<({bool ok, String message})> requestPasswordReset(String email) async {
    if (!isServerConfigured) {
      return (ok: false, message: 'Configure your workspace server first.');
    }
    try {
      final msg = await _api.requestPasswordReset(
        serverUrl: _serverUrl,
        email: email,
      );
      return (ok: true, message: msg);
    } on WtmgApiException catch (e) {
      return (ok: false, message: e.message);
    }
  }

  Future<({bool ok, String message})> resetPasswordWithToken({
    required String token,
    required String newPassword,
  }) async {
    if (!isServerConfigured) {
      return (ok: false, message: 'Configure your workspace server first.');
    }
    try {
      final msg = await _api.resetPassword(
        serverUrl: _serverUrl,
        token: token,
        newPassword: newPassword,
      );
      return (ok: true, message: msg);
    } on WtmgApiException catch (e) {
      return (ok: false, message: e.message);
    }
  }

  Future<({bool ok, String message})> updateOwnProfile({
    required String displayName,
    required String researchFocus,
  }) async {
    if (_isLocalWorkspaceMode || !isServerConfigured || _sessionToken == null) {
      userState.updateCurrentUserProfile(
        displayName: displayName,
        researchFocus: researchFocus,
      );
      await _persistWorkspaceCache();
      return (ok: true, message: 'Profile saved locally.');
    }
    try {
      final updated = await _api.updateOwnProfile(
        serverUrl: _serverUrl,
        token: _sessionToken!,
        displayName: displayName,
        researchFocus: researchFocus,
      );
      userState.upsertUserFromServer(updated);
      await _persistWorkspaceCache();
      return (ok: true, message: 'Profile updated on server.');
    } on WtmgApiException catch (e) {
      return (ok: false, message: e.message);
    }
  }

  // --- Server-enforced Admin Methods ---

  Future<String?> loadAdminApprovals() async {
    if (!isServerConfigured || _sessionToken == null) return null;
    try {
      final rows = await _api.fetchApprovals(
        serverUrl: _serverUrl,
        token: _sessionToken!,
      );
      final parsed = rows.map((r) {
        final approvedRaw = r['approved_academic_rank'] as String?;
        return DemoPendingApproval(
          id: r['id'] as String? ?? '',
          userId: r['user_id'] as String? ?? '',
          displayName: r['display_name'] as String? ?? 'Applicant',
          emailPlaceholder: r['normalized_email'] as String? ?? '',
          requestedRank:
              parseAcademicRankWire(r['requested_academic_rank'] as String?),
          approvedRank: approvedRaw == null || approvedRaw.isEmpty
              ? null
              : parseAcademicRankWire(approvedRaw),
          requestedSupervisorId:
              r['requested_supervisor_id'] as String? ?? '',
          mobileNumber: r['mobile_number'] as String? ?? '',
          assignedApproverLabel: r['assigned_approver_label'] as String? ?? '',
          submittedAtLabel: r['created_at'] as String? ?? '',
          note: r['note'] as String? ?? '',
          status: r['status'] as String? ?? 'pending',
          decidedBy: r['decided_by'] as String?,
        );
      }).toList();
      userState.setApprovals(parsed);
      return null;
    } on WtmgApiException catch (e) {
      return e.message;
    }
  }

  Future<({bool ok, String message})> decideApproval({
    required String approvalId,
    required String decision,
    AcademicRank? approvedRank,
  }) async {
    if (!isServerConfigured || _sessionToken == null) {
      return (ok: false, message: 'Server connection required.');
    }
    try {
      await _api.decideApproval(
        serverUrl: _serverUrl,
        token: _sessionToken!,
        approvalId: approvalId,
        decision: decision,
        approvedRank: approvedRank,
      );
      await loadAdminApprovals();
      await loadAdminUsers();
      return (
        ok: true,
        message: decision == 'approve'
            ? 'Member approved and activated.'
            : 'Registration request rejected.',
      );
    } on WtmgApiException catch (e) {
      return (ok: false, message: e.message);
    }
  }

  Future<String?> loadAdminUsers() async {
    if (!isServerConfigured || _sessionToken == null) return null;
    try {
      final serverUsers = await _api.fetchAdminUsers(
        serverUrl: _serverUrl,
        token: _sessionToken!,
      );
      userState.setUsersFromServer(serverUsers);
      return null;
    } on WtmgApiException catch (e) {
      return e.message;
    }
  }

  Future<({bool ok, String message})> updateMemberApprovedRank({
    required String userId,
    required AcademicRank approvedRank,
  }) async {
    if (!isServerConfigured || _sessionToken == null) {
      return (ok: false, message: 'Server connection required.');
    }
    try {
      final updated = await _api.updateMemberRank(
        serverUrl: _serverUrl,
        token: _sessionToken!,
        userId: userId,
        approvedRank: approvedRank,
      );
      userState.upsertUserFromServer(updated);
      await _persistWorkspaceCache();
      return (
        ok: true,
        message:
            'Updated ${updated.displayName} to ${updated.academicRank.label}.',
      );
    } on WtmgApiException catch (e) {
      return (ok: false, message: e.message);
    }
  }

  Future<({bool ok, String message})> deactivateMember(String userId) async {
    if (!isServerConfigured || _sessionToken == null) {
      return (ok: false, message: 'Server connection required.');
    }
    try {
      final updated = await _api.deactivateMember(
        serverUrl: _serverUrl,
        token: _sessionToken!,
        userId: userId,
      );
      userState.upsertUserFromServer(updated);
      return (ok: true, message: '${updated.displayName} has been deactivated.');
    } on WtmgApiException catch (e) {
      return (ok: false, message: e.message);
    }
  }

  Future<({bool ok, String message})> createServerCategory(Category category) async {
    if (!isServerConfigured || _sessionToken == null) {
      listState.addCategory(category);
      await _persistWorkspaceCache();
      return (ok: true, message: 'Category added locally.');
    }
    try {
      final res = await _api.createCategory(
        serverUrl: _serverUrl,
        token: _sessionToken!,
        name: category.name,
        iconLabel: category.iconLabel,
        description: category.description,
        displayColor: category.displayColor.toARGB32(),
      );
      final raw = res['category'] as Map<String, dynamic>?;
      final created = raw == null
          ? category
          : Category(
              id: raw['id'] as String? ?? category.id,
              name: raw['name'] as String? ?? category.name,
              iconLabel: raw['iconLabel'] as String? ?? category.iconLabel,
              displayColor: Color(
                (raw['displayColor'] as num?)?.toInt() ??
                    category.displayColor.toARGB32(),
              ),
              description: raw['description'] as String? ?? category.description,
            );
      listState.addCategory(created);
      await _persistWorkspaceCache();
      return (ok: true, message: 'Category "${created.name}" created.');
    } on WtmgApiException catch (e) {
      return (ok: false, message: e.message);
    }
  }

  Future<({bool ok, String message})> deleteServerCategory(String categoryId) async {
    if (!isServerConfigured || _sessionToken == null) {
      listState.deleteCategory(categoryId);
      await _persistWorkspaceCache();
      return (ok: true, message: 'Category removed.');
    }
    try {
      await _api.deleteCategory(
        serverUrl: _serverUrl,
        token: _sessionToken!,
        categoryId: categoryId,
      );
      listState.deleteCategory(categoryId);
      await _persistWorkspaceCache();
      return (ok: true, message: 'Category removed.');
    } on WtmgApiException catch (e) {
      return (ok: false, message: e.message);
    }
  }

  Future<({bool ok, String message})> saveGroupDetails(
    DemoGroupDetails next,
  ) async {
    if (!isServerConfigured || _sessionToken == null) {
      userState.updateGroupDetails(next);
      await _persistWorkspaceCache();
      return (ok: true, message: 'Group details updated locally.');
    }
    try {
      await _api.updateGroupDetails(
        serverUrl: _serverUrl,
        token: _sessionToken!,
        details: {
          'groupName': next.groupName,
          'institution': next.institution,
          'department': next.department,
          'policySummary': next.policySummary,
          'seniorVisibilityDefault': next.seniorVisibilityDefault,
          'requireApprovalForNewMembers': next.requireApprovalForNewMembers,
        },
      );
      userState.updateGroupDetails(next);
      await _persistWorkspaceCache();
      return (ok: true, message: 'Group policy and identity saved.');
    } on WtmgApiException catch (e) {
      return (ok: false, message: e.message);
    }
  }

  Future<String?> loadAuditLogs() async {
    if (!isServerConfigured || _sessionToken == null) return null;
    try {
      _auditLogs = await _api.fetchAuditLogs(
        serverUrl: _serverUrl,
        token: _sessionToken!,
      );
      notifyListeners();
      return null;
    } on WtmgApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> loadSystemStatus() async {
    if (!isServerConfigured || _sessionToken == null) return null;
    try {
      _systemStatus = await _api.fetchSystemStatus(
        serverUrl: _serverUrl,
        token: _sessionToken!,
      );
      notifyListeners();
      return null;
    } on WtmgApiException catch (e) {
      return e.message;
    }
  }

  Future<void> _persistWorkspaceCache() async {
    if (_isDemoMode || _isGoogleAppsScriptMode) return;
    try {
      if (!userState.hasUsers) return;
      await _storage.writeCachedWorkspaceJson(exportWorkspaceJson());
    } catch (_) {
      // Cache persistence is best-effort.
    }
  }

  void setPlaceholderServerUrl(String url) {
    _serverUrl = url.trim();
    notifyListeners();
  }

  void addRelease(DemoAppRelease release) {
    _releases = [release, ..._releases];
    notifyListeners();
  }

  List<Project> get visibleProjects {
    final viewer = userState.currentUserOrNull;
    if (viewer == null) return const [];
    return listState.allProjects
        .where((p) => DemoData.canViewProject(p, viewer))
        .toList();
  }

  List<WorkList> get visibleLists {
    final viewer = userState.currentUserOrNull;
    if (viewer == null) return const [];
    return listState.allLists
        .where(
          (l) => DemoData.canViewList(
            l,
            viewer,
            userState.usersById,
            listState.projectsById,
          ),
        )
        .toList();
  }

  List<Task> get visibleTasks {
    final viewer = userState.currentUserOrNull;
    if (viewer == null) return const [];
    return taskState.allTasks
        .where(
          (t) => DemoData.canViewTask(
            t,
            viewer,
            listState.listsById,
            userState.usersById,
            listState.projectsById,
          ),
        )
        .toList();
  }

  void deleteListAndTasks(String listId) {
    taskState.deleteTasksForList(listId);
    listState.deleteList(listId);
    _persistWorkspaceCache();
  }

  void deleteProjectAndUnlink(String projectId) {
    taskState.clearProjectFromTasks(projectId);
    listState.deleteProject(projectId);
    _persistWorkspaceCache();
  }

  AppUser addTeamMember({
    required String displayName,
    required String email,
    String researchFocus = '',
    List<String> supervisorIds = const [],
  }) {
    final created = userState.addLocalDirectoryMember(
      displayName: displayName,
      email: email,
      academicRank: AcademicRank.other,
      researchFocus: researchFocus,
      supervisorIds: supervisorIds,
    );
    _persistWorkspaceCache();
    return created;
  }

  void updateTeamMember(
    String userId, {
    required String displayName,
    required String email,
    String? researchFocus,
    List<String>? supervisorIds,
  }) {
    userState.updateLocalDirectoryMember(
      userId,
      displayName: displayName,
      email: email,
      researchFocus: researchFocus,
      supervisorIds: supervisorIds,
    );
    _persistWorkspaceCache();
  }

  void removeTeamMember(String userId) {
    userState.removeLocalDirectoryMember(userId);
    _persistWorkspaceCache();
  }

  String exportWorkspaceJson() {
    final payload = {
      'version': 2,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'workspaceEmail': workspaceAccountEmail,
      'settings': {
        'themeMode': _themeMode.name,
      },
      'groupDetails': {
        'groupName': userState.groupDetails.groupName,
        'institution': userState.groupDetails.institution,
        'department': userState.groupDetails.department,
        'policySummary': userState.groupDetails.policySummary,
        'seniorVisibilityDefault': userState.groupDetails.seniorVisibilityDefault,
        'requireApprovalForNewMembers':
            userState.groupDetails.requireApprovalForNewMembers,
        'workspaceEmail': workspaceAccountEmail,
      },
      'currentUserId': userState.currentUser.id,
      'users': userState.users.map((u) => u.toJson()).toList(),
      'categories': listState.categories
          .map((c) => {
                'id': c.id,
                'name': c.name,
                'iconLabel': c.iconLabel,
                'displayColor': c.displayColor.toARGB32(),
                'description': c.description,
              })
          .toList(),
      'projects': listState.allProjects
          .map((p) => {
                'id': p.id,
                'name': p.name,
                'description': p.description,
                'ownerId': p.ownerId,
                'startDate': p.startDate.toIso8601String(),
                'dueDate': p.dueDate.toIso8601String(),
                'progress': p.progress,
                'visibleToWholeGroup': p.visibleToWholeGroup,
                'visibilityLabel': p.visibilityLabel,
                'members': p.members
                    .map((m) => {'userId': m.userId, 'role': m.role.name})
                    .toList(),
              })
          .toList(),
      'lists': listState.allLists
          .map((l) => {
                'id': l.id,
                'name': l.name,
                'description': l.description,
                'type': l.type.name,
                'ownerId': l.ownerId,
                'categoryId': l.categoryId,
                'projectId': l.projectId,
                'visibilityLabel': l.visibilityLabel,
                'sharedWithUserIds': l.sharedWithUserIds,
                'seniorVisibilityEnabled': l.seniorVisibilityEnabled,
              })
          .toList(),
      'tasks': taskState.allTasks
          .map((t) => {
                'id': t.id,
                'title': t.title,
                'description': t.description,
                'listId': t.listId,
                'projectId': t.projectId,
                'ownerId': t.ownerId,
                'status': t.status.name,
                'priority': t.priority.name,
                'categoryId': t.categoryId,
                'startDate': t.startDate.toIso8601String(),
                'dueDate': t.dueDate.toIso8601String(),
                'dueTimeLabel': t.dueTimeLabel,
                'assigneeIds': t.assigneeIds,
                'collaboratorIds': t.collaboratorIds,
                'reviewerIds': t.reviewerIds,
                'watcherIds': t.watcherIds,
                'dependencyIds': t.dependencyIds,
                'restricted': t.restricted,
                'progress': t.progress,
                'reviewDecision': t.reviewDecision.name,
                'reviewNotes': t.reviewNotes,
              })
          .toList(),
      'calendarEvents': taskState.allTasks
          .map((t) => {
                'taskId': t.id,
                'title': t.title,
                'startDate': t.startDate.toIso8601String(),
                'dueDate': t.dueDate.toIso8601String(),
                'dueTimeLabel': t.dueTimeLabel,
                'assigneeIds': t.assigneeIds,
                'status': t.status.name,
              })
          .toList(),
      'comments': taskState.allComments
          .map((c) => {
                'id': c.id,
                'taskId': c.taskId,
                'authorId': c.authorId,
                'text': c.text,
                'createdAt': c.createdAt.toIso8601String(),
                'kind': c.kind.name,
              })
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  bool importWorkspaceJson(String raw) {
    final validation = GoogleDriveBackupService.validateBackupJson(raw);
    if (!validation.isValid) return false;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final rawUsers = (data['users'] as List<dynamic>? ?? []);
      if (rawUsers.isEmpty) return false;

      final parsedUsers = rawUsers
          .map((item) => AppUser.fromServerJson(item as Map<String, dynamic>))
          .toList();

      final rawCats = (data['categories'] as List<dynamic>? ?? []);
      final parsedCats = rawCats.map((item) {
        final m = item as Map<String, dynamic>;
        return Category(
          id: m['id'] as String? ?? '',
          name: m['name'] as String? ?? 'Category',
          iconLabel:
              (m['iconLabel'] as String?) ?? (m['icon_label'] as String?) ?? 'folder',
          displayColor: Color(
            ((m['displayColor'] ?? m['display_color']) as num?)?.toInt() ?? 0xFF1D4ED8,
          ),
          description: m['description'] as String? ?? '',
        );
      }).toList();

      final rawProjects = (data['projects'] as List<dynamic>? ?? []);
      final parsedProjects = rawProjects.map((item) {
        final m = item as Map<String, dynamic>;
        final members = (m['members'] as List<dynamic>? ?? []).map((mm) {
          final mem = mm as Map<String, dynamic>;
          final role = ProjectMemberRole.values.firstWhere(
            (r) => r.name == (mem['role'] as String? ?? 'member'),
            orElse: () => ProjectMemberRole.member,
          );
          return ProjectMemberAssignment(
            userId: mem['userId'] as String? ?? '',
            role: role,
          );
        }).toList();
        return Project(
          id: m['id'] as String? ?? '',
          name: m['name'] as String? ?? 'Project',
          description: m['description'] as String? ?? '',
          ownerId: m['ownerId'] as String? ?? parsedUsers.first.id,
          startDate:
              DateTime.tryParse(m['startDate'] as String? ?? '') ?? DateTime.now(),
          dueDate:
              DateTime.tryParse(m['dueDate'] as String? ?? '') ?? DateTime.now(),
          progress: (m['progress'] as num?)?.toInt() ?? 0,
          visibleToWholeGroup: m['visibleToWholeGroup'] as bool? ?? true,
          visibilityLabel:
              m['visibilityLabel'] as String? ?? 'Visible to whole group',
          members: members,
        );
      }).toList();

      final rawLists = (data['lists'] as List<dynamic>? ?? []);
      final parsedLists = rawLists.map((item) {
        final m = item as Map<String, dynamic>;
        final type = (m['type'] as String?) == 'personal'
            ? WorkListType.personal
            : WorkListType.work;
        return WorkList(
          id: m['id'] as String? ?? '',
          name: m['name'] as String? ?? 'List',
          description: m['description'] as String? ?? '',
          type: type,
          ownerId: m['ownerId'] as String? ?? parsedUsers.first.id,
          categoryId: m['categoryId'] as String? ?? '',
          projectId: m['projectId'] as String?,
          visibilityLabel: m['visibilityLabel'] as String? ?? '',
          sharedWithUserIds:
              (m['sharedWithUserIds'] as List<dynamic>? ?? []).cast<String>(),
          seniorVisibilityEnabled: m['seniorVisibilityEnabled'] as bool? ?? false,
        );
      }).toList();

      final rawTasks = (data['tasks'] as List<dynamic>? ?? []);
      final parsedTasks = rawTasks.map((item) {
        final m = item as Map<String, dynamic>;
        final status = TaskStatus.values.firstWhere(
          (s) => s.name == (m['status'] as String? ?? 'todo'),
          orElse: () => TaskStatus.todo,
        );
        final priority = TaskPriority.values.firstWhere(
          (p) => p.name == (m['priority'] as String? ?? 'medium'),
          orElse: () => TaskPriority.medium,
        );
        final decision = ReviewDecision.values.firstWhere(
          (d) => d.name == (m['reviewDecision'] as String? ?? 'pending'),
          orElse: () => ReviewDecision.pending,
        );
        return Task(
          id: m['id'] as String? ?? '',
          title: m['title'] as String? ?? 'Task',
          description: m['description'] as String? ?? '',
          listId: m['listId'] as String? ?? '',
          projectId: m['projectId'] as String?,
          ownerId: m['ownerId'] as String? ?? parsedUsers.first.id,
          status: status,
          priority: priority,
          categoryId: m['categoryId'] as String? ?? '',
          startDate:
              DateTime.tryParse(m['startDate'] as String? ?? '') ?? DateTime.now(),
          dueDate:
              DateTime.tryParse(m['dueDate'] as String? ?? '') ?? DateTime.now(),
          dueTimeLabel: m['dueTimeLabel'] as String? ?? '17:00',
          assigneeIds: (m['assigneeIds'] as List<dynamic>? ?? []).cast<String>(),
          collaboratorIds:
              (m['collaboratorIds'] as List<dynamic>? ?? []).cast<String>(),
          reviewerIds: (m['reviewerIds'] as List<dynamic>? ?? []).cast<String>(),
          watcherIds: (m['watcherIds'] as List<dynamic>? ?? []).cast<String>(),
          dependencyIds:
              (m['dependencyIds'] as List<dynamic>? ?? []).cast<String>(),
          restricted: m['restricted'] as bool? ?? false,
          progress: (m['progress'] as num?)?.toInt() ?? 0,
          reviewDecision: decision,
          reviewNotes: m['reviewNotes'] as String?,
        );
      }).toList();

      final rawComments = (data['comments'] as List<dynamic>? ?? []);
      final parsedComments = rawComments
          .whereType<Map<String, dynamic>>()
          .map((m) => TaskComment(
                id: m['id'] as String? ?? '',
                taskId: m['taskId'] as String? ?? '',
                authorId: m['authorId'] as String? ?? parsedUsers.first.id,
                text: m['text'] as String? ?? '',
                createdAt: DateTime.tryParse(m['createdAt'] as String? ?? '') ??
                    DateTime.now(),
                kind: (m['kind'] as String?) == 'activity'
                    ? TaskCommentKind.activity
                    : TaskCommentKind.comment,
              ))
          .where((c) => c.id.isNotEmpty && c.taskId.isNotEmpty)
          .toList();

      final settings = data['settings'] as Map<String, dynamic>?;
      final themeName = settings?['themeMode'] as String?;
      if (themeName != null) {
        _themeMode = ThemeMode.values.firstWhere(
          (m) => m.name == themeName,
          orElse: () => _themeMode,
        );
      }

      final topWorkspaceEmail = (data['workspaceEmail'] as String? ?? '').trim();
      final gd = data['groupDetails'] as Map<String, dynamic>?;
      final groupDetails = gd == null
          ? DemoData.initialGroupDetails.copyWith(
              workspaceEmail: topWorkspaceEmail,
            )
          : DemoData.initialGroupDetails.copyWith(
              groupName: gd['groupName'] as String?,
              institution: gd['institution'] as String?,
              department: gd['department'] as String?,
              policySummary: gd['policySummary'] as String?,
              seniorVisibilityDefault: gd['seniorVisibilityDefault'] as bool?,
              requireApprovalForNewMembers:
                  gd['requireApprovalForNewMembers'] as bool?,
              workspaceEmail: (gd['workspaceEmail'] as String?)?.trim().isNotEmpty == true
                  ? (gd['workspaceEmail'] as String).trim()
                  : topWorkspaceEmail,
            );

      userState.replaceState(
        users: parsedUsers,
        currentUserId: data['currentUserId'] as String? ?? parsedUsers.first.id,
        approvals: const [],
        groupDetails: groupDetails,
      );
      listState.replaceState(
        lists: parsedLists,
        categories: parsedCats,
        projects: parsedProjects,
      );
      taskState.replaceState(
        tasks: parsedTasks,
        comments: parsedComments,
      );
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  void resetAllDemoData() {
    userState.reset();
    taskState.reset();
    listState.reset();
    notificationState.reset();
    _releases = List<DemoAppRelease>.from(DemoData.releases);
    _serverUrl = '';
    _sessionToken = null;
    _isLocalWorkspaceMode = false;
    _isDemoMode = false;
    _savedServerUrlBeforeDemo = '';
    _accountState = AccountState.signedOut;
    _statusMessage = null;
    _auditLogs = const [];
    _systemStatus = const {};
    _storage.clearSessionAndCache(clearServerUrl: true);
    notifyListeners();
  }

  @override
  void dispose() {
    userState.removeListener(_relay);
    taskState.removeListener(_relay);
    listState.removeListener(_relay);
    notificationState.removeListener(_relay);
    userState.dispose();
    taskState.dispose();
    listState.dispose();
    notificationState.dispose();
    _api.dispose();
    super.dispose();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState appState,
    required super.child,
  }) : super(notifier: appState);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
