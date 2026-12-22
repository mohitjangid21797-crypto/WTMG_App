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
  isSenior: boolean;
}

export const ACADEMIC_RANKS: AcademicRankOption[] = [
  { key: 'professor', label: 'Professor / Faculty', isSenior: true },
  { key: 'postdoc', label: 'Postdoc', isSenior: true },
  { key: 'phd', label: 'PhD Scholar', isSenior: false },
  { key: 'mtech', label: 'M.Tech Student', isSenior: false },
  { key: 'projectStudent', label: 'Project Student', isSenior: false },
  { key: 'intern', label: 'Intern', isSenior: false },
  { key: 'other', label: 'Other', isSenior: false },
];

export type TaskStatus = 'todo' | 'in_progress' | 'in_review' | 'done';
export type TaskPriority = 'low' | 'medium' | 'high' | 'urgent';

export interface WorkspaceUser {
  id: string;
  displayName: string;
  email: string;
  mobileNumber?: string;
  academicRank: AcademicRankKey;
  isDemo: boolean;
  emailVerified: boolean;
  isAdmin: boolean;
  avatarColor: string;
  initials: string;
}

export interface WorkspaceTask {
  id: string;
  title: string;
  description: string;
  status: TaskStatus;
  priority: TaskPriority;
  dueDate: string; // YYYY-MM-DD
  dueTimeLabel: string;
  assigneeId: string;
  projectLabel: string;
  categoryLabel: string;
  isRestricted?: boolean;
  reviewPending?: boolean;
}

export interface DemoTeamMember {
  id: string;
  displayName: string;
  email: string;
  academicRank: AcademicRankKey;
  color: string;
  initials: string;
  focus: string;
}

export type AppView = 'dashboard' | 'tasks' | 'calendar' | 'team';

export interface PendingNotice {
  type: 'verification' | 'pending_approval';
  email: string;
  mobileNumber?: string;
  requestedRank: AcademicRankKey;
  approverLabel: string;
  mailConfigured: boolean;
  emailSent: boolean;
  message: string;
}

export function getRankLabel(rank: AcademicRankKey): string {
  return ACADEMIC_RANKS.find((r) => r.key === rank)?.label ?? 'Other';
}

export function getInitials(name: string): string {
  const cleaned = name
    .replace(/Prof\.|Dr\./gi, '')
    .trim()
    .split(/\s+/)
    .filter(Boolean);
  if (cleaned.length === 0) return 'DU';
  if (cleaned.length === 1) return cleaned[0].slice(0, 1).toUpperCase();
  return `${cleaned[0][0]}${cleaned[cleaned.length - 1][0]}`.toUpperCase();
}
