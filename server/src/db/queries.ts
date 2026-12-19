import { normalizeEmail, type ServerConfig } from '../config.ts';
import {
  deriveServerCapabilities,
  isAllowlistedDeveloper,
  isAllowlistedOwner,
  normalizeAcademicRank,
  type AcademicRankKey,
  type AccountStatus,
  type ApprovalStatus,
  type DbUserRecord,
  type ListVisibilityItem,
  type ProjectVisibilityItem,
  type ServerCapabilities,
  type TaskVisibilityItem,
} from '../policy/rolePolicy.ts';
import { generateId, generateOpaqueToken, hashToken } from '../security/crypto.ts';
import type { MailService } from '../services/mailService.ts';
import type { SqlClient } from './database.ts';

export interface AuthenticatedContext {
  sessionId: string;
  user: DbUserRecord;
  capabilities: ServerCapabilities;
}

function asBool(val: unknown): boolean {
  return val === true || val === 1 || val === '1' || val === 'true';
}

function parseJsonArray<T = string>(raw: unknown): T[] {
  if (Array.isArray(raw)) return raw as T[];
  if (typeof raw !== 'string' || !raw.trim()) return [];
  try {
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? (parsed as T[]) : [];
  } catch {
    return [];
  }
}

export function rowToUser(row: Record<string, unknown>): DbUserRecord {
  return {
    id: String(row.id),
    displayName: String(row.display_name || ''),
    email: String(row.email || ''),
    normalizedEmail: normalizeEmail(String(row.normalized_email || row.email || '')),
    passwordHash: String(row.password_hash || ''),
    requestedAcademicRank: normalizeAcademicRank(row.requested_academic_rank),
    approvedAcademicRank: normalizeAcademicRank(row.approved_academic_rank),
    accountStatus: (row.account_status as AccountStatus) || 'pending_verification',
    approvalStatus: (row.approval_status as ApprovalStatus) || 'pending',
    emailVerified: asBool(row.email_verified),
    emailVerifiedAt: row.email_verified_at ? String(row.email_verified_at) : null,
    isOwner: asBool(row.is_owner),
    isDeveloper: asBool(row.is_developer),
    researchFocus: String(row.research_focus || ''),
    supervisorIds: parseJsonArray<string>(row.supervisor_ids_json),
    coSupervisorIds: parseJsonArray<string>(row.co_supervisor_ids_json),
    mentorIds: parseJsonArray<string>(row.mentor_ids_json),
    avatarColor: Number(row.avatar_color ?? 0xFF1D4ED8),
    approvedBy: row.approved_by ? String(row.approved_by) : null,
    approvedAt: row.approved_at ? String(row.approved_at) : null,
    rejectedBy: row.rejected_by ? String(row.rejected_by) : null,
    rejectedAt: row.rejected_at ? String(row.rejected_at) : null,
    deactivatedBy: row.deactivated_by ? String(row.deactivated_by) : null,
    deactivatedAt: row.deactivated_at ? String(row.deactivated_at) : null,
    createdAt: String(row.created_at || new Date().toISOString()),
    updatedAt: String(row.updated_at || new Date().toISOString()),
  };
}

export async function recordAuditLog(
  db: SqlClient,
  entry: {
    actorUserId?: string | null;
    targetUserId?: string | null;
    eventType: string;
    details?: Record<string, unknown>;
  },
): Promise<void> {
  await db.execute(
    `INSERT INTO audit_logs (id, actor_user_id, target_user_id, event_type, details_json, created_at)
     VALUES ($1, $2, $3, $4, $5, $6)`,
    [
      generateId('aud'),
      entry.actorUserId ?? null,
      entry.targetUserId ?? null,
      entry.eventType,
      JSON.stringify(entry.details ?? {}),
      new Date().toISOString(),
    ],
  );
}

export async function findUserByEmail(
  db: SqlClient,
  email: string,
): Promise<DbUserRecord | null> {
  const normalized = normalizeEmail(email);
  const rows = await db.query(
    `SELECT * FROM users WHERE normalized_email = $1 LIMIT 1`,
    [normalized],
  );
  return rows.length > 0 ? rowToUser(rows[0]) : null;
}

export async function findUserById(
  db: SqlClient,
  id: string,
): Promise<DbUserRecord | null> {
  const rows = await db.query(`SELECT * FROM users WHERE id = $1 LIMIT 1`, [id]);
  return rows.length > 0 ? rowToUser(rows[0]) : null;
}

export async function getAllUsers(db: SqlClient): Promise<DbUserRecord[]> {
  const rows = await db.query(`SELECT * FROM users ORDER BY created_at ASC`);
  return rows.map(rowToUser);
}

export async function getGroupDetails(db: SqlClient) {
  const rows = await db.query(`SELECT * FROM group_details WHERE id = 'default' LIMIT 1`);
  if (rows.length === 0) {
    const now = new Date().toISOString();
    const defaults = {
      groupName: 'WTMG Research Group',
      institution: 'IIT Roorkee',
      department: 'Water Resources Development & Management',
      policySummary:
        'Personal lists stay private unless explicitly shared. Work lists may allow visibility to senior academic ranks and direct supervisors. Admin capabilities are strictly server-enforced.',
      seniorVisibilityDefault: true,
      requireApprovalForNewMembers: true,
    };
    await db.execute(
      `INSERT INTO group_details (id, group_name, institution, department, policy_summary, senior_visibility_default, require_approval_for_new_members, updated_at)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8)`,
      [
        'default',
        defaults.groupName,
        defaults.institution,
        defaults.department,
        defaults.policySummary,
        defaults.seniorVisibilityDefault,
        defaults.requireApprovalForNewMembers,
        now,
      ],
    );
    return defaults;
  }
  const r = rows[0];
  return {
    groupName: String(r.group_name || 'WTMG Research Group'),
    institution: String(r.institution || ''),
    department: String(r.department || ''),
    policySummary: String(r.policy_summary || ''),
    seniorVisibilityDefault: asBool(r.senior_visibility_default),
    requireApprovalForNewMembers: asBool(r.require_approval_for_new_members),
  };
}

export async function createSession(
  db: SqlClient,
  userId: string,
  ttlHours: number,
): Promise<{ token: string; expiresAt: string; sessionId: string }> {
  const token = generateOpaqueToken();
  const tokenHash = hashToken(token);
  const now = new Date();
  const expiresAt = new Date(now.getTime() + ttlHours * 3600 * 1000).toISOString();
  const sessionId = generateId('ses');
  await db.execute(
    `INSERT INTO sessions (id, user_id, token_hash, expires_at, revoked_at, created_at, last_seen_at)
     VALUES ($1, $2, $3, $4, $5, $6, $7)`,
    [sessionId, userId, tokenHash, expiresAt, null, now.toISOString(), now.toISOString()],
  );
  return { token, expiresAt, sessionId };
}

export async function revokeSessionByToken(
  db: SqlClient,
  rawToken: string,
): Promise<string | null> {
  const tokenHash = hashToken(rawToken);
  const rows = await db.query<{ id: string; user_id: string }>(
    `SELECT id, user_id FROM sessions WHERE token_hash = $1 LIMIT 1`,
    [tokenHash],
  );
  if (rows.length === 0) return null;
  await db.execute(`UPDATE sessions SET revoked_at = $1 WHERE id = $2`, [
    new Date().toISOString(),
    rows[0].id,
  ]);
  return String(rows[0].user_id);
}

export async function revokeAllUserSessions(
  db: SqlClient,
  userId: string,
  exceptSessionId?: string,
): Promise<void> {
  const now = new Date().toISOString();
  if (exceptSessionId) {
    await db.execute(
      `UPDATE sessions SET revoked_at = $1 WHERE user_id = $2 AND id <> $3 AND revoked_at IS NULL`,
      [now, userId, exceptSessionId],
    );
  } else {
    await db.execute(
      `UPDATE sessions SET revoked_at = $1 WHERE user_id = $2 AND revoked_at IS NULL`,
      [now, userId],
    );
  }
}

export type SessionCheckResult =
  | { ok: true; context: AuthenticatedContext }
  | { ok: false; statusCode: number; code: string; message: string };

export async function authenticateBearerToken(
  db: SqlClient,
  config: ServerConfig,
  authHeader: string | undefined,
): Promise<SessionCheckResult> {
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return {
      ok: false,
      statusCode: 401,
      code: 'UNAUTHENTICATED',
      message: 'Authentication token required.',
    };
  }
  const rawToken = authHeader.slice('Bearer '.length).trim();
  if (!rawToken) {
    return {
      ok: false,
      statusCode: 401,
      code: 'UNAUTHENTICATED',
      message: 'Authentication token required.',
    };
  }

  const tokenHash = hashToken(rawToken);
  const sesRows = await db.query<{
    id: string;
    user_id: string;
    expires_at: string;
    revoked_at: string | null;
  }>(`SELECT id, user_id, expires_at, revoked_at FROM sessions WHERE token_hash = $1 LIMIT 1`, [
    tokenHash,
  ]);

  if (sesRows.length === 0) {
    return {
      ok: false,
      statusCode: 401,
      code: 'SESSION_EXPIRED',
      message: 'Session is invalid or expired. Please sign in again.',
    };
  }

  const ses = sesRows[0];
  if (ses.revoked_at || new Date(ses.expires_at).getTime() <= Date.now()) {
    return {
      ok: false,
      statusCode: 401,
      code: 'SESSION_EXPIRED',
      message: 'Session expired or revoked. Please sign in again.',
    };
  }

  const user = await findUserById(db, String(ses.user_id));
  if (!user) {
    return {
      ok: false,
      statusCode: 401,
      code: 'SESSION_EXPIRED',
      message: 'Account no longer exists.',
    };
  }

  if (!user.emailVerified || user.accountStatus === 'pending_verification') {
    return {
      ok: false,
      statusCode: 403,
      code: 'EMAIL_UNVERIFIED',
      message: 'Please verify your institutional email address first.',
    };
  }
  if (user.accountStatus === 'pending_approval' || user.approvalStatus === 'pending') {
    return {
      ok: false,
      statusCode: 403,
      code: 'APPROVAL_PENDING',
      message: 'Your registration is awaiting Owner or Developer approval.',
    };
  }
  if (user.accountStatus === 'rejected' || user.approvalStatus === 'rejected') {
    return {
      ok: false,
      statusCode: 403,
      code: 'ACCOUNT_REJECTED',
      message: 'This registration request was declined.',
    };
  }
  if (user.accountStatus === 'deactivated') {
    return {
      ok: false,
      statusCode: 403,
      code: 'ACCOUNT_DEACTIVATED',
      message: 'This account has been deactivated by a workspace Owner.',
    };
  }

  await db.execute(`UPDATE sessions SET last_seen_at = $1 WHERE id = $2`, [
    new Date().toISOString(),
    String(ses.id),
  ]);

  const capabilities = deriveServerCapabilities(user, config);
  return {
    ok: true,
    context: {
      sessionId: String(ses.id),
      user,
      capabilities,
    },
  };
}

export async function expirePendingApprovalRequests(db: SqlClient): Promise<void> {
  const now = new Date().toISOString();
  const expired = await db.query<{ id: string; user_id: string }>(
    `SELECT id, user_id FROM approval_requests WHERE status = 'pending' AND expires_at <= $1`,
    [now],
  );
  for (const req of expired) {
    await db.execute(`UPDATE approval_requests SET status = 'expired' WHERE id = $1`, [req.id]);
    await recordAuditLog(db, {
      targetUserId: String(req.user_id),
      eventType: 'approval_expired',
      details: { approvalRequestId: req.id },
    });
  }
}

export async function createVerificationToken(
  db: SqlClient,
  userId: string,
  purpose: 'verify_email' | 'change_email' | 'password_reset',
  targetEmail: string,
  ttlHours: number,
): Promise<string> {
  const now = new Date();
  await db.execute(
    `UPDATE verification_tokens SET used_at = $1 WHERE user_id = $2 AND purpose = $3 AND used_at IS NULL`,
    [now.toISOString(), userId, purpose],
  );
  const rawToken = generateOpaqueToken();
  const expiresAt = new Date(now.getTime() + ttlHours * 3600 * 1000).toISOString();
  await db.execute(
    `INSERT INTO verification_tokens (id, user_id, purpose, target_email, token_hash, expires_at, used_at, created_at)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8)`,
    [
      generateId('vtok'),
      userId,
      purpose,
      normalizeEmail(targetEmail),
      hashToken(rawToken),
      expiresAt,
      null,
      now.toISOString(),
    ],
  );
  return rawToken;
}

export async function ensurePendingApprovalAndNotify(
  db: SqlClient,
  config: ServerConfig,
  mailService: MailService,
  user: DbUserRecord,
  requestedSupervisorId = '',
  note = '',
): Promise<{ approvalRequestId: string; rawActionToken: string }> {
  const existing = await db.query<{ id: string }>(
    `SELECT id FROM approval_requests WHERE user_id = $1 AND status = 'pending' LIMIT 1`,
    [user.id],
  );
  const now = new Date();
  const expiresAt = new Date(now.getTime() + config.approvalLinkTtlHours * 3600 * 1000).toISOString();
  let approvalRequestId: string;

  if (existing.length > 0) {
    approvalRequestId = String(existing[0].id);
  } else {
    approvalRequestId = generateId('apr');
    await db.execute(
      `INSERT INTO approval_requests (id, user_id, display_name, normalized_email, requested_academic_rank, approved_academic_rank, requested_supervisor_id, note, status, decided_by, decided_at, expires_at, created_at)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13)`,
      [
        approvalRequestId,
        user.id,
        user.displayName,
        user.normalizedEmail,
        user.requestedAcademicRank,
        null,
        requestedSupervisorId,
        note,
        'pending',
        null,
        null,
        expiresAt,
        now.toISOString(),
      ],
    );
  }

  // Create short-lived single-use approval action link token
  const rawActionToken = generateOpaqueToken();
  await db.execute(
    `INSERT INTO approval_action_tokens (id, approval_request_id, token_hash, expires_at, used_at, used_by, created_at)
     VALUES ($1, $2, $3, $4, $5, $6, $7)`,
    [
      generateId('aat'),
      approvalRequestId,
      hashToken(rawActionToken),
      expiresAt,
      null,
      null,
      now.toISOString(),
    ],
  );

  // Notify verified active allowlisted Owners & Developers
  const allUsers = await getAllUsers(db);
  const recipients = new Set<string>();
  for (const u of allUsers) {
    if (
      u.approvalStatus === 'approved' &&
      (isAllowlistedOwner(u.normalizedEmail, u.emailVerified, u.accountStatus, config) ||
        isAllowlistedDeveloper(u.normalizedEmail, u.emailVerified, u.accountStatus, config))
    ) {
      recipients.add(u.normalizedEmail);
    }
  }
  // Also notify configured allowlisted Owner & Developer addresses directly if desired for bootstrap visibility
  for (const ownerEmail of config.ownerAllowlist) recipients.add(ownerEmail);
  for (const devEmail of config.developerAllowlist) recipients.add(devEmail);

  const reviewUrl = `${config.publicBaseUrl}/api/admin/approval-links/${encodeURIComponent(rawActionToken)}`;
  await mailService.send({
    to: Array.from(recipients),
    subject: `[WTMG] Registration awaiting approval: ${user.displayName}`,
    text:
      `A new WTMG registration has verified its email and is awaiting Owner/Developer approval:\n\n` +
      `Name: ${user.displayName}\n` +
      `Email: ${user.normalizedEmail}\n` +
      `Requested academic role: ${user.requestedAcademicRank}\n` +
      (note ? `Note: ${note}\n` : '') +
      `\nReview & confirm in Group Admin or open this confirmation link (requires Owner/Developer sign-in, GET does not auto-approve):\n${reviewUrl}\n`,
  });

  return { approvalRequestId, rawActionToken };
}

export async function countActiveVerifiedOwners(
  db: SqlClient,
  config: ServerConfig,
  excludeUserId?: string,
): Promise<number> {
  const users = await getAllUsers(db);
  let count = 0;
  for (const u of users) {
    if (excludeUserId && u.id === excludeUserId) continue;
    if (
      u.approvalStatus === 'approved' &&
      isAllowlistedOwner(u.normalizedEmail, u.emailVerified, u.accountStatus, config)
    ) {
      count += 1;
    }
  }
  return count;
}

export async function loadProjectsForVisibility(db: SqlClient): Promise<
  (ProjectVisibilityItem & {
    name: string;
    description: string;
    startDate: string;
    dueDate: string;
    progress: number;
    visibilityLabel: string;
  })[]
> {
  const rows = await db.query(`SELECT * FROM projects ORDER BY created_at DESC`);
  return rows.map((r) => ({
    id: String(r.id),
    name: String(r.name || ''),
    description: String(r.description || ''),
    ownerId: String(r.owner_id),
    startDate: String(r.start_date),
    dueDate: String(r.due_date),
    progress: Number(r.progress ?? 0),
    visibleToWholeGroup: asBool(r.visible_to_whole_group),
    visibilityLabel: String(r.visibility_label || ''),
    members: parseJsonArray<{ userId: string; role: string }>(r.members_json),
  }));
}

export async function loadListsForVisibility(db: SqlClient): Promise<
  (ListVisibilityItem & {
    name: string;
    description: string;
    categoryId: string;
    visibilityLabel: string;
  })[]
> {
  const rows = await db.query(`SELECT * FROM work_lists ORDER BY created_at DESC`);
  return rows.map((r) => ({
    id: String(r.id),
    name: String(r.name || ''),
    description: String(r.description || ''),
    type: String(r.type) === 'personal' ? 'personal' : 'work',
    ownerId: String(r.owner_id),
    categoryId: String(r.category_id || ''),
    projectId: r.project_id ? String(r.project_id) : null,
    visibilityLabel: String(r.visibility_label || ''),
    sharedWithUserIds: parseJsonArray<string>(r.shared_with_user_ids_json),
    seniorVisibilityEnabled: asBool(r.senior_visibility_enabled),
  }));
}

export async function loadTasksForVisibility(db: SqlClient): Promise<
  (TaskVisibilityItem & {
    title: string;
    description: string;
    status: string;
    priority: string;
    categoryId: string;
    startDate: string;
    dueDate: string;
    dueTimeLabel: string;
    dependencyIds: string[];
    progress: number;
    reviewDecision: string;
    reviewNotes: string | null;
  })[]
> {
  const rows = await db.query(`SELECT * FROM tasks ORDER BY due_date ASC`);
  return rows.map((r) => ({
    id: String(r.id),
    title: String(r.title || ''),
    description: String(r.description || ''),
    listId: String(r.list_id || ''),
    projectId: r.project_id ? String(r.project_id) : null,
    ownerId: String(r.owner_id),
    status: String(r.status || 'todo'),
    priority: String(r.priority || 'medium'),
    categoryId: String(r.category_id || ''),
    startDate: String(r.start_date),
    dueDate: String(r.due_date),
    dueTimeLabel: String(r.due_time_label || '17:00'),
    assigneeIds: parseJsonArray<string>(r.assignee_ids_json),
    collaboratorIds: parseJsonArray<string>(r.collaborator_ids_json),
    reviewerIds: parseJsonArray<string>(r.reviewer_ids_json),
    watcherIds: parseJsonArray<string>(r.watcher_ids_json),
    dependencyIds: parseJsonArray<string>(r.dependency_ids_json),
    restricted: asBool(r.restricted),
    progress: Number(r.progress ?? 0),
    reviewDecision: String(r.review_decision || 'pending'),
    reviewNotes: r.review_notes ? String(r.review_notes) : null,
  }));
}
