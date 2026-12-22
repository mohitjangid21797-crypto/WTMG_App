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
    this.userId = '',
    this.approvedRank,
    this.decidedBy,
    this.mobileNumber = '',
    this.assignedApproverLabel = '',
  });

  final String id;
  final String displayName;
  final String emailPlaceholder;
  final AcademicRank requestedRank;
  final String requestedSupervisorId;
  final String submittedAtLabel;
  final String note;
  final String status;
  final String userId;
  final AcademicRank? approvedRank;
  final String? decidedBy;
  final String mobileNumber;
  final String assignedApproverLabel;

  DemoPendingApproval copyWith({
    String? status,
    AcademicRank? approvedRank,
    String? decidedBy,
    String? mobileNumber,
    String? assignedApproverLabel,
  }) {
    return DemoPendingApproval(
      id: id,
      displayName: displayName,
      emailPlaceholder: emailPlaceholder,
      requestedRank: requestedRank,
      requestedSupervisorId: requestedSupervisorId,
      submittedAtLabel: submittedAtLabel,
      note: note,
      status: status ?? this.status,
      userId: userId,
      approvedRank: approvedRank ?? this.approvedRank,
      decidedBy: decidedBy ?? this.decidedBy,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      assignedApproverLabel:
          assignedApproverLabel ?? this.assignedApproverLabel,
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
    this.workspaceEmail = '',
  });

  final String groupName;
  final String institution;
  final String department;
  final String policySummary;
  final bool seniorVisibilityDefault;
  final bool requireApprovalForNewMembers;
  final String workspaceEmail;

  DemoGroupDetails copyWith({
    String? groupName,
    String? institution,
    String? department,
    String? policySummary,
    bool? seniorVisibilityDefault,
    bool? requireApprovalForNewMembers,
    String? workspaceEmail,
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
      workspaceEmail: workspaceEmail ?? this.workspaceEmail,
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
  static const List<DemoPendingApproval> initialApprovals = [];

  static const DemoGroupDetails initialGroupDetails = DemoGroupDetails(
    groupName: '',
    institution: '',
    department: '',
    policySummary:
        'Personal lists stay private unless explicitly shared. Work lists may allow visibility to senior academic ranks and direct supervisors. Admin roles manage group settings and categories without automatically exposing someone else\'s personal or restricted work.',
    seniorVisibilityDefault: true,
    requireApprovalForNewMembers: true,
  );

  static const List<DemoAppRelease> releases = [];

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
