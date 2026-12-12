import 'package:flutter/foundation.dart';
import '../data/demo/demo_data.dart';
import '../data/demo/demo_users.dart';
import '../data/models/academic_rank.dart';
import '../data/models/admin_role.dart';
import '../data/models/app_user.dart';

class DemoUserState extends ChangeNotifier {
  List<AppUser> _users = List<AppUser>.from(DemoUsers.initialUsers);
  String _currentUserId = 'usr-priya';
  List<DemoPendingApproval> _approvals =
      List<DemoPendingApproval>.from(DemoData.initialApprovals);
  DemoGroupDetails _groupDetails = DemoData.initialGroupDetails;

  List<AppUser> get users => List<AppUser>.unmodifiable(_users);

  Map<String, AppUser> get usersById => {
        for (final user in _users) user.id: user,
      };

  AppUser get currentUser =>
      usersById[_currentUserId] ?? _users.first;

  List<DemoPendingApproval> get approvals =>
      List<DemoPendingApproval>.unmodifiable(_approvals);

  DemoGroupDetails get groupDetails => _groupDetails;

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

  void resolveApproval(String approvalId, String status) {
    _approvals = _approvals
        .map((a) => a.id == approvalId ? a.copyWith(status: status) : a)
        .toList();
    notifyListeners();
  }

  void updateGroupDetails(DemoGroupDetails next) {
    _groupDetails = next;
    notifyListeners();
  }

  void reset() {
    _users = List<AppUser>.from(DemoUsers.initialUsers);
    _currentUserId = 'usr-priya';
    _approvals = List<DemoPendingApproval>.from(DemoData.initialApprovals);
    _groupDetails = DemoData.initialGroupDetails;
    notifyListeners();
  }
}
