import { normalizeEmail, type ServerConfig } from '../config.ts';

export type AcademicRankKey =
  | 'professor'
  | 'postdoc'
  | 'phd'
  | 'mtech'
  | 'projectStudent'
  | 'intern'
  | 'other';

export type AccountStatus =
  | 'pending_verification'
  | 'pending_approval'
  | 'active'
  | 'rejected'
  | 'deactivated';

export type ApprovalStatus = 'pending' | 'approved' | 'rejected';

export interface DbUserRecord {
  id: string;
  displayName: string;
  email: string;
  normalizedEmail: string;
  passwordHash: string;
  requestedAcademicRank: AcademicRankKey;
  approvedAcademicRank: AcademicRankKey;
  accountStatus: AccountStatus;
  approvalStatus: ApprovalStatus;
  emailVerified: boolean;
  emailVerifiedAt: string | null;
  isOwner: boolean;
  isDeveloper: boolean;
  researchFocus: string;
  supervisorIds: string[];
  coSupervisorIds: string[];
  mentorIds: string[];
  mobileNumber: string;
  avatarColor: number;
  approvedBy: string | null;
  approvedAt: string | null;
  rejectedBy: string | null;
  rejectedAt: string | null;
  deactivatedBy: string | null;
  deactivatedAt: string | null;
  createdAt: string;
  updatedAt: string;
}

export interface ServerCapabilities {
  isOwner: boolean;
  isDeveloper: boolean;
  isCategoryAdmin: boolean;
  categoryAdminReason: string | null;
  adminRoles: ('owner' | 'developer' | 'categoryAdmin')[];
}

const VALID_RANKS: Record<string, AcademicRankKey> = {
  professor: 'professor',
  postdoc: 'postdoc',
  phd: 'phd',
  phd_scholar: 'phd',
  mtech: 'mtech',
  projectstudent: 'projectStudent',
  project_student: 'projectStudent',
  intern: 'intern',
  other: 'other',
};

export function normalizeAcademicRank(raw: unknown): AcademicRankKey {
  if (typeof raw !== 'string') return 'other';
  const cleaned = raw.trim().toLowerCase().replace(/[\s-]+/g, '');
  if (cleaned in VALID_RANKS) return VALID_RANKS[cleaned];
  if (raw.trim() === 'projectStudent') return 'projectStudent';
  return 'other';
}

export function rankSeniorityLevel(rank: AcademicRankKey): number {
  switch (rank) {
    case 'professor':
      return 7;
    case 'postdoc':
      return 6;
    case 'phd':
      return 5;
    case 'mtech':
      return 4;
    case 'projectStudent':
      return 3;
    case 'intern':
      return 2;
    case 'other':
      return 1;
  }
}

export function isSeniorAcademicRank(rank: AcademicRankKey): boolean {
  return rankSeniorityLevel(rank) >= rankSeniorityLevel('postdoc');
}

export function isAllowlistedOwner(
  email: string,
  emailVerified: boolean,
  accountStatus: AccountStatus,
  config: ServerConfig,
): boolean {
  if (!emailVerified || accountStatus !== 'active') return false;
  return config.ownerAllowlist.has(normalizeEmail(email));
}

export function isAllowlistedDeveloper(
  email: string,
  emailVerified: boolean,
  accountStatus: AccountStatus,
  config: ServerConfig,
): boolean {
  if (!emailVerified || accountStatus !== 'active') return false;
  return config.developerAllowlist.has(normalizeEmail(email));
}

/**
 * Single server policy evaluation for Category Admin and privileged roles.
 * Client-supplied `isCategoryAdmin`, `isOwner`, `isDeveloper`, `adminRoles`
 * are never trusted or read here.
 */
export function deriveServerCapabilities(
  user: Pick<
    DbUserRecord,
    'normalizedEmail' | 'emailVerified' | 'accountStatus' | 'approvalStatus' | 'approvedAcademicRank'
  >,
  config: ServerConfig,
): ServerCapabilities {
  const activeVerifiedApproved =
    user.accountStatus === 'active' &&
    user.emailVerified === true &&
    user.approvalStatus === 'approved';

  const isOwner =
    activeVerifiedApproved &&
    config.ownerAllowlist.has(normalizeEmail(user.normalizedEmail));

  const isDeveloper =
    activeVerifiedApproved &&
    config.developerAllowlist.has(normalizeEmail(user.normalizedEmail));

  const normalizedApprovedRank = user.approvedAcademicRank.trim().toLowerCase();
  const rankQualifiesForCategoryAdmin =
    activeVerifiedApproved && config.categoryAdminRanks.has(normalizedApprovedRank);

  const isCategoryAdmin = isOwner || isDeveloper || rankQualifiesForCategoryAdmin;

  let categoryAdminReason: string | null = null;
  if (isOwner) {
    categoryAdminReason = 'Derived from verified Owner capability';
  } else if (isDeveloper) {
    categoryAdminReason = 'Derived from verified Developer capability';
  } else if (rankQualifiesForCategoryAdmin) {
    categoryAdminReason = 'Derived from approved PhD Scholar academic rank';
  }

  const adminRoles: ('owner' | 'developer' | 'categoryAdmin')[] = [];
  if (isOwner) adminRoles.push('owner');
  if (isDeveloper) adminRoles.push('developer');
  if (isCategoryAdmin) adminRoles.push('categoryAdmin');

  return {
    isOwner,
    isDeveloper,
    isCategoryAdmin,
    categoryAdminReason,
    adminRoles,
  };
}

const FORBIDDEN_CLIENT_FIELDS = [
  'isOwner',
  'is_owner',
  'isDeveloper',
  'is_developer',
  'isCategoryAdmin',
  'is_category_admin',
  'adminRoles',
  'admin_roles',
  'accountStatus',
  'account_status',
  'approvalStatus',
  'approval_status',
  'emailVerified',
  'email_verified',
  'approvedAcademicRank',
  'approved_academic_rank',
  'approverEmail',
  'approver_email',
  'approverEmails',
  'approver_emails',
  'approverId',
  'approver_id',
  'approverLabel',
  'approver_label',
  'assignedApproverEmails',
  'assigned_approver_emails',
  'roleApproverMap',
  'role_approver_map',
];

export function findForbiddenPrivilegeFields(
  body: unknown,
  options: { allowApprovedAcademicRank?: boolean } = {},
): string[] {
  if (!body || typeof body !== 'object') return [];
  const record = body as Record<string, unknown>;
  return FORBIDDEN_CLIENT_FIELDS.filter((field) => {
    if (
      options.allowApprovedAcademicRank &&
      (field === 'approvedAcademicRank' || field === 'approved_academic_rank')
    ) {
      return false;
    }
    return Object.prototype.hasOwnProperty.call(record, field);
  });
}

export function serializeUserForClient(user: DbUserRecord, config: ServerConfig) {
  const caps = deriveServerCapabilities(user, config);
  return {
    id: user.id,
    displayName: user.displayName,
    email: user.email,
    requestedAcademicRank: user.requestedAcademicRank,
    approvedAcademicRank: user.approvedAcademicRank,
    accountStatus: user.accountStatus,
    approvalStatus: user.approvalStatus,
    emailVerified: user.emailVerified,
    isOwner: caps.isOwner,
    isDeveloper: caps.isDeveloper,
    isCategoryAdmin: caps.isCategoryAdmin,
    categoryAdminReason: caps.categoryAdminReason,
    adminRoles: caps.adminRoles,
    researchFocus: user.researchFocus,
    mobileNumber: user.mobileNumber,
    supervisorIds: user.supervisorIds,
    coSupervisorIds: user.coSupervisorIds,
    mentorIds: user.mentorIds,
    avatarColor: user.avatarColor,
    createdAt: user.createdAt,
  };
}

// Server-side resource visibility enforcement matching WTMG rules
export interface ProjectVisibilityItem {
  id: string;
  ownerId: string;
  visibleToWholeGroup: boolean;
  members: { userId: string; role: string }[];
}

export interface ListVisibilityItem {
  id: string;
  ownerId: string;
  type: 'personal' | 'work';
  projectId: string | null;
  sharedWithUserIds: string[];
  seniorVisibilityEnabled: boolean;
}

export interface TaskVisibilityItem {
  id: string;
  ownerId: string;
  listId: string;
  projectId: string | null;
  assigneeIds: string[];
  collaboratorIds: string[];
  reviewerIds: string[];
  watcherIds: string[];
  restricted: boolean;
}

export function isSupervisorOf(viewerId: string, owner?: DbUserRecord): boolean {
  if (!owner) return false;
  return (
    owner.supervisorIds.includes(viewerId) ||
    owner.coSupervisorIds.includes(viewerId) ||
    owner.mentorIds.includes(viewerId)
  );
}

export function canViewProjectServer(project: ProjectVisibilityItem, viewer: DbUserRecord): boolean {
  if (project.visibleToWholeGroup) return true;
  if (project.ownerId === viewer.id) return true;
  if (project.members.some((m) => m.userId === viewer.id)) return true;
  if (viewer.approvedAcademicRank === 'professor') return true;
  return false;
}

export function canViewListServer(
  list: ListVisibilityItem,
  viewer: DbUserRecord,
  usersById: Map<string, DbUserRecord>,
  projectsById: Map<string, ProjectVisibilityItem>,
): boolean {
  if (list.ownerId === viewer.id) return true;
  if (list.sharedWithUserIds.includes(viewer.id)) return true;
  if (list.type === 'personal') return false;

  if (list.projectId) {
    const project = projectsById.get(list.projectId);
    if (project && canViewProjectServer(project, viewer)) return true;
  }

  if (list.seniorVisibilityEnabled) {
    const owner = usersById.get(list.ownerId);
    if (isSeniorAcademicRank(viewer.approvedAcademicRank) || isSupervisorOf(viewer.id, owner)) {
      return true;
    }
  }
  return false;
}

export function canViewTaskServer(
  task: TaskVisibilityItem,
  viewer: DbUserRecord,
  listsById: Map<string, ListVisibilityItem>,
  usersById: Map<string, DbUserRecord>,
  projectsById: Map<string, ProjectVisibilityItem>,
): boolean {
  const isParticipant =
    task.ownerId === viewer.id ||
    task.assigneeIds.includes(viewer.id) ||
    task.collaboratorIds.includes(viewer.id) ||
    task.reviewerIds.includes(viewer.id) ||
    task.watcherIds.includes(viewer.id);
  if (isParticipant) return true;
  if (task.restricted) return false;

  const list = listsById.get(task.listId);
  if (list && canViewListServer(list, viewer, usersById, projectsById)) return true;

  if (task.projectId) {
    const project = projectsById.get(task.projectId);
    if (project && canViewProjectServer(project, viewer)) return true;
  }
  return false;
}
