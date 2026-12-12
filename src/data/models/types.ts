export enum AcademicRank {
  Professor = 'professor',
  Postdoc = 'postdoc',
  PhD = 'phd',
  MTech = 'mtech',
  ProjectStudent = 'project_student',
  Intern = 'intern',
  Other = 'other',
}

export const ACADEMIC_RANK_LABELS: Record<AcademicRank, string> = {
  [AcademicRank.Professor]: 'Professor / Group Head',
  [AcademicRank.Postdoc]: 'Postdoctoral Researcher',
  [AcademicRank.PhD]: 'PhD Scholar',
  [AcademicRank.MTech]: 'M.Tech Scholar',
  [AcademicRank.ProjectStudent]: 'Project Student',
  [AcademicRank.Intern]: 'Intern',
  [AcademicRank.Other]: 'Other member',
};

export const ACADEMIC_RANK_SENIORITY: Record<AcademicRank, number> = {
  [AcademicRank.Professor]: 7,
  [AcademicRank.Postdoc]: 6,
  [AcademicRank.PhD]: 5,
  [AcademicRank.MTech]: 4,
  [AcademicRank.ProjectStudent]: 3,
  [AcademicRank.Intern]: 2,
  [AcademicRank.Other]: 1,
};

export enum AdminRole {
  Owner = 'owner',
  Developer = 'developer',
  CategoryAdmin = 'category_admin',
}

export const ADMIN_ROLE_LABELS: Record<AdminRole, string> = {
  [AdminRole.Owner]: 'Owner',
  [AdminRole.Developer]: 'Developer',
  [AdminRole.CategoryAdmin]: 'Category admin',
};

export type TaskStatus = 'todo' | 'in_progress' | 'in_review' | 'done' | 'blocked';

export const TASK_STATUS_LABELS: Record<TaskStatus, string> = {
  todo: 'To Do',
  in_progress: 'In Progress',
  in_review: 'In Review',
  done: 'Done',
  blocked: 'Blocked',
};

export type TaskPriority = 'low' | 'medium' | 'high' | 'urgent';

export const TASK_PRIORITY_LABELS: Record<TaskPriority, string> = {
  low: 'Low',
  medium: 'Medium',
  high: 'High',
  urgent: 'Urgent',
};

export type ReviewDecision = 'pending' | 'approved' | 'changes_requested' | 'rejected';

export const REVIEW_DECISION_LABELS: Record<ReviewDecision, string> = {
  pending: 'Awaiting Review',
  approved: 'Approved',
  changes_requested: 'Changes Requested',
  rejected: 'Rejected',
};

export interface AppUser {
  id: string;
  displayName: string;
  emailPlaceholder: string;
  academicRank: AcademicRank;
  adminRoles: AdminRole[];
  avatarColor: string;
  initials: string;
  researchFocus: string;
  supervisorIds: string[];
  coSupervisorIds: string[];
  mentorIds: string[];
}

export interface Category {
  id: string;
  name: string;
  iconLabel: string;
  displayColor: string;
  description: string;
}

export interface ListTemplate {
  id: string;
  name: string;
  description: string;
  defaultType: 'personal' | 'work';
  categoryId: string;
  sampleTaskTitles: string[];
}

export interface WorkList {
  id: string;
  name: string;
  description: string;
  type: 'personal' | 'work';
  ownerId: string;
  categoryId: string;
  projectId?: string;
  visibilityLabel: string;
  sharedWithUserIds: string[];
  seniorVisibilityEnabled: boolean;
}

export type ProjectMemberRole = 'manager' | 'member' | 'viewer';

export interface ProjectMember {
  userId: string;
  role: ProjectMemberRole;
}

export interface Project {
  id: string;
  name: string;
  description: string;
  ownerId: string;
  startDate: string;
  dueDate: string;
  progress: number;
  visibleToWholeGroup: boolean;
  visibilityLabel: string;
  members: ProjectMember[];
  status: 'active' | 'planning' | 'completed';
}

export interface Subtask {
  id: string;
  title: string;
  completed: boolean;
}

export interface DemoAttachment {
  id: string;
  fileName: string;
  fileSizeLabel: string;
  uploadedById: string;
  uploadedAt: string;
}

export interface TaskComment {
  id: string;
  taskId: string;
  authorId: string;
  text: string;
  createdAt: string;
  kind: 'comment' | 'activity';
}

export interface Task {
  id: string;
  title: string;
  description: string;
  listId: string;
  projectId?: string;
  ownerId: string;
  status: TaskStatus;
  priority: TaskPriority;
  categoryId: string;
  startDate: string;
  dueDate: string;
  dueTime: string;
  assigneeIds: string[];
  collaboratorIds: string[];
  reviewerIds: string[];
  watcherIds: string[];
  subtasks: Subtask[];
  dependencyIds: string[];
  restricted: boolean;
  progress: number;
  reviewDecision: ReviewDecision;
  reviewNotes?: string;
  attachments: DemoAttachment[];
  updatedAt: string;
}

export type NotificationType = 'assignment' | 'review' | 'deadline' | 'comment' | 'system_demo';

export interface AppNotification {
  id: string;
  title: string;
  message: string;
  type: NotificationType;
  timestamp: string;
  read: boolean;
  targetType?: 'task' | 'project' | 'list' | 'admin';
  targetId?: string;
}

export interface NotificationPreferences {
  assignments: boolean;
  reviews: boolean;
  deadlines: boolean;
  comments: boolean;
  quietHoursEnabled: boolean;
  quietHoursStart: string;
  quietHoursEnd: string;
  dailySummaryTime: string;
  hideDetailsOnLockScreen: boolean;
}

export interface PendingApprovalRequest {
  id: string;
  displayName: string;
  emailPlaceholder: string;
  requestedRank: AcademicRank;
  requestedSupervisorId?: string;
  submittedAt: string;
  note: string;
  status: 'pending' | 'approved' | 'declined';
}

export interface DemoGroupDetails {
  groupName: string;
  institution: string;
  department: string;
  policySummary: string;
  seniorVisibilityDefault: boolean;
  requireApprovalForNewMembers: boolean;
}

export interface DemoAppRelease {
  version: string;
  releasedAt: string;
  channel: 'stable' | 'beta';
  notes: string[];
}

export type AppRoute =
  | 'home'
  | 'my-tasks'
  | 'lists'
  | 'list-detail'
  | 'task-detail'
  | 'projects'
  | 'project-detail'
  | 'calendar'
  | 'timeline'
  | 'team'
  | 'profile'
  | 'search'
  | 'reports'
  | 'notifications'
  | 'notification-settings'
  | 'settings'
  | 'admin'
  | 'auth-demo';
