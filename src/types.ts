export type AcademicRankKey =
  | 'professor'
  | 'postdoc'
  | 'phd'
  | 'mtech'
  | 'projectStudent'
  | 'intern'
  | 'other';

export interface AcademicRankOption {
  key: AcademicRankKey;
  label: string;
  shortLabel: string;
  seniorityLevel: number;
}

export const ACADEMIC_RANKS: readonly AcademicRankOption[] = [
  { key: 'professor', label: 'Professor / Group Head', shortLabel: 'Professor', seniorityLevel: 7 },
  { key: 'postdoc', label: 'Postdoctoral Researcher', shortLabel: 'Postdoc', seniorityLevel: 6 },
  { key: 'phd', label: 'PhD Scholar', shortLabel: 'PhD Scholar', seniorityLevel: 5 },
  { key: 'mtech', label: 'M.Tech Scholar', shortLabel: 'M.Tech Scholar', seniorityLevel: 4 },
  { key: 'projectStudent', label: 'Project Student', shortLabel: 'Project Student', seniorityLevel: 3 },
  { key: 'intern', label: 'Intern', shortLabel: 'Intern', seniorityLevel: 2 },
  { key: 'other', label: 'Other member', shortLabel: 'Other member', seniorityLevel: 1 },
] as const;

export type TaskStatus = 'todo' | 'inProgress' | 'inReview' | 'done' | 'blocked';
export type TaskPriority = 'low' | 'medium' | 'high' | 'urgent';
export type ThemePreference = 'system' | 'light' | 'dark';
export type NavTab = 'dashboard' | 'tasks' | 'projects' | 'schedule' | 'team' | 'settings';
export type DeadlineFilter = 'all' | 'overdue' | 'today' | 'upcoming';

export const TASK_STATUS_LABELS: Record<TaskStatus, string> = {
  todo: 'To Do',
  inProgress: 'In Progress',
  inReview: 'In Review',
  done: 'Done',
  blocked: 'Blocked',
};

export const TASK_PRIORITY_LABELS: Record<TaskPriority, string> = {
  low: 'Low',
  medium: 'Medium',
  high: 'High',
  urgent: 'Urgent',
};

export interface DemoUser {
  id: string;
  displayName: string;
  email: string;
  rank: AcademicRankKey;
  initials: string;
  emailVerified: false;
  isOwner: false;
  isDeveloper: false;
  isCategoryAdmin: false;
  accountStatusLabel: 'Local Demo (Unauthenticated)';
  verificationLabel: 'Details Unverified';
}

export interface TaskItem {
  id: string;
  title: string;
  description: string;
  dueDate: string; // YYYY-MM-DD
  dueTimeLabel: string;
  status: TaskStatus;
  priority: TaskPriority;
  ownerId: string;
  assigneeName: string;
  projectName?: string;
}

export interface ProjectItem {
  id: string;
  name: string;
  description: string;
  createdAt: string;
}
