import 'package:material_ui/material_ui.dart';
import '../data/demo/demo_data.dart';
import '../data/demo/demo_users.dart';
import '../data/models/academic_rank.dart';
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
    displayName: 'New User',
    emailPlaceholder: '',
    academicRank: AcademicRank.other,
    adminRoles: [],
    avatarColor: Color(0xFF1D4ED8),
    supervisorIds: [],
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
    return usersById[_currentUserId] ?? _users.first;
  }

  AppUser get currentUser => currentUserOrNull ?? _emptyFallbackUser;

  List<DemoPendingApproval> get approvals =>
      List<DemoPendingApproval>.unmodifiable(_approvals);

  DemoGroupDetails get groupDetails => _groupDetails;

  void initializeWorkspace({
    required String displayName,
    required String email,
    required AcademicRank academicRank,
    required String researchFocus,
    required String groupName,
    required String institution,
    required String department,
  }) {
    final id = 'usr-${DateTime.now().millisecondsSinceEpoch}';
    final owner = AppUser(
      id: id,
      displayName: displayName.trim(),
      emailPlaceholder: email.trim(),
      academicRank: academicRank,
      adminRoles: const [AdminRole.owner],
      avatarColor: avatarPalette.first,
      supervisorIds: const [],
      researchFocus: researchFocus.trim(),
    );
    _users = [owner];
    _currentUserId = id;
    _groupDetails = _groupDetails.copyWith(
      groupName: groupName.trim().isEmpty
          ? '${owner.displayName}\'s Research Group'
          : groupName.trim(),
      institution: institution.trim(),
      department: department.trim(),
    );
    notifyListeners();
  }

  AppUser addMember({
    required String displayName,
    required String email,
    required AcademicRank academicRank,
    required List<AdminRole> adminRoles,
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
      emailPlaceholder: email.trim(),
      academicRank: academicRank,
      adminRoles: adminRoles,
      avatarColor: color,
      supervisorIds: supervisorIds,
      coSupervisorIds: coSupervisorIds,
      mentorIds: mentorIds,
      researchFocus: researchFocus.trim(),
    );
    _users = [..._users, member];
    if (_currentUserId.isEmpty) {
      _currentUserId = id;
    }
    notifyListeners();
    return member;
  }

  void removeMember(String userId) {
    if (_users.length <= 1) return;
    _users = _users.where((u) => u.id != userId).toList();
    if (_currentUserId == userId && _users.isNotEmpty) {
      _currentUserId = _users.first.id;
    }
    notifyListeners();
  }

  bool signInByEmail(String email) {
    final normalized = email.trim().toLowerCase();
    for (final u in _users) {
      if (u.emailPlaceholder.trim().toLowerCase() == normalized) {
        _currentUserId = u.id;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void switchCurrentUser(String userId) {
    if (_users.any((u) => u.id == userId)) {
      _currentUserId = userId;
      notifyListeners();
    }
  }

  void setCurrentUserRank(AcademicRank rank) {
    _users = _users
        .map((u) => u.id == _currentUserId ? u.copyWith(academicRank: rank) : u)
        .toList();
    notifyListeners();
  }

  void toggleCurrentUserAdminRole(AdminRole role) {
    _users = _users.map((u) {
      if (u.id != _currentUserId) return u;
      final next = List<AdminRole>.from(u.adminRoles);
      if (next.contains(role)) {
        next.remove(role);
      } else {
        next.add(role);
      }
      return u.copyWith(adminRoles: next);
    }).toList();
    notifyListeners();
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

  void updateMemberRoleAndRank(
    String userId, {
    required AcademicRank rank,
    required List<AdminRole> adminRoles,
  }) {
    _users = _users.map((u) {
      if (u.id != userId) return u;
      return u.copyWith(academicRank: rank, adminRoles: adminRoles);
    }).toList();
    notifyListeners();
  }

  DemoPendingApproval submitApprovalRequest({
    required String displayName,
    required String email,
    required AcademicRank requestedRank,
    String requestedSupervisorId = '',
    String note = '',
  }) {
    final now = DateTime.now();
    final label =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final request = DemoPendingApproval(
      id: 'apr-${now.millisecondsSinceEpoch}',
      displayName: displayName.trim(),
      emailPlaceholder: email.trim(),
      requestedRank: requestedRank,
      requestedSupervisorId: requestedSupervisorId,
      submittedAtLabel: label,
      note: note.trim(),
      status: 'pending',
    );
    _approvals = [request, ..._approvals];
    notifyListeners();
    return request;
  }

  void resolveApproval(String approvalId, String status) {
    DemoPendingApproval? target;
    _approvals = _approvals.map((a) {
      if (a.id == approvalId) {
        target = a;
        return a.copyWith(status: status);
      }
      return a;
    }).toList();

    if (status == 'approved' && target != null) {
      final exists = _users.any(
        (u) =>
            u.emailPlaceholder.trim().toLowerCase() ==
            target!.emailPlaceholder.trim().toLowerCase(),
      );
      if (!exists) {
        addMember(
          displayName: target!.displayName,
          email: target!.emailPlaceholder,
          academicRank: target!.requestedRank,
          adminRoles: const [],
          researchFocus: target!.note,
          supervisorIds: target!.requestedSupervisorId.isEmpty
              ? const []
              : [target!.requestedSupervisorId],
        );
        return;
      }
    }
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

  void reset() {
    _users = List<AppUser>.from(DemoUsers.initialUsers);
    _currentUserId = '';
    _approvals = List<DemoPendingApproval>.from(DemoData.initialApprovals);
    _groupDetails = DemoData.initialGroupDetails;
    notifyListeners();
  }
}
