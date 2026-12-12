import {
  ACADEMIC_RANK_SENIORITY,
  AcademicRank,
  AdminRole,
  AppUser,
  Project,
  Task,
  WorkList,
} from './models/types';

export function isSeniorAcademicRank(rank: AcademicRank): boolean {
  return ACADEMIC_RANK_SENIORITY[rank] >= ACADEMIC_RANK_SENIORITY[AcademicRank.Postdoc];
}

export function isSupervisorOf(viewer: AppUser, targetOwner: AppUser | undefined): boolean {
  if (!targetOwner) return false;
  return (
    targetOwner.supervisorIds.includes(viewer.id) ||
    targetOwner.coSupervisorIds.includes(viewer.id) ||
    targetOwner.mentorIds.includes(viewer.id)
  );
}

export function canViewProject(project: Project, viewer: AppUser | null | undefined): boolean {
  if (!viewer) return false;
  if (project.visibleToWholeGroup) return true;
  if (project.ownerId === viewer.id) return true;
  if (project.members.some((m) => m.userId === viewer.id)) return true;
  if (viewer.academicRank === AcademicRank.Professor) return true;
  return false;
}

export function canViewList(
  list: WorkList,
  viewer: AppUser | null | undefined,
  usersById: Record<string, AppUser>,
  projectsById: Record<string, Project>,
): boolean {
  if (!viewer) return false;
  if (list.ownerId === viewer.id) return true;
  if (list.sharedWithUserIds.includes(viewer.id)) return true;

  // Personal lists are strictly private unless explicitly shared.
  if (list.type === 'personal') {
    return false;
  }

  // Work lists: visible to project participants if linked to a project
  if (list.projectId) {
    const project = projectsById[list.projectId];
    if (project && canViewProject(project, viewer)) {
      return true;
    }
  }

  // Work lists may be visible to more senior members / supervisors per group policy
  if (list.seniorVisibilityEnabled) {
    const owner = usersById[list.ownerId];
    if (isSeniorAcademicRank(viewer.academicRank) || isSupervisorOf(viewer, owner)) {
      return true;
    }
  }

  return false;
}

export function isTaskParticipant(task: Task, userId: string): boolean {
  return (
    task.ownerId === userId ||
    task.assigneeIds.includes(userId) ||
    task.collaboratorIds.includes(userId) ||
    task.reviewerIds.includes(userId) ||
    task.watcherIds.includes(userId)
  );
}

export function canViewTask(
  task: Task,
  viewer: AppUser | null | undefined,
  listsById: Record<string, WorkList>,
  usersById: Record<string, AppUser>,
  projectsById: Record<string, Project>,
): boolean {
  if (!viewer) return false;
  if (isTaskParticipant(task, viewer.id)) return true;

  // Restricted tasks are only visible to direct participants.
  if (task.restricted) {
    return false;
  }

  const list = listsById[task.listId];
  if (list && canViewList(list, viewer, usersById, projectsById)) {
    return true;
  }

  if (task.projectId) {
    const project = projectsById[task.projectId];
    if (project && canViewProject(project, viewer)) {
      return true;
    }
  }

  return false;
}

export function hasAnyAdminRole(user: AppUser | null | undefined): boolean {
  return Boolean(user && user.adminRoles.length > 0);
}

export function hasAdminRole(user: AppUser | null | undefined, role: AdminRole): boolean {
  return Boolean(user && user.adminRoles.includes(role));
}
