import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wtmg_app/app/wtmg_app.dart';
import 'package:wtmg_app/core/navigation/route_names.dart';
import 'package:wtmg_app/core/storage/session_storage.dart';
import 'package:wtmg_app/data/models/academic_rank.dart';
import 'package:wtmg_app/data/models/account_status.dart';
import 'package:wtmg_app/data/services/wtmg_api_client.dart';
import 'package:wtmg_app/state/app_state.dart';

Map<String, dynamic> _userJson({
  required String id,
  required String name,
  required String email,
  required String rank,
  bool isOwner = false,
  bool isDeveloper = false,
  bool isCategoryAdmin = false,
}) {
  return {
    'id': id,
    'displayName': name,
    'email': email,
    'requestedAcademicRank': rank,
    'approvedAcademicRank': rank,
    'accountStatus': 'active',
    'approvalStatus': 'approved',
    'emailVerified': true,
    'isOwner': isOwner,
    'isDeveloper': isDeveloper,
    'isCategoryAdmin': isCategoryAdmin,
    'categoryAdminReason': isCategoryAdmin
        ? 'Granted automatically to active verified approved PhD Scholars'
        : null,
    'adminRoles': [
      if (isOwner) 'owner',
      if (isDeveloper) 'developer',
      if (isCategoryAdmin) 'categoryAdmin',
    ],
    'avatarColor': 0xFF0A6670,
    'supervisorIds': const [],
    'coSupervisorIds': const [],
    'mentorIds': const [],
    'researchFocus': 'Watershed Modeling',
  };
}

void main() {
  test('Restores saved server workspace & validates via /api/auth/me', () async {
    final storage = MemorySessionStorage(
      initialServerUrl: 'https://wtmg.example.edu',
      initialToken: 'opaque-session-token-123',
    );
    var calledMe = false;

    final client = MockClient((req) async {
      if (req.url.path == '/api/auth/me') {
        calledMe = true;
        expect(req.headers['Authorization'], 'Bearer opaque-session-token-123');
        return http.Response(
          jsonEncode({
            'user': _userJson(
              id: 'u-phd',
              name: 'Asha Verma',
              email: 'asha.phd@example.edu',
              rank: 'phd',
              isCategoryAdmin: true,
            ),
            'groupDetails': {
              'groupName': 'WTMG Lab',
              'institution': 'IITR',
              'department': 'WRDM',
              'policySummary': 'Group visibility policy',
              'seniorVisibilityDefault': true,
              'requireApprovalForNewMembers': true,
            },
          }),
          200,
        );
      }
      if (req.url.path == '/api/workspace/sync') {
        return http.Response(
          jsonEncode({
            'currentUser': _userJson(
              id: 'u-phd',
              name: 'Asha Verma',
              email: 'asha.phd@example.edu',
              rank: 'phd',
              isCategoryAdmin: true,
            ),
            'groupDetails': {
              'groupName': 'WTMG Lab',
              'institution': 'IITR',
              'department': 'WRDM',
              'policySummary': 'Group visibility policy',
              'seniorVisibilityDefault': true,
              'requireApprovalForNewMembers': true,
            },
            'users': [
              _userJson(
                id: 'u-phd',
                name: 'Asha Verma',
                email: 'asha.phd@example.edu',
                rank: 'phd',
                isCategoryAdmin: true,
              ),
            ],
            'categories': const [],
            'projects': const [],
            'lists': const [],
            'tasks': const [],
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final appState = AppState(
      sessionStorage: storage,
      apiClient: WtmgApiClient(httpClient: client),
    );
    await appState.bootstrapSession();

    expect(calledMe, isTrue);
    expect(appState.isWorkspaceUnlocked, isTrue);
    expect(appState.accountState, AccountState.approved);
    expect(appState.userState.currentUser.isCategoryAdmin, isTrue);
    expect(appState.canAccessGroupAdmin, isTrue);
    expect(appState.canManageCategories, isTrue);
    expect(appState.canManageUsersOrApprovals, isFalse);

    appState.dispose();
  });

  test('Falls back to offline cached workspace when server is temporarily offline',
      () async {
    final cachedSnapshot = jsonEncode({
      'currentUserId': 'u-mtech',
      'users': [
        _userJson(
          id: 'u-mtech',
          name: 'Ravi Patel',
          email: 'ravi.mtech@example.edu',
          rank: 'mtech',
        ),
      ],
      'categories': const [],
      'projects': const [],
      'lists': const [],
      'tasks': const [],
    });

    final storage = MemorySessionStorage(
      initialServerUrl: 'https://wtmg.example.edu',
      initialToken: 'valid-cached-token',
      initialCachedWorkspaceJson: cachedSnapshot,
    );

    final offlineClient = MockClient((req) async {
      throw http.ClientException('Network unreachable');
    });

    final appState = AppState(
      sessionStorage: storage,
      apiClient: WtmgApiClient(httpClient: offlineClient),
    );
    await appState.bootstrapSession();

    expect(appState.isWorkspaceUnlocked, isTrue);
    expect(appState.accountState, AccountState.offlineCached);
    expect(appState.isOfflineCached, isTrue);
    expect(appState.canAccessGroupAdmin, isFalse);

    appState.dispose();
  });

  test('Clears token & cache on 401 session expiry while preserving server URL',
      () async {
    final storage = MemorySessionStorage(
      initialServerUrl: 'https://wtmg.example.edu',
      initialToken: 'expired-token',
      initialCachedWorkspaceJson: '{"users":[{"id":"u1"}]}',
    );

    final client = MockClient((req) async {
      return http.Response(
        jsonEncode({
          'code': 'SESSION_EXPIRED',
          'message': 'Session expired. Please sign in again.',
        }),
        401,
      );
    });

    final appState = AppState(
      sessionStorage: storage,
      apiClient: WtmgApiClient(httpClient: client),
    );
    await appState.bootstrapSession();

    expect(appState.isWorkspaceUnlocked, isFalse);
    expect(appState.accountState, AccountState.sessionExpired);
    expect(await storage.readSessionToken(), isNull);
    expect(await storage.readCachedWorkspaceJson(), isNull);
    expect(await storage.readServerUrl(), 'https://wtmg.example.edu');

    appState.dispose();
  });

  test('Explicit signOut revokes session, wipes cache, and preserves server URL',
      () async {
    final storage = MemorySessionStorage(
      initialServerUrl: 'https://wtmg.example.edu',
      initialToken: 'active-token',
    );
    var calledLogout = false;

    final client = MockClient((req) async {
      if (req.url.path == '/api/auth/me' || req.url.path == '/api/workspace/sync') {
        return http.Response(
          jsonEncode({
            'user': _userJson(
              id: 'u-own',
              name: 'Group Lead',
              email: 'lead@example.edu',
              rank: 'professor',
              isOwner: true,
              isCategoryAdmin: true,
            ),
            'currentUser': _userJson(
              id: 'u-own',
              name: 'Group Lead',
              email: 'lead@example.edu',
              rank: 'professor',
              isOwner: true,
              isCategoryAdmin: true,
            ),
            'users': const [],
            'categories': const [],
            'projects': const [],
            'lists': const [],
            'tasks': const [],
            'groupDetails': const {},
          }),
          200,
        );
      }
      if (req.url.path == '/api/auth/logout') {
        calledLogout = true;
        return http.Response(jsonEncode({'ok': true}), 200);
      }
      return http.Response('{}', 404);
    });

    final appState = AppState(
      sessionStorage: storage,
      apiClient: WtmgApiClient(httpClient: client),
    );
    await appState.bootstrapSession();
    expect(appState.isWorkspaceUnlocked, isTrue);

    await appState.signOut();

    expect(calledLogout, isTrue);
    expect(appState.isWorkspaceUnlocked, isFalse);
    expect(appState.accountState, AccountState.signedOut);
    expect(await storage.readSessionToken(), isNull);
    expect(await storage.readCachedWorkspaceJson(), isNull);
    expect(await storage.readServerUrl(), 'https://wtmg.example.edu');

    appState.dispose();
  });

  test('Non-allowlisted sign-in blocks pending approval and email unverified users',
      () async {
    final storage = MemorySessionStorage(
      initialServerUrl: 'https://wtmg.example.edu',
    );
    final client = MockClient((req) async {
      if (req.url.path == '/api/auth/register') {
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        expect(body.containsKey('isOwner'), isFalse);
        expect(body.containsKey('isDeveloper'), isFalse);
        expect(body.containsKey('isCategoryAdmin'), isFalse);
        expect(body['requestedAcademicRank'], 'phd');
        return http.Response(
          jsonEncode({
            'message': 'Verify your email first.',
            'mailConfigured': true,
            'user': {
              'id': 'u-new',
              'displayName': 'Applicant',
              'email': 'applicant@example.edu',
              'requestedAcademicRank': 'phd',
              'approvedAcademicRank': 'other',
              'accountStatus': 'pending_verification',
              'approvalStatus': 'pending',
              'emailVerified': false,
              'isOwner': false,
              'isDeveloper': false,
              'isCategoryAdmin': false,
            },
          }),
          201,
        );
      }
      if (req.url.path == '/api/auth/login') {
        return http.Response(
          jsonEncode({
            'code': 'APPROVAL_PENDING',
            'message': 'Your registration is awaiting Owner or Developer approval.',
          }),
          403,
        );
      }
      return http.Response('{}', 404);
    });

    final appState = AppState(
      sessionStorage: storage,
      apiClient: WtmgApiClient(httpClient: client),
    );
    await appState.bootstrapSession();

    final reg = await appState.registerAccount(
      displayName: 'Applicant',
      email: 'applicant@example.edu',
      password: 'StrongPassword123!',
      requestedAcademicRank: AcademicRank.phd,
    );
    expect(reg.ok, isTrue);
    expect(appState.accountState, AccountState.emailUnverified);

    final loginRes = await appState.signIn(
      email: 'applicant@example.edu',
      password: 'StrongPassword123!',
    );
    expect(loginRes.ok, isFalse);
    expect(loginRes.nextState, AccountState.approvalPending);
    expect(appState.isWorkspaceUnlocked, isFalse);

    appState.dispose();
  });

  testWidgets(
      'Unauthorized member never sees Group Admin or role self-grant shortcuts and gets Access Denied',
      (tester) async {
    final storage = MemorySessionStorage(
      initialServerUrl: 'https://wtmg.example.edu',
      initialToken: 'member-token',
    );
    final client = MockClient((req) async {
      final member = _userJson(
        id: 'u-mtech',
        name: 'Standard Member',
        email: 'member@example.edu',
        rank: 'mtech',
      );
      if (req.url.path == '/api/auth/me') {
        return http.Response(
          jsonEncode({'user': member, 'groupDetails': const {}}),
          200,
        );
      }
      if (req.url.path == '/api/workspace/sync') {
        return http.Response(
          jsonEncode({
            'currentUser': member,
            'groupDetails': const {},
            'users': [member],
            'categories': const [],
            'projects': const [],
            'lists': const [],
            'tasks': const [],
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final appState = AppState(
      sessionStorage: storage,
      apiClient: WtmgApiClient(httpClient: client),
    );
    await appState.bootstrapSession();

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      WtmgApp(appState: appState, bootstrapOnStart: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('Grant Owner Role'), findsNothing);
    expect(find.text('Grant Developer Role'), findsNothing);
    expect(find.text('Grant Category Admin Role'), findsNothing);

    await tester.tap(find.text('Workspace'));
    await tester.pumpAndSettle();

    expect(find.text('Group Admin'), findsNothing);
    expect(find.text('Account & Access'), findsNothing);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Group Admin'), findsNothing);

    // Direct route navigation to Group Admin still enforces Access Denied.
    Navigator.of(tester.element(find.text('Account'))).pushNamed(RouteNames.admin);
    await tester.pumpAndSettle();
    expect(find.text('Access Denied'), findsOneWidget);
    expect(find.text('Grant Owner Role'), findsNothing);

    appState.dispose();
  });
}
