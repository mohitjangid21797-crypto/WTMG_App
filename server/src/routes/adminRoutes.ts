import type { FastifyInstance } from 'fastify';
import type { ServerConfig } from '../config.ts';
import type { SqlClient } from '../db/database.ts';
import {
  authenticateBearerToken,
  countActiveVerifiedOwners,
  expirePendingApprovalRequests,
  findUserById,
  getAllUsers,
  getGroupDetails,
  recordAuditLog,
  revokeAllUserSessions,
  type AuthenticatedContext,
} from '../db/queries.ts';
import { reconcileExistingAccounts } from '../db/reconcileAccounts.ts';
import { isAuthorizedApproverForRequest } from '../policy/approverPolicy.ts';
import {
  deriveServerCapabilities,
  findForbiddenPrivilegeFields,
  normalizeAcademicRank,
  serializeUserForClient,
} from '../policy/rolePolicy.ts';
import { escapeHtml, generateId, hashToken, verifyPassword } from '../security/crypto.ts';
import { findUserByEmail } from '../db/queries.ts';
import type { MailService } from '../services/mailService.ts';
import { normalizeEmail } from '../config.ts';

async function requireAuth(
  request: { headers: { authorization?: string } },
  reply: { code: (s: number) => { send: (body: unknown) => unknown } },
  db: SqlClient,
  config: ServerConfig,
): Promise<AuthenticatedContext | null> {
  const res = await authenticateBearerToken(db, config, request.headers.authorization);
  if (!res.ok) {
    reply.code(res.statusCode).send({ code: res.code, message: res.message });
    return null;
  }
  return res.context;
}

function parseAssignedApproverEmails(raw: unknown): string[] {
  if (Array.isArray(raw)) return raw.map((x) => normalizeEmail(String(x))).filter(Boolean);
  if (typeof raw !== 'string' || !raw.trim()) return [];
  try {
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? parsed.map((x) => normalizeEmail(String(x))).filter(Boolean) : [];
  } catch {
    return [];
  }
}

async function applyApprovalDecision(params: {
  db: SqlClient;
  config: ServerConfig;
  mailService: MailService;
  actor: AuthenticatedContext;
  approvalRequestId: string;
  decision: 'approve' | 'reject';
  approvedRankRaw?: unknown;
}) {
  const { db, config, mailService, actor, approvalRequestId, decision, approvedRankRaw } = params;
  const rows = await db.query<{
    id: string;
    user_id: string;
    display_name: string;
    normalized_email: string;
    requested_academic_rank: string;
    assigned_approver_emails_json: string;
    status: string;
    expires_at: string;
  }>(`SELECT * FROM approval_requests WHERE id = $1 LIMIT 1`, [approvalRequestId]);

  if (rows.length === 0) {
    return { statusCode: 404, body: { code: 'NOT_FOUND', message: 'Approval request not found.' } };
  }

  const req = rows[0];
  const assignedEmails = parseAssignedApproverEmails(req.assigned_approver_emails_json);
  if (actor.user.id === String(req.user_id)) {
    await recordAuditLog(db, {
      actorUserId: actor.user.id,
      targetUserId: String(req.user_id),
      eventType: 'self_approval_blocked',
      details: { approvalRequestId: req.id, decision },
    });
    return {
      statusCode: 403,
      body: {
        code: 'SELF_APPROVAL_BLOCKED',
        message: 'Applicants cannot approve or reject their own registration request.',
      },
    };
  }
  if (
    !isAuthorizedApproverForRequest(
      actor.user.normalizedEmail,
      actor.capabilities.isOwner,
      actor.capabilities.isDeveloper,
      assignedEmails,
    )
  ) {
    return {
      statusCode: 403,
      body: {
        code: 'FORBIDDEN',
        message: 'You are not authorized to decide this approval request.',
      },
    };
  }

  if (req.status !== 'pending') {
    return {
      statusCode: 409,
      body: { code: 'ALREADY_DECIDED', message: `Approval request already ${req.status}.` },
    };
  }
  if (new Date(req.expires_at).getTime() <= Date.now()) {
    await db.execute(
      `UPDATE approval_requests SET status = 'expired' WHERE id = $1 AND status = 'pending'`,
      [req.id],
    );
    await recordAuditLog(db, {
      actorUserId: actor.user.id,
      targetUserId: String(req.user_id),
      eventType: 'approval_expired',
      details: { approvalRequestId: req.id },
    });
    return {
      statusCode: 410,
      body: { code: 'REQUEST_EXPIRED', message: 'Approval request has expired.' },
    };
  }

  const targetUser = await findUserById(db, String(req.user_id));
  if (!targetUser) {
    return { statusCode: 404, body: { code: 'USER_NOT_FOUND', message: 'Applicant not found.' } };
  }

  const now = new Date().toISOString();

  if (decision === 'approve') {
    if (!targetUser.emailVerified) {
      return {
        statusCode: 409,
        body: {
          code: 'EMAIL_UNVERIFIED',
          message: 'User must verify their institutional email before activation.',
        },
      };
    }
    const approvedRank = approvedRankRaw
      ? normalizeAcademicRank(approvedRankRaw)
      : targetUser.requestedAcademicRank;

    // Atomic transition from pending -> approved prevents concurrent double decisions
    const claimRows = await db.query<{ id: string }>(
      `UPDATE approval_requests
       SET status = 'approved', approved_academic_rank = $1, decided_by = $2, decided_at = $3
       WHERE id = $4 AND status = 'pending'
       RETURNING id`,
      [approvedRank, actor.user.id, now, req.id],
    );
    if (claimRows.length === 0) {
      return {
        statusCode: 409,
        body: { code: 'ALREADY_DECIDED', message: 'Approval request was already decided.' },
      };
    }

    // Never grant Owner or Developer on approval; allowlist rules govern those strictly.
    const nextIsOwner = config.ownerAllowlist.has(targetUser.normalizedEmail);
    const nextIsDeveloper = config.developerAllowlist.has(targetUser.normalizedEmail);

    await db.execute(
      `UPDATE users
       SET account_status = 'active',
           approval_status = 'approved',
           approved_academic_rank = $1,
           is_owner = $2,
           is_developer = $3,
           approved_by = $4,
           approved_at = $5,
           updated_at = $6
       WHERE id = $7`,
      [approvedRank, nextIsOwner, nextIsDeveloper, actor.user.id, now, now, targetUser.id],
    );

    await db.execute(
      `UPDATE approval_action_tokens SET used_at = $1, used_by = $2 WHERE approval_request_id = $3 AND used_at IS NULL`,
      [now, actor.user.id, req.id],
    );

    await recordAuditLog(db, {
      actorUserId: actor.user.id,
      targetUserId: targetUser.id,
      eventType: 'approval_approved',
      details: {
        approvalRequestId: req.id,
        requestedAcademicRank: targetUser.requestedAcademicRank,
        approvedAcademicRank: approvedRank,
      },
    });

    const mailRes = await mailService.send({
      to: [targetUser.normalizedEmail],
      subject: '[WTMG] Your group registration was approved',
      text:
        `Hello ${targetUser.displayName},\n\n` +
        `Your WTMG account has been approved by ${actor.user.displayName} with academic role "${approvedRank}".\n` +
        `You can now open the WTMG app and sign in to your workspace.\n`,
    });

    const updated = await findUserById(db, targetUser.id);
    return {
      statusCode: 200,
      body: {
        ok: true,
        status: 'approved',
        mailConfigured: mailRes.configured,
        notificationEmailSent: mailRes.delivered,
        user: updated ? serializeUserForClient(updated, config) : null,
      },
    };
  }

  const claimRows = await db.query<{ id: string }>(
    `UPDATE approval_requests
     SET status = 'rejected', decided_by = $1, decided_at = $2
     WHERE id = $3 AND status = 'pending'
     RETURNING id`,
    [actor.user.id, now, req.id],
  );
  if (claimRows.length === 0) {
    return {
      statusCode: 409,
      body: { code: 'ALREADY_DECIDED', message: 'Approval request was already decided.' },
    };
  }

  await db.execute(
    `UPDATE users
     SET account_status = 'rejected',
         approval_status = 'rejected',
         is_owner = FALSE,
         is_developer = FALSE,
         rejected_by = $1,
         rejected_at = $2,
         updated_at = $3
     WHERE id = $4`,
    [actor.user.id, now, now, targetUser.id],
  );
  await revokeAllUserSessions(db, targetUser.id);

  await db.execute(
    `UPDATE approval_action_tokens SET used_at = $1, used_by = $2 WHERE approval_request_id = $3 AND used_at IS NULL`,
    [now, actor.user.id, req.id],
  );

  await recordAuditLog(db, {
    actorUserId: actor.user.id,
    targetUserId: targetUser.id,
    eventType: 'approval_rejected',
    details: { approvalRequestId: req.id },
  });

  const mailRes = await mailService.send({
    to: [targetUser.normalizedEmail],
    subject: '[WTMG] Registration request update',
    text:
      `Hello ${targetUser.displayName},\n\n` +
      `Your WTMG group registration request was declined. Contact your research group Owner if you believe this is in error.\n`,
  });

  return {
    statusCode: 200,
    body: {
      ok: true,
      status: 'rejected',
      mailConfigured: mailRes.configured,
      notificationEmailSent: mailRes.delivered,
    },
  };
}

export function registerAdminRoutes(
  app: FastifyInstance,
  db: SqlClient,
  config: ServerConfig,
  mailService: MailService,
): void {
  // GET /api/admin/approvals (Owner or Developer)
  app.get('/api/admin/approvals', async (request, reply) => {
    const actor = await requireAuth(request, reply, db, config);
    if (!actor) return;
    if (!actor.capabilities.isOwner && !actor.capabilities.isDeveloper) {
      return reply.code(403).send({
        code: 'FORBIDDEN',
        message: 'Only verified Owners or Developers can inspect member approvals.',
      });
    }
    await expirePendingApprovalRequests(db);
    const rows = await db.query(
      `SELECT id, user_id, display_name, normalized_email, requested_academic_rank, approved_academic_rank,
              requested_supervisor_id, mobile_number, assigned_approver_label, note, status,
              decided_by, decided_at, expires_at, created_at
       FROM approval_requests ORDER BY created_at DESC`,
    );
    return reply.send({ approvals: rows });
  });

  // POST /api/admin/approvals/:id/decision (Owner or Developer)
  app.post('/api/admin/approvals/:id/decision', async (request, reply) => {
    const actor = await requireAuth(request, reply, db, config);
    if (!actor) return;
    if (!actor.capabilities.isOwner && !actor.capabilities.isDeveloper) {
      return reply.code(403).send({
        code: 'FORBIDDEN',
        message: 'Only verified Owners or Developers can approve or reject members.',
      });
    }
    const body = (request.body ?? {}) as Record<string, unknown>;
    const forbidden = findForbiddenPrivilegeFields(body, { allowApprovedAcademicRank: true });
    if (forbidden.length > 0) {
      await recordAuditLog(db, {
        actorUserId: actor.user.id,
        eventType: 'privileged_field_rejected',
        details: { route: '/api/admin/approvals/:id/decision', fields: forbidden },
      });
      return reply.code(400).send({
        code: 'PRIVILEGED_FIELDS_FORBIDDEN',
        message: `Admin approval cannot assign privileged fields directly: ${forbidden.join(', ')}`,
      });
    }

    const params = request.params as { id: string };
    const decisionRaw = String(body.decision || '').trim().toLowerCase();
    if (decisionRaw !== 'approve' && decisionRaw !== 'reject') {
      return reply.code(400).send({
        code: 'INVALID_DECISION',
        message: 'Decision must be "approve" or "reject".',
      });
    }

    const result = await applyApprovalDecision({
      db,
      config,
      mailService,
      actor,
      approvalRequestId: params.id,
      decision: decisionRaw,
      approvedRankRaw: body.approvedAcademicRank,
    });
    return reply.code(result.statusCode).send(result.body);
  });

  // GET /api/admin/approval-links/:token -> NEVER approves/rejects on GET; renders confirmation screen
  app.get('/api/admin/approval-links/:token', async (request, reply) => {
    const params = request.params as { token: string };
    const query = (request.query ?? {}) as Record<string, string | undefined>;
    const rows = await db.query<{
      id: string;
      approval_request_id: string;
      intended_action: string;
      expires_at: string;
      used_at: string | null;
      display_name: string;
      normalized_email: string;
      mobile_number: string;
      requested_academic_rank: string;
      assigned_approver_label: string;
      note: string;
      req_status: string;
    }>(
      `SELECT t.id, t.approval_request_id, t.intended_action, t.expires_at, t.used_at,
              a.display_name, a.normalized_email, a.mobile_number, a.requested_academic_rank,
              a.assigned_approver_label, a.note, a.status AS req_status
       FROM approval_action_tokens t
       JOIN approval_requests a ON a.id = t.approval_request_id
       WHERE t.token_hash = $1 LIMIT 1`,
      [hashToken(params.token)],
    );

    if (rows.length === 0) {
      return reply.code(404).send({ code: 'INVALID_LINK', message: 'Approval link not found.' });
    }
    const row = rows[0];
    if (row.used_at || row.req_status !== 'pending' || new Date(row.expires_at).getTime() <= Date.now()) {
      return reply.code(410).send({
        code: 'LINK_EXPIRED_OR_USED',
        message: 'This approval link is already used or expired.',
      });
    }

    if ((request.headers.accept || '').includes('application/json')) {
      return reply.send({
        requiresConfirmation: true,
        approvalRequestId: row.approval_request_id,
        intendedAction: row.intended_action || 'both',
        applicantName: row.display_name,
        applicantEmail: row.normalized_email,
        mobileNumber: row.mobile_number || '',
        requestedAcademicRank: row.requested_academic_rank,
        assignedApproverLabel: row.assigned_approver_label || '',
        note: row.note || '',
        expiresAt: row.expires_at,
      });
    }

    const tokenSafe = escapeHtml(params.token);
    const name = escapeHtml(String(row.display_name));
    const email = escapeHtml(String(row.normalized_email));
    const mobile = escapeHtml(String(row.mobile_number || 'Not provided'));
    const rank = escapeHtml(String(row.requested_academic_rank));
    const approverLabel = escapeHtml(String(row.assigned_approver_label || 'Workspace Owner'));
    const note = escapeHtml(String(row.note || 'None'));
    const expires = escapeHtml(String(row.expires_at));
    const requestedAction =
      row.intended_action === 'approve' || row.intended_action === 'reject'
        ? row.intended_action
        : query.action === 'reject'
          ? 'reject'
          : 'approve';

    const rankOptions = [
      ['professor', 'Professor / Faculty'],
      ['postdoc', 'Postdoc'],
      ['phd', 'PhD Scholar'],
      ['mtech', 'M.Tech Student'],
      ['projectStudent', 'Project Student'],
      ['intern', 'Intern'],
      ['other', 'Other'],
    ]
      .map(([value, label]) => {
        const selected = value === String(row.requested_academic_rank) ? ' selected' : '';
        return `<option value="${escapeHtml(value)}"${selected}>${escapeHtml(label)}</option>`;
      })
      .join('');

    const showApprove = row.intended_action !== 'reject';
    const showReject = row.intended_action !== 'approve';

    return reply.type('text/html').send(`<!doctype html>
<html><body style="font-family:Arial,Helvetica,sans-serif;max-width:560px;margin:40px auto;padding:20px;color:#111827;line-height:1.5;">
  <h2 style="margin:0 0 8px;color:#0A6670;">WTMG Approval Confirmation</h2>
  <p style="color:#475569;margin-top:0;">Assigned approver: <strong>${approverLabel}</strong></p>
  <table style="width:100%;border-collapse:collapse;background:#F8FAFC;border:1px solid #E2E8F0;margin:16px 0;">
    <tr><td style="padding:8px 12px;color:#475569;width:150px;"><strong>Applicant</strong></td><td style="padding:8px 12px;">${name}</td></tr>
    <tr><td style="padding:8px 12px;color:#475569;"><strong>Email</strong></td><td style="padding:8px 12px;">${email}</td></tr>
    <tr><td style="padding:8px 12px;color:#475569;"><strong>Mobile</strong></td><td style="padding:8px 12px;">${mobile}</td></tr>
    <tr><td style="padding:8px 12px;color:#475569;"><strong>Requested Role</strong></td><td style="padding:8px 12px;">${rank}</td></tr>
    <tr><td style="padding:8px 12px;color:#475569;"><strong>Note / Focus</strong></td><td style="padding:8px 12px;">${note}</td></tr>
    <tr><td style="padding:8px 12px;color:#475569;"><strong>Link Expires</strong></td><td style="padding:8px 12px;">${expires}</td></tr>
  </table>
  <p style="font-size:13px;color:#475569;">Opening this page does <strong>not</strong> approve or reject the request. Sign in with your authorized approver account below to confirm your decision.</p>
  <form method="post" action="/api/admin/approval-links/${tokenSafe}/web-confirm" style="border:1px solid #CBD5E1;border-radius:8px;padding:16px;background:#ffffff;">
    <div style="margin-bottom:12px;">
      <label style="display:block;font-weight:bold;margin-bottom:4px;">Approver Email</label>
      <input type="email" name="approverEmail" required style="width:100%;box-sizing:border-box;padding:9px;border:1px solid #CBD5E1;border-radius:6px;" />
    </div>
    <div style="margin-bottom:12px;">
      <label style="display:block;font-weight:bold;margin-bottom:4px;">Approver Password</label>
      <input type="password" name="approverPassword" required style="width:100%;box-sizing:border-box;padding:9px;border:1px solid #CBD5E1;border-radius:6px;" />
    </div>
    ${showApprove ? `<div style="margin-bottom:14px;">
      <label style="display:block;font-weight:bold;margin-bottom:4px;">Approved Academic Role (if approving)</label>
      <select name="approvedAcademicRank" style="width:100%;box-sizing:border-box;padding:9px;border:1px solid #CBD5E1;border-radius:6px;">${rankOptions}</select>
    </div>` : ''}
    <div style="display:flex;gap:10px;flex-wrap:wrap;">
      ${showApprove ? `<button type="submit" name="decision" value="approve" style="padding:10px 18px;font-weight:bold;border:0;border-radius:6px;background:${requestedAction === 'approve' ? '#0F766E' : '#334155'};color:#fff;cursor:pointer;">Confirm Approve</button>` : ''}
      ${showReject ? `<button type="submit" name="decision" value="reject" style="padding:10px 18px;font-weight:bold;border:0;border-radius:6px;background:${requestedAction === 'reject' ? '#B91C1C' : '#64748B'};color:#fff;cursor:pointer;">Confirm Reject</button>` : ''}
    </div>
  </form>
</body></html>`);
  });

  // POST /api/admin/approval-links/:token/web-confirm (Authenticates approver credentials on POST, single-use, blocks self-approval)
  app.post('/api/admin/approval-links/:token/web-confirm', async (request, reply) => {
    const params = request.params as { token: string };
    const body = (request.body ?? {}) as Record<string, unknown>;
    const decisionRaw = String(body.decision || '').trim().toLowerCase();
    const approverEmail = normalizeEmail(String(body.approverEmail || body.email || ''));
    const approverPassword = String(body.approverPassword || body.password || '');

    const renderHtmlResult = (statusCode: number, title: string, message: string, ok: boolean) =>
      reply.code(statusCode).type('text/html').send(`<!doctype html>
<html><body style="font-family:Arial,Helvetica,sans-serif;max-width:520px;margin:48px auto;padding:20px;color:#111827;line-height:1.5;">
  <h2 style="color:${ok ? '#0F766E' : '#B91C1C'};">${escapeHtml(title)}</h2>
  <p>${escapeHtml(message)}</p>
</body></html>`);

    if (decisionRaw !== 'approve' && decisionRaw !== 'reject') {
      return renderHtmlResult(400, 'Invalid Decision', 'Decision must be approve or reject.', false);
    }
    if (!approverEmail || !approverPassword) {
      return renderHtmlResult(401, 'Credentials Required', 'Enter your authorized approver email and password to confirm.', false);
    }

    const tokRows = await db.query<{
      id: string;
      approval_request_id: string;
      intended_action: string;
      expires_at: string;
      used_at: string | null;
    }>(`SELECT * FROM approval_action_tokens WHERE token_hash = $1 LIMIT 1`, [
      hashToken(params.token),
    ]);
    if (tokRows.length === 0) {
      return renderHtmlResult(404, 'Link Not Found', 'This approval link is invalid.', false);
    }
    const tok = tokRows[0];
    if (tok.used_at || new Date(tok.expires_at).getTime() <= Date.now()) {
      return renderHtmlResult(410, 'Link Expired or Used', 'This approval link has already been used or expired.', false);
    }
    if (tok.intended_action && tok.intended_action !== 'both' && tok.intended_action !== decisionRaw) {
      return renderHtmlResult(
        400,
        'Action Mismatch',
        `This link can only be used to ${tok.intended_action} the request.`,
        false,
      );
    }

    const approverUser = await findUserByEmail(db, approverEmail);
    if (!approverUser || !(await verifyPassword(approverPassword, approverUser.passwordHash))) {
      return renderHtmlResult(401, 'Authentication Failed', 'Invalid approver email or password.', false);
    }
    if (
      !approverUser.emailVerified ||
      approverUser.accountStatus !== 'active' ||
      approverUser.approvalStatus !== 'approved'
    ) {
      return renderHtmlResult(403, 'Not Authorized', 'Your approver account must be active, verified, and approved.', false);
    }

    const actorContext: AuthenticatedContext = {
      sessionId: 'web-confirm',
      user: approverUser,
      capabilities: deriveServerCapabilities(approverUser, config),
    };

    const res = await applyApprovalDecision({
      db,
      config,
      mailService,
      actor: actorContext,
      approvalRequestId: String(tok.approval_request_id),
      decision: decisionRaw,
      approvedRankRaw: body.approvedAcademicRank,
    });
    const resBody = res.body as { message?: string; status?: string };
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return renderHtmlResult(
        200,
        decisionRaw === 'approve' ? 'Request Approved' : 'Request Rejected',
        decisionRaw === 'approve'
          ? 'The applicant account has been approved and activated. This link is now expired.'
          : 'The registration request has been rejected. This link is now expired.',
        true,
      );
    }
    return renderHtmlResult(res.statusCode, 'Action Not Completed', resBody.message || 'Unable to process this request.', false);
  });

  // POST /api/admin/approval-links/:token/confirm (Authenticated Owner, Developer, or backend-assigned approver; single-use)
  app.post('/api/admin/approval-links/:token/confirm', async (request, reply) => {
    const actor = await requireAuth(request, reply, db, config);
    if (!actor) return;

    const params = request.params as { token: string };
    const body = (request.body ?? {}) as Record<string, unknown>;
    const decisionRaw = String(body.decision || '').trim().toLowerCase();
    if (decisionRaw !== 'approve' && decisionRaw !== 'reject') {
      return reply.code(400).send({
        code: 'INVALID_DECISION',
        message: 'Confirmation requires explicit decision "approve" or "reject".',
      });
    }

    const rows = await db.query<{
      id: string;
      approval_request_id: string;
      intended_action: string;
      expires_at: string;
      used_at: string | null;
    }>(`SELECT * FROM approval_action_tokens WHERE token_hash = $1 LIMIT 1`, [
      hashToken(params.token),
    ]);
    if (rows.length === 0) {
      return reply.code(404).send({ code: 'INVALID_LINK', message: 'Approval link not found.' });
    }
    const tok = rows[0];
    if (tok.used_at || new Date(tok.expires_at).getTime() <= Date.now()) {
      return reply.code(410).send({
        code: 'LINK_EXPIRED_OR_USED',
        message: 'Approval link has expired or already been used.',
      });
    }
    if (tok.intended_action && tok.intended_action !== 'both' && tok.intended_action !== decisionRaw) {
      return reply.code(400).send({
        code: 'ACTION_MISMATCH',
        message: `This approval link is scoped to "${tok.intended_action}" only.`,
      });
    }

    const res = await applyApprovalDecision({
      db,
      config,
      mailService,
      actor,
      approvalRequestId: String(tok.approval_request_id),
      decision: decisionRaw,
      approvedRankRaw: body.approvedAcademicRank,
    });
    return reply.code(res.statusCode).send(res.body);
  });

  // GET /api/admin/users (Owner or Developer)
  app.get('/api/admin/users', async (request, reply) => {
    const actor = await requireAuth(request, reply, db, config);
    if (!actor) return;
    if (!actor.capabilities.isOwner && !actor.capabilities.isDeveloper) {
      return reply.code(403).send({
        code: 'FORBIDDEN',
        message: 'Only Owners or Developers can manage the user directory.',
      });
    }
    const users = await getAllUsers(db);
    return reply.send({
      users: users.map((u) => serializeUserForClient(u, config)),
    });
  });

  // PATCH /api/admin/users/:id (Owner only - approvedAcademicRank and supervision links; NEVER allowlist escalation)
  app.patch('/api/admin/users/:id', async (request, reply) => {
    const actor = await requireAuth(request, reply, db, config);
    if (!actor) return;
    if (!actor.capabilities.isOwner) {
      return reply.code(403).send({
        code: 'FORBIDDEN',
        message: 'Only a verified Owner can modify member academic ranks or supervision links.',
      });
    }

    const body = (request.body ?? {}) as Record<string, unknown>;
    const forbidden = findForbiddenPrivilegeFields(body, { allowApprovedAcademicRank: true });
    if (forbidden.length > 0) {
      await recordAuditLog(db, {
        actorUserId: actor.user.id,
        eventType: 'privileged_field_rejected',
        details: { route: '/api/admin/users/:id', fields: forbidden },
      });
      return reply.code(400).send({
        code: 'PRIVILEGED_FIELDS_FORBIDDEN',
        message:
          `Owner, Developer, and Category Admin privileges are server-enforced and cannot be mutated directly: ${forbidden.join(', ')}`,
      });
    }

    const params = request.params as { id: string };
    const target = await findUserById(db, params.id);
    if (!target) {
      return reply.code(404).send({ code: 'USER_NOT_FOUND', message: 'User not found.' });
    }

    const nextRank =
      body.approvedAcademicRank !== undefined
        ? normalizeAcademicRank(body.approvedAcademicRank)
        : target.approvedAcademicRank;
    const nextSupervisors = Array.isArray(body.supervisorIds)
      ? (body.supervisorIds as string[]).map(String)
      : target.supervisorIds;
    const nextCoSupervisors = Array.isArray(body.coSupervisorIds)
      ? (body.coSupervisorIds as string[]).map(String)
      : target.coSupervisorIds;
    const nextMentors = Array.isArray(body.mentorIds)
      ? (body.mentorIds as string[]).map(String)
      : target.mentorIds;

    const now = new Date().toISOString();
    await db.execute(
      `UPDATE users
       SET approved_academic_rank = $1,
           supervisor_ids_json = $2,
           co_supervisor_ids_json = $3,
           mentor_ids_json = $4,
           updated_at = $5
       WHERE id = $6`,
      [
        nextRank,
        JSON.stringify(nextSupervisors),
        JSON.stringify(nextCoSupervisors),
        JSON.stringify(nextMentors),
        now,
        target.id,
      ],
    );

    await recordAuditLog(db, {
      actorUserId: actor.user.id,
      targetUserId: target.id,
      eventType: 'role_changed',
      details: {
        previousRank: target.approvedAcademicRank,
        nextRank,
      },
    });

    const updated = await findUserById(db, target.id);
    return reply.send({
      user: updated ? serializeUserForClient(updated, config) : null,
    });
  });

  // POST /api/admin/users/:id/deactivate (Owner only; protects last active Owner)
  app.post('/api/admin/users/:id/deactivate', async (request, reply) => {
    const actor = await requireAuth(request, reply, db, config);
    if (!actor) return;
    if (!actor.capabilities.isOwner) {
      return reply.code(403).send({
        code: 'FORBIDDEN',
        message: 'Only a verified Owner can deactivate accounts.',
      });
    }
    const params = request.params as { id: string };
    if (params.id === actor.user.id) {
      return reply.code(409).send({
        code: 'SELF_DEACTIVATION_BLOCKED',
        message: 'You cannot deactivate your own active Owner session.',
      });
    }
    const target = await findUserById(db, params.id);
    if (!target) {
      return reply.code(404).send({ code: 'USER_NOT_FOUND', message: 'User not found.' });
    }
    if (config.ownerAllowlist.has(target.normalizedEmail)) {
      const remaining = await countActiveVerifiedOwners(db, config, target.id);
      if (remaining === 0) {
        return reply.code(409).send({
          code: 'LAST_OWNER_PROTECTED',
          message: 'Cannot deactivate the last remaining active Owner.',
        });
      }
    }

    const now = new Date().toISOString();
    await db.execute(
      `UPDATE users
       SET account_status = 'deactivated', is_owner = FALSE, is_developer = FALSE,
           deactivated_by = $1, deactivated_at = $2, updated_at = $3
       WHERE id = $4`,
      [actor.user.id, now, now, target.id],
    );
    await revokeAllUserSessions(db, target.id);
    await recordAuditLog(db, {
      actorUserId: actor.user.id,
      targetUserId: target.id,
      eventType: 'account_deactivated',
      details: { email: target.normalizedEmail },
    });

    const updated = await findUserById(db, target.id);
    return reply.send({ user: updated ? serializeUserForClient(updated, config) : null });
  });

  // GET /api/admin/categories (any active verified approved user)
  app.get('/api/admin/categories', async (request, reply) => {
    const actor = await requireAuth(request, reply, db, config);
    if (!actor) return;
    const rows = await db.query(`SELECT * FROM categories ORDER BY name ASC`);
    return reply.send({ categories: rows });
  });

  // POST /api/admin/categories (Rule-based Category Admin: active+verified+approved PhD, Owner, or Developer)
  app.post('/api/admin/categories', async (request, reply) => {
    const actor = await requireAuth(request, reply, db, config);
    if (!actor) return;
    if (!actor.capabilities.isCategoryAdmin) {
      return reply.code(403).send({
        code: 'FORBIDDEN',
        message: 'Category Admin capability (approved PhD Scholar, Owner, or Developer) required.',
      });
    }
    const body = (request.body ?? {}) as Record<string, unknown>;
    const name = String(body.name || '').trim();
    if (!name) {
      return reply.code(400).send({ code: 'INVALID_INPUT', message: 'Category name required.' });
    }
    const id = generateId('cat');
    const iconLabel = String(body.iconLabel || 'modeling').trim();
    const displayColor = Number(body.displayColor ?? 0xFF0A6670);
    const description = String(body.description || 'Shared research category.').trim();
    const now = new Date().toISOString();
    await db.execute(
      `INSERT INTO categories (id, name, icon_label, display_color, description, created_by, created_at)
       VALUES ($1,$2,$3,$4,$5,$6,$7)`,
      [id, name, iconLabel, displayColor, description, actor.user.id, now],
    );
    return reply.code(201).send({
      category: { id, name, iconLabel, displayColor, description },
    });
  });

  // DELETE /api/admin/categories/:id (Category Admin required)
  app.delete('/api/admin/categories/:id', async (request, reply) => {
    const actor = await requireAuth(request, reply, db, config);
    if (!actor) return;
    if (!actor.capabilities.isCategoryAdmin) {
      return reply.code(403).send({
        code: 'FORBIDDEN',
        message: 'Category Admin capability required.',
      });
    }
    const params = request.params as { id: string };
    await db.execute(`DELETE FROM categories WHERE id = $1`, [params.id]);
    return reply.send({ ok: true });
  });

  // GET & PATCH /api/admin/group-details (PATCH requires Owner)
  app.get('/api/admin/group-details', async (request, reply) => {
    const actor = await requireAuth(request, reply, db, config);
    if (!actor) return;
    return reply.send({ groupDetails: await getGroupDetails(db) });
  });

  app.patch('/api/admin/group-details', async (request, reply) => {
    const actor = await requireAuth(request, reply, db, config);
    if (!actor) return;
    if (!actor.capabilities.isOwner) {
      return reply.code(403).send({
        code: 'FORBIDDEN',
        message: 'Only a verified Owner can modify group details and policy.',
      });
    }
    const current = await getGroupDetails(db);
    const body = (request.body ?? {}) as Record<string, unknown>;
    const next = {
      groupName: String(body.groupName ?? current.groupName).trim(),
      institution: String(body.institution ?? current.institution).trim(),
      department: String(body.department ?? current.department).trim(),
      policySummary: String(body.policySummary ?? current.policySummary).trim(),
      seniorVisibilityDefault:
        typeof body.seniorVisibilityDefault === 'boolean'
          ? body.seniorVisibilityDefault
          : current.seniorVisibilityDefault,
      requireApprovalForNewMembers:
        typeof body.requireApprovalForNewMembers === 'boolean'
          ? body.requireApprovalForNewMembers
          : current.requireApprovalForNewMembers,
    };
    await db.execute(
      `UPDATE group_details
       SET group_name = $1, institution = $2, department = $3, policy_summary = $4,
           senior_visibility_default = $5, require_approval_for_new_members = $6, updated_at = $7
       WHERE id = 'default'`,
      [
        next.groupName,
        next.institution,
        next.department,
        next.policySummary,
        next.seniorVisibilityDefault,
        next.requireApprovalForNewMembers,
        new Date().toISOString(),
      ],
    );
    return reply.send({ groupDetails: next });
  });

  // GET /api/admin/audit-logs (Owner or Developer)
  app.get('/api/admin/audit-logs', async (request, reply) => {
    const actor = await requireAuth(request, reply, db, config);
    if (!actor) return;
    if (!actor.capabilities.isOwner && !actor.capabilities.isDeveloper) {
      return reply.code(403).send({
        code: 'FORBIDDEN',
        message: 'Only verified Owners or Developers can view audit logs.',
      });
    }
    const logs = await db.query(
      `SELECT id, actor_user_id, target_user_id, event_type, details_json, created_at
       FROM audit_logs ORDER BY created_at DESC LIMIT 200`,
    );
    return reply.send({ auditLogs: logs });
  });

  // GET /api/admin/system-status (Developer only)
  app.get('/api/admin/system-status', async (request, reply) => {
    const actor = await requireAuth(request, reply, db, config);
    if (!actor) return;
    if (!actor.capabilities.isDeveloper) {
      return reply.code(403).send({
        code: 'FORBIDDEN',
        message: 'Only a verified Developer can access system diagnostics.',
      });
    }
    const [uCount] = await db.query<{ c: number }>(`SELECT COUNT(*) AS c FROM users`);
    const [pCount] = await db.query<{ c: number }>(`SELECT COUNT(*) AS c FROM projects`);
    const [lCount] = await db.query<{ c: number }>(`SELECT COUNT(*) AS c FROM work_lists`);
    const [tCount] = await db.query<{ c: number }>(`SELECT COUNT(*) AS c FROM tasks`);
    return reply.send({
      dialect: db.dialect,
      mailConfigured: mailService.isConfigured,
      categoryAdminEligibleRanks: Array.from(config.categoryAdminRanks),
      counts: {
        users: Number(uCount?.c ?? 0),
        projects: Number(pCount?.c ?? 0),
        lists: Number(lCount?.c ?? 0),
        tasks: Number(tCount?.c ?? 0),
      },
    });
  });

  // POST /api/admin/reconcile (Owner or Developer)
  app.post('/api/admin/reconcile', async (request, reply) => {
    const actor = await requireAuth(request, reply, db, config);
    if (!actor) return;
    if (!actor.capabilities.isOwner && !actor.capabilities.isDeveloper) {
      return reply.code(403).send({
        code: 'FORBIDDEN',
        message: 'Owner or Developer role required to run role reconciliation.',
      });
    }
    const report = await reconcileExistingAccounts(db, config, { actorUserId: actor.user.id });
    return reply.send(report);
  });
}
