import {
  ACADEMIC_RANK_SENIORITY,
  AcademicRank,
  AdminRole,
  AppUser,
  Project,
  Task,
  WorkList,
} from './models/types';

/**
 * Simulated client-side visibility rules for WTMG demo data.
 *
 * TODO(security): Real authorization and visibility filtering MUST be enforced
 * by the WTMG server and PostgreSQL row-level policies. Client-side checks here
 * are strictly for interactive UI preview in this frontend demo.
 */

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

export function canViewProject(project: Project, viewer: AppUser): boolean {
  if (project.visibleToWholeGroup) return true;
  if (project.ownerId === viewer.id) return true;
  if (project.members.some((m) => m.userId === viewer.id)) return true;
  if (viewer.academicRank === AcademicRank.Professor) return true;
  return false;
}

export function canViewList(
  list: WorkList,
  viewer: AppUser,
  usersById: Record<string, AppUser>,
  projectsById: Record<string, Project>,
): boolean {
  if (list.ownerId === viewer.id) return true;
  if (list.sharedWithUserIds.includes(viewer.id)) return true;

  // Personal lists are strictly private unless explicitly shared.
  // Admin roles do NOT expose someone else's personal list.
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
  viewer: AppUser,
  listsById: Record<string, WorkList>,
  usersById: Record<string, AppUser>,
  projectsById: Record<string, Project>,
): boolean {
  if (isTaskParticipant(task, viewer.id)) return true;

  // Restricted tasks are only visible to direct participants.
  // Admin roles and academic seniority do NOT bypass restricted tasks.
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

export function hasAnyAdminRole(user: AppUser): boolean {
  return user.adminRoles.length > 0;
}

export function hasAdminRole(user: AppUser, role: AdminRole): boolean {
  return user.adminRoles.includes(role);
}
