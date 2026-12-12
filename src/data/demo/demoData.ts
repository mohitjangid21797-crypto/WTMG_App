import {
  AppNotification,
  AppUser,
  Category,
  DemoAppRelease,
  DemoGroupDetails,
  ListTemplate,
  NotificationPreferences,
  PendingApprovalRequest,
  Project,
  Task,
  TaskComment,
  WorkList,
} from '../models/types';

export function getTodayIso(): string {
  const now = new Date();
  const y = now.getFullYear();
  const m = String(now.getMonth() + 1).padStart(2, '0');
  const d = String(now.getDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

export function addDaysIso(days: number): string {
  const d = new Date();
  d.setDate(d.getDate() + days);
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
}

export function formatTimestamp(date: Date = new Date()): string {
  const y = date.getFullYear();
  const m = String(date.getMonth() + 1).padStart(2, '0');
  const d = String(date.getDate()).padStart(2, '0');
  const hh = String(date.getHours()).padStart(2, '0');
  const mm = String(date.getMinutes()).padStart(2, '0');
  return `${y}-${m}-${d} ${hh}:${mm}`;
}

export function computeInitials(name: string): string {
  const parts = name
    .trim()
    .split(/\s+/)
    .filter(Boolean);
  if (parts.length === 0) return '?';
  if (parts.length === 1) return parts[0].slice(0, 2).toUpperCase();
  return `${parts[0][0]}${parts[parts.length - 1][0]}`.toUpperCase();
}

export const AVATAR_PALETTE = [
  '#1D4ED8',
  '#0F766E',
  '#4338CA',
  '#B45309',
  '#0369A1',
  '#7C2D12',
  '#6D28D9',
  '#15803D',
];

export const DEMO_USERS: AppUser[] = [];

export const DEMO_CATEGORIES: Category[] = [];

export const DEMO_TEMPLATES: ListTemplate[] = [
  {
    id: 'tpl-field-campaign',
    name: 'Field Sampling Campaign',
    description: 'Standard checklist for field deployment, sensor checks, and data ingestion.',
    defaultType: 'work',
    categoryId: 'Fieldwork & Sensors',
    sampleTaskTitles: [
      'Verify sensor calibration logs',
      'Pack field sampling kits and chain-of-custody sheets',
      'Upload raw logger dumps to group archive',
    ],
  },
  {
    id: 'tpl-paper-submission',
    name: 'Journal Manuscript Submission',
    description: 'Structured sequence from internal pre-review through journal submission.',
    defaultType: 'work',
    categoryId: 'Manuscripts & Reviews',
    sampleTaskTitles: [
      'Finalize figures and captions',
      'Internal co-author review sign-off',
      'Prepare data availability statement and cover letter',
    ],
  },
  {
    id: 'tpl-personal-sprint',
    name: 'Personal Weekly Research Plan',
    description: 'Private weekly focus list for reading, drafts, and self-paced milestones.',
    defaultType: 'personal',
    categoryId: 'Research Operations',
    sampleTaskTitles: [
      'Summarize benchmark papers',
      'Prepare slides for weekly lab seminar',
    ],
  },
];

export const DEMO_PROJECTS: Project[] = [];

export const DEMO_LISTS: WorkList[] = [];

export const DEMO_TASKS: Task[] = [];

export const DEMO_COMMENTS: TaskComment[] = [];

export const DEMO_NOTIFICATIONS: AppNotification[] = [];

export const DEMO_NOTIFICATION_PREFS: NotificationPreferences = {
  assignments: true,
  reviews: true,
  deadlines: true,
  comments: true,
  quietHoursEnabled: false,
  quietHoursStart: '22:00',
  quietHoursEnd: '07:30',
  dailySummaryTime: '08:30',
  hideDetailsOnLockScreen: true,
};

export const DEMO_APPROVAL_REQUESTS: PendingApprovalRequest[] = [];

export const DEMO_GROUP_DETAILS: DemoGroupDetails = {
  groupName: '',
  institution: '',
  department: '',
  policySummary:
    'Personal lists remain private to their owners. Work lists may optionally allow read visibility for senior academic ranks and direct supervisors. Admin roles govern group configuration and categories without bypassing private or restricted task visibility.',
  seniorVisibilityDefault: true,
  requireApprovalForNewMembers: true,
};

export const DEMO_RELEASES: DemoAppRelease[] = [];
