import 'package:material_ui/material_ui.dart';
import '../data/demo/demo_data.dart';
import '../data/demo/demo_users.dart';
import '../data/models/academic_rank.dart';
import '../data/models/account_status.dart';
import '../data/models/admin_role.dart';
import '../data/models/app_user.dart';

class DemoUserState extends ChangeNotifier {
  static const List<Color> avatarPalette = [
    Color(0xFF1D4ED8),
    Color(0xFF0F766E),
    Color(0xFF4338CA),
    Color(0xFFB45309),
    Color(0xFF0369A1),
    Color(0xFF7C2D12),
    Color(0xFF6D28D9),
    Color(0xFF15803D),
  ];

  static const AppUser _emptyFallbackUser = AppUser(
    id: '',
    displayName: 'Guest',
    emailPlaceholder: '',
    academicRank: AcademicRank.other,
    adminRoles: [],
    avatarColor: Color(0xFF1D4ED8),
    supervisorIds: [],
    accountStatus: AccountState.signedOut,
    approvalStatus: ApprovalDecisionStatus.pending,
    emailVerified: false,
  );

  List<AppUser> _users = List<AppUser>.from(DemoUsers.initialUsers);
  String _currentUserId = '';
  List<DemoPendingApproval> _approvals =
      List<DemoPendingApproval>.from(DemoData.initialApprovals);
  DemoGroupDetails _groupDetails = DemoData.initialGroupDetails;

  bool get hasUsers => _users.isNotEmpty;

  List<AppUser> get users => List<AppUser>.unmodifiable(_users);

  Map<String, AppUser> get usersById => {
        for (final user in _users) user.id: user,
      };

  AppUser? get currentUserOrNull {
    if (_users.isEmpty) return null;
    if (_currentUserId.isEmpty) return _users.first;
    return usersById[_currentUserId] ?? _users.first;
  }

  AppUser get currentUser => currentUserOrNull ?? _emptyFallbackUser;

  List<DemoPendingApproval> get approvals =>
      List<DemoPendingApproval>.unmodifiable(_approvals);

  DemoGroupDetails get groupDetails => _groupDetails;

  /// Initializes an offline device-only workspace.
  /// Never grants Owner or Developer roles locally; those remain strictly
  /// server-allowlisted and server-verified.
  void initializeLocalWorkspace({
    required String displayName,
    required String email,
    required AcademicRank academicRank,
    required String researchFocus,
    required String groupName,
    required String institution,
    required String department,
  }) {
    final id = 'usr-local-${DateTime.now().millisecondsSinceEpoch}';
    final member = AppUser(
      id: id,
      displayName: displayName.trim(),
      emailPlaceholder: email.trim().toLowerCase(),
      academicRank: academicRank,
      requestedAcademicRank: academicRank,
      adminRoles: const [],
      avatarColor: avatarPalette.first,
      supervisorIds: const [],
      researchFocus: researchFocus.trim(),
      accountStatus: AccountState.approved,
      approvalStatus: ApprovalDecisionStatus.approved,
      emailVerified: false,
      isOwner: false,
      isDeveloper: false,
      isCategoryAdmin: false,
    );
    _users = [member];
    _currentUserId = id;
    _approvals = const [];
    _groupDetails = _groupDetails.copyWith(
      groupName: groupName.trim().isEmpty
          ? '${member.displayName}\'s Research Workspace'
          : groupName.trim(),
      institution: institution.trim(),
      department: department.trim(),
    );
    notifyListeners();
  }

  /// Initializes a local-only, unauthenticated demo user for exploring the
  /// dashboard without a configured workspace server.
  /// Never marks the user as verified/approved and never grants admin roles.
  void initializeDemoUser({
    String? displayName,
    String? email,
    AcademicRank? academicRank,
  }) {
    final cleanedEmail = (email ?? '').trim().toLowerCase();
    final effectiveEmail =
        cleanedEmail.isNotEmpty ? cleanedEmail : 'demo.researcher@local.demo';

    final cleanedName = (displayName ?? '').trim();
    final derivedFromEmail = cleanedEmail.contains('@')
        ? cleanedEmail
            .split('@')
            .first
            .split(RegExp(r'[._\-+]+'))
            .where((part) => part.isNotEmpty)
            .map((part) => part[0].toUpperCase() + part.substring(1))
            .join(' ')
        : '';
    final effectiveName = cleanedName.isNotEmpty
        ? cleanedName
        : (derivedFromEmail.isNotEmpty ? derivedFromEmail : 'Demo Researcher');

    final effectiveRank = academicRank ?? AcademicRank.other;
    const id = 'usr-demo-local';

    final demoUser = AppUser(
      id: id,
      displayName: effectiveName,
      emailPlaceholder: effectiveEmail,
      academicRank: effectiveRank,
      requestedAcademicRank: effectiveRank,
      adminRoles: const [],
      avatarColor: avatarPalette.first,
      supervisorIds: const [],
      researchFocus: 'Local demo preview (unauthenticated)',
      accountStatus: AccountState.signedOut,
      approvalStatus: ApprovalDecisionStatus.pending,
      emailVerified: false,
      isOwner: false,
      isDeveloper: false,
      isCategoryAdmin: false,
    );

    _users = [demoUser];
    _currentUserId = id;
    _approvals = const [];
    _groupDetails = DemoData.initialGroupDetails.copyWith(
      groupName: 'Demo Workspace (Local)',
      institution: 'Local Preview',
      department: 'No workspace server connected',
      workspaceEmail: '',
    );
    notifyListeners();
  }

  /// Applies the authenticated server user and active directory snapshot.
  void applyServerUserSession({
    required AppUser currentUser,
    List<AppUser>? directoryUsers,
    DemoGroupDetails? groupDetails,
  }) {
    if (directoryUsers != null && directoryUsers.isNotEmpty) {
      final map = <String, AppUser>{
        for (final u in directoryUsers) u.id: u,
      };
      map[currentUser.id] = currentUser;
      _users = map.values.toList();
    } else {
      final existingIdx = _users.indexWhere((u) => u.id == currentUser.id);
      if (existingIdx >= 0) {
        final next = List<AppUser>.from(_users);
        next[existingIdx] = currentUser;
        _users = next;
      } else {
        _users = [currentUser, ..._users];
      }
    }
    _currentUserId = currentUser.id;
    if (groupDetails != null) {
      _groupDetails = groupDetails;
    }
    notifyListeners();
  }

  AppUser addLocalDirectoryMember({
    required String displayName,
    required String email,
    required AcademicRank academicRank,
    String researchFocus = '',
    List<String> supervisorIds = const [],
    List<String> coSupervisorIds = const [],
    List<String> mentorIds = const [],
  }) {
    final id = 'usr-${DateTime.now().millisecondsSinceEpoch}';
    final color = avatarPalette[_users.length % avatarPalette.length];
    final member = AppUser(
      id: id,
      displayName: displayName.trim(),
      emailPlaceholder: email.trim().toLowerCase(),
      academicRank: academicRank,
      requestedAcademicRank: academicRank,
      adminRoles: const [],
      avatarColor: color,
      supervisorIds: supervisorIds,
      coSupervisorIds: coSupervisorIds,
      mentorIds: mentorIds,
      researchFocus: researchFocus.trim(),
      isOwner: false,
      isDeveloper: false,
      isCategoryAdmin: false,
    );
    _users = [..._users, member];
    if (_currentUserId.isEmpty) {
      _currentUserId = id;
    }
    notifyListeners();
    return member;
  }

  void updateCurrentUserProfile({String? displayName, String? researchFocus}) {
    _users = _users.map((u) {
      if (u.id != _currentUserId) return u;
      return u.copyWith(
        displayName: displayName ?? u.displayName,
        researchFocus: researchFocus ?? u.researchFocus,
      );
    }).toList();
    notifyListeners();
  }

  void updateLocalDirectoryMember(
    String userId, {
    required String displayName,
    required String email,
    String? researchFocus,
    List<String>? supervisorIds,
  }) {
    _users = _users.map((u) {
      if (u.id != userId) return u;
      return u.copyWith(
        displayName: displayName.trim().isEmpty ? u.displayName : displayName.trim(),
        emailPlaceholder:
            email.trim().isEmpty ? u.emailPlaceholder : email.trim().toLowerCase(),
        researchFocus: researchFocus?.trim() ?? u.researchFocus,
        supervisorIds: supervisorIds ?? u.supervisorIds,
      );
    }).toList();
    notifyListeners();
  }

  void removeLocalDirectoryMember(String userId) {
    if (userId == _currentUserId) return;
    _users = _users
        .where((u) => u.id != userId)
        .map((u) => u.copyWith(
              supervisorIds:
                  u.supervisorIds.where((id) => id != userId).toList(),
              coSupervisorIds:
                  u.coSupervisorIds.where((id) => id != userId).toList(),
              mentorIds: u.mentorIds.where((id) => id != userId).toList(),
            ))
        .toList();
    notifyListeners();
  }

  void upsertUserFromServer(AppUser updated) {
    final idx = _users.indexWhere((u) => u.id == updated.id);
    if (idx >= 0) {
      final next = List<AppUser>.from(_users);
      next[idx] = updated;
      _users = next;
    } else {
      _users = [..._users, updated];
    }
    notifyListeners();
  }

  void setUsersFromServer(List<AppUser> serverUsers) {
    final map = <String, AppUser>{
      for (final u in serverUsers) u.id: u,
    };
    final active = currentUserOrNull;
    if (active != null && active.id.isNotEmpty && !map.containsKey(active.id)) {
      map[active.id] = active;
    }
    _users = map.values.toList();
    notifyListeners();
  }

  void setApprovals(List<DemoPendingApproval> nextApprovals) {
    _approvals = List<DemoPendingApproval>.from(nextApprovals);
    notifyListeners();
  }

  void updateMemberApprovedRankLocally(
    String userId, {
    required AcademicRank rank,
    List<String>? supervisorIds,
    List<String>? coSupervisorIds,
    List<String>? mentorIds,
  }) {
    _users = _users.map((u) {
      if (u.id != userId) return u;
      // Preserve existing Owner/Developer flags; never escalate them client-side.
      final nextCatAdmin = u.isOwner ||
          u.isDeveloper ||
          (rank == AcademicRank.phd &&
              u.emailVerified &&
              u.accountStatus == AccountState.approved);
      final roles = <AdminRole>{
        if (u.isOwner) AdminRole.owner,
        if (u.isDeveloper) AdminRole.developer,
        if (nextCatAdmin) AdminRole.categoryAdmin,
      }.toList();
      return u.copyWith(
        academicRank: rank,
        adminRoles: roles,
        isCategoryAdmin: nextCatAdmin,
        supervisorIds: supervisorIds ?? u.supervisorIds,
        coSupervisorIds: coSupervisorIds ?? u.coSupervisorIds,
        mentorIds: mentorIds ?? u.mentorIds,
      );
    }).toList();
    notifyListeners();
  }

  void updateGroupDetails(DemoGroupDetails next) {
    _groupDetails = next;
    notifyListeners();
  }

  void replaceState({
    required List<AppUser> users,
    required String currentUserId,
    required List<DemoPendingApproval> approvals,
    required DemoGroupDetails groupDetails,
  }) {
    _users = users;
    _currentUserId = currentUserId;
    _approvals = approvals;
    _groupDetails = groupDetails;
    notifyListeners();
  }

  void clearSessionUsers() {
    _users = const [];
    _currentUserId = '';
    _approvals = const [];
    notifyListeners();
  }

  void reset() {
    _users = List<AppUser>.from(DemoUsers.initialUsers);
    _currentUserId = '';
    _approvals = List<DemoPendingApproval>.from(DemoData.initialApprovals);
    _groupDetails = DemoData.initialGroupDetails;
    notifyListeners();
  }
}
