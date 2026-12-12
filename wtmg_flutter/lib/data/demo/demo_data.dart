import '../models/academic_rank.dart';
import '../models/app_user.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/work_list.dart';

class DemoPendingApproval {
  const DemoPendingApproval({
    required this.id,
    required this.displayName,
    required this.emailPlaceholder,
    required this.requestedRank,
    required this.requestedSupervisorId,
    required this.submittedAtLabel,
    required this.note,
    required this.status,
  });

  final String id;
  final String displayName;
  final String emailPlaceholder;
  final AcademicRank requestedRank;
  final String requestedSupervisorId;
  final String submittedAtLabel;
  final String note;
  final String status; // 'pending' | 'approved' | 'declined'

  DemoPendingApproval copyWith({String? status}) {
    return DemoPendingApproval(
      id: id,
      displayName: displayName,
      emailPlaceholder: emailPlaceholder,
      requestedRank: requestedRank,
      requestedSupervisorId: requestedSupervisorId,
      submittedAtLabel: submittedAtLabel,
      note: note,
      status: status ?? this.status,
    );
  }
}

class DemoGroupDetails {
  const DemoGroupDetails({
    required this.groupName,
    required this.institution,
    required this.department,
    required this.policySummary,
    required this.seniorVisibilityDefault,
    required this.requireApprovalForNewMembers,
  });

  final String groupName;
  final String institution;
  final String department;
  final String policySummary;
  final bool seniorVisibilityDefault;
  final bool requireApprovalForNewMembers;

  DemoGroupDetails copyWith({
    String? groupName,
    String? institution,
    String? department,
    String? policySummary,
    bool? seniorVisibilityDefault,
    bool? requireApprovalForNewMembers,
  }) {
    return DemoGroupDetails(
      groupName: groupName ?? this.groupName,
      institution: institution ?? this.institution,
      department: department ?? this.department,
      policySummary: policySummary ?? this.policySummary,
      seniorVisibilityDefault:
          seniorVisibilityDefault ?? this.seniorVisibilityDefault,
      requireApprovalForNewMembers:
          requireApprovalForNewMembers ?? this.requireApprovalForNewMembers,
    );
  }
}

class DemoAppRelease {
  const DemoAppRelease({
    required this.version,
    required this.releasedAt,
    required this.channel,
    required this.notes,
  });

  final String version;
  final String releasedAt;
  final String channel;
  final List<String> notes;
}

class DemoData {
  static const List<DemoPendingApproval> initialApprovals = [
    DemoPendingApproval(
      id: 'apr-1',
      displayName: 'Sneha Patil',
      emailPlaceholder: 'sneha.patil@wtmg-demo.edu',
      requestedRank: AcademicRank.mtech,
      requestedSupervisorId: 'usr-meera',
      submittedAtLabel: '2026-12-11 14:20',
      note:
          'Joining Water Resources Engineering thesis cohort for Monsoon 2027 runoff modeling.',
      status: 'pending',
    ),
    DemoPendingApproval(
      id: 'apr-2',
      displayName: 'Vikram Rao',
      emailPlaceholder: 'vikram.rao@wtmg-demo.edu',
      requestedRank: AcademicRank.intern,
      requestedSupervisorId: 'usr-arjun',
      submittedAtLabel: '2026-12-10 17:05',
      note: 'Winter research intern working on rain-gauge QA notebooks.',
      status: 'pending',
    ),
  ];

  static const DemoGroupDetails initialGroupDetails = DemoGroupDetails(
    groupName: 'WTMG — Water & Catchment Modeling Research Group',
    institution: 'Institute of Water Resources & Environmental Systems (Demo)',
    department: 'Department of Civil & Hydrological Engineering',
    policySummary:
        'Personal lists stay private unless explicitly shared. Work lists may allow visibility to senior academic ranks and direct supervisors. Admin roles manage group settings and categories without automatically exposing someone else\'s personal or restricted work.',
    seniorVisibilityDefault: true,
    requireApprovalForNewMembers: true,
  );

  static const List<DemoAppRelease> releases = [
    DemoAppRelease(
      version: '0.9.0-demo',
      releasedAt: '2026-12-12',
      channel: 'Frontend Demo',
      notes: [
        'Material 3 responsive phone and tablet workspace',
        'Simulated academic rank & separate admin role preview',
        'Local task, list, subtask, review, and comment interactions',
      ],
    ),
    DemoAppRelease(
      version: '0.8.2-beta',
      releasedAt: '2026-11-24',
      channel: 'Internal Prototype',
      notes: [
        'Restricted-task visibility indicator and attachment demo rows',
        'List templates for field sampling and manuscript submission',
      ],
    ),
  ];

  /// Simulated client-side visibility rules for demo purposes only.
  /// TODO(security): Replace with server-enforced authorization and PostgreSQL RLS.
  static bool isSupervisorOf(AppUser viewer, AppUser? owner) {
    if (owner == null) return false;
    return owner.supervisorIds.contains(viewer.id) ||
        owner.coSupervisorIds.contains(viewer.id) ||
        owner.mentorIds.contains(viewer.id);
  }

  static bool canViewProject(Project project, AppUser viewer) {
    if (project.visibleToWholeGroup) return true;
    if (project.ownerId == viewer.id) return true;
    if (project.members.any((m) => m.userId == viewer.id)) return true;
    if (viewer.academicRank == AcademicRank.professor) return true;
    return false;
  }

  static bool canViewList(
    WorkList list,
    AppUser viewer,
    Map<String, AppUser> usersById,
    Map<String, Project> projectsById,
  ) {
    if (list.ownerId == viewer.id) return true;
    if (list.sharedWithUserIds.contains(viewer.id)) return true;

    // Personal lists are private unless explicitly shared.
    // Admin roles do NOT expose personal lists.
    if (list.type == WorkListType.personal) return false;

    if (list.projectId != null) {
      final project = projectsById[list.projectId];
      if (project != null && canViewProject(project, viewer)) return true;
    }

    if (list.seniorVisibilityEnabled) {
      final owner = usersById[list.ownerId];
      if (viewer.academicRank.isSeniorRole || isSupervisorOf(viewer, owner)) {
        return true;
      }
    }

    return false;
  }

  static bool isTaskParticipant(Task task, String userId) {
    return task.ownerId == userId ||
        task.assigneeIds.contains(userId) ||
        task.collaboratorIds.contains(userId) ||
        task.reviewerIds.contains(userId) ||
        task.watcherIds.contains(userId);
  }

  static bool canViewTask(
    Task task,
    AppUser viewer,
    Map<String, WorkList> listsById,
    Map<String, AppUser> usersById,
    Map<String, Project> projectsById,
  ) {
    if (isTaskParticipant(task, viewer.id)) return true;

    // Restricted tasks have limited visibility even from admins or senior ranks.
    if (task.restricted) return false;

    final list = listsById[task.listId];
    if (list != null && canViewList(list, viewer, usersById, projectsById)) {
      return true;
    }

    if (task.projectId != null) {
      final project = projectsById[task.projectId];
      if (project != null && canViewProject(project, viewer)) return true;
    }

    return false;
  }
}
