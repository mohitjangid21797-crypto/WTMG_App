import 'package:material_ui/material_ui.dart';
import 'academic_rank.dart';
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

  bool get hasAnyAdminRole => adminRoles.isNotEmpty;

  bool hasAdminRole(AdminRole role) => adminRoles.contains(role);

  AppUser copyWith({
    String? displayName,
    String? emailPlaceholder,
    AcademicRank? academicRank,
    List<AdminRole>? adminRoles,
    Color? avatarColor,
    List<String>? supervisorIds,
    List<String>? coSupervisorIds,
    List<String>? mentorIds,
    String? researchFocus,
  }) {
    return AppUser(
      id: id,
      displayName: displayName ?? this.displayName,
      emailPlaceholder: emailPlaceholder ?? this.emailPlaceholder,
      academicRank: academicRank ?? this.academicRank,
      adminRoles: adminRoles ?? this.adminRoles,
      avatarColor: avatarColor ?? this.avatarColor,
      supervisorIds: supervisorIds ?? this.supervisorIds,
      coSupervisorIds: coSupervisorIds ?? this.coSupervisorIds,
      mentorIds: mentorIds ?? this.mentorIds,
      researchFocus: researchFocus ?? this.researchFocus,
    );
  }
}
