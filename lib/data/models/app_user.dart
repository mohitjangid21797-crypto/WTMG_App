import 'package:material_ui/material_ui.dart';
import 'academic_rank.dart';
import 'account_status.dart';
import 'admin_role.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.displayName,
    required this.emailPlaceholder,
    required this.academicRank,
    required this.adminRoles,
    required this.avatarColor,
    required this.supervisorIds,
    this.coSupervisorIds = const [],
    this.mentorIds = const [],
    this.researchFocus = '',
    this.mobileNumber = '',
    this.requestedAcademicRank,
    this.accountStatus = AccountState.approved,
    this.approvalStatus = ApprovalDecisionStatus.approved,
    this.emailVerified = true,
    this.isOwner = false,
    this.isDeveloper = false,
    this.isCategoryAdmin = false,
    this.categoryAdminReason,
  });

  final String id;
  final String displayName;
  final String emailPlaceholder;
  final AcademicRank academicRank;
  final List<AdminRole> adminRoles;
  final Color avatarColor;
  final List<String> supervisorIds;
  final List<String> coSupervisorIds;
  final List<String> mentorIds;
  final String researchFocus;
  final String mobileNumber;

  // Server-authoritative fields
  final AcademicRank? requestedAcademicRank;
  final AccountState accountStatus;
  final ApprovalDecisionStatus approvalStatus;
  final bool emailVerified;
  final bool isOwner;
  final bool isDeveloper;
  final bool isCategoryAdmin;
  final String? categoryAdminReason;

  String get initials {
    final parts = displayName
        .replaceAll('Prof.', '')
        .replaceAll('Dr.', '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  List<AdminRole> get effectiveAdminRoles {
    final set = <AdminRole>{
      ...adminRoles,
      if (isOwner) AdminRole.owner,
      if (isDeveloper) AdminRole.developer,
      if (isCategoryAdmin) AdminRole.categoryAdmin,
    };
    return set.toList();
  }

  bool get hasAnyAdminRole => effectiveAdminRoles.isNotEmpty;

  bool hasAdminRole(AdminRole role) {
    switch (role) {
      case AdminRole.owner:
        return isOwner || adminRoles.contains(AdminRole.owner);
      case AdminRole.developer:
        return isDeveloper || adminRoles.contains(AdminRole.developer);
      case AdminRole.categoryAdmin:
        return isCategoryAdmin || adminRoles.contains(AdminRole.categoryAdmin);
    }
  }

  factory AppUser.fromServerJson(Map<String, dynamic> m) {
    final approvedRank = _parseRank(
      (m['approvedAcademicRank'] ?? m['academicRank']) as String?,
    );
    final requestedRank = _parseRank(
      (m['requestedAcademicRank'] ?? m['approvedAcademicRank'] ?? m['academicRank'])
          as String?,
    );
    final isOwner = m['isOwner'] as bool? ?? false;
    final isDeveloper = m['isDeveloper'] as bool? ?? false;
    final isCategoryAdmin = m['isCategoryAdmin'] as bool? ?? false;

    final roleNames = (m['adminRoles'] as List<dynamic>? ?? []).cast<String>();
    final roles = <AdminRole>{
      if (isOwner || roleNames.contains('owner')) AdminRole.owner,
      if (isDeveloper || roleNames.contains('developer')) AdminRole.developer,
      if (isCategoryAdmin || roleNames.contains('categoryAdmin'))
        AdminRole.categoryAdmin,
    }.toList();

    return AppUser(
      id: m['id'] as String? ?? '',
      displayName: m['displayName'] as String? ?? 'Member',
      emailPlaceholder:
          (m['email'] as String?) ?? (m['emailPlaceholder'] as String? ?? ''),
      academicRank: approvedRank,
      requestedAcademicRank: requestedRank,
      adminRoles: roles,
      avatarColor: Color((m['avatarColor'] as int?) ?? 0xFF0A6670),
      supervisorIds:
          (m['supervisorIds'] as List<dynamic>? ?? []).cast<String>(),
      coSupervisorIds:
          (m['coSupervisorIds'] as List<dynamic>? ?? []).cast<String>(),
      mentorIds: (m['mentorIds'] as List<dynamic>? ?? []).cast<String>(),
      researchFocus: m['researchFocus'] as String? ?? '',
      mobileNumber: (m['mobileNumber'] as String?) ??
          (m['mobile_number'] as String?) ??
          '',
      accountStatus:
          AccountState.fromServerString(m['accountStatus'] as String?),
      approvalStatus: ApprovalDecisionStatus.fromServerString(
        m['approvalStatus'] as String?,
      ),
      emailVerified: m['emailVerified'] as bool? ?? false,
      isOwner: isOwner,
      isDeveloper: isDeveloper,
      isCategoryAdmin: isCategoryAdmin,
      categoryAdminReason: m['categoryAdminReason'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'displayName': displayName,
        'emailPlaceholder': emailPlaceholder,
        'email': emailPlaceholder,
        'academicRank': academicRank.name,
        'approvedAcademicRank': academicRank.name,
        'requestedAcademicRank':
            (requestedAcademicRank ?? academicRank).name,
        'adminRoles': effectiveAdminRoles.map((r) => r.name).toList(),
        'avatarColor': avatarColor.toARGB32(),
        'supervisorIds': supervisorIds,
        'coSupervisorIds': coSupervisorIds,
        'mentorIds': mentorIds,
        'researchFocus': researchFocus,
        'mobileNumber': mobileNumber,
        'accountStatus': accountStatus.name,
        'approvalStatus': approvalStatus.wireValue,
        'emailVerified': emailVerified,
        'isOwner': isOwner,
        'isDeveloper': isDeveloper,
        'isCategoryAdmin': isCategoryAdmin,
        'categoryAdminReason': categoryAdminReason,
      };

  static AcademicRank _parseRank(String? raw) {
    final cleaned = (raw ?? '').trim().toLowerCase();
    for (final rank in AcademicRank.values) {
      if (rank.name.toLowerCase() == cleaned) return rank;
    }
    return AcademicRank.other;
  }

  AppUser copyWith({
    String? displayName,
    String? emailPlaceholder,
    AcademicRank? academicRank,
    AcademicRank? requestedAcademicRank,
    List<AdminRole>? adminRoles,
    Color? avatarColor,
    List<String>? supervisorIds,
    List<String>? coSupervisorIds,
    List<String>? mentorIds,
    String? researchFocus,
    String? mobileNumber,
    AccountState? accountStatus,
    ApprovalDecisionStatus? approvalStatus,
    bool? emailVerified,
    bool? isOwner,
    bool? isDeveloper,
    bool? isCategoryAdmin,
    String? categoryAdminReason,
  }) {
    return AppUser(
      id: id,
      displayName: displayName ?? this.displayName,
      emailPlaceholder: emailPlaceholder ?? this.emailPlaceholder,
      academicRank: academicRank ?? this.academicRank,
      requestedAcademicRank:
          requestedAcademicRank ?? this.requestedAcademicRank,
      adminRoles: adminRoles ?? this.adminRoles,
      avatarColor: avatarColor ?? this.avatarColor,
      supervisorIds: supervisorIds ?? this.supervisorIds,
      coSupervisorIds: coSupervisorIds ?? this.coSupervisorIds,
      mentorIds: mentorIds ?? this.mentorIds,
      researchFocus: researchFocus ?? this.researchFocus,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      accountStatus: accountStatus ?? this.accountStatus,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      emailVerified: emailVerified ?? this.emailVerified,
      isOwner: isOwner ?? this.isOwner,
      isDeveloper: isDeveloper ?? this.isDeveloper,
      isCategoryAdmin: isCategoryAdmin ?? this.isCategoryAdmin,
      categoryAdminReason: categoryAdminReason ?? this.categoryAdminReason,
    );
  }
}
