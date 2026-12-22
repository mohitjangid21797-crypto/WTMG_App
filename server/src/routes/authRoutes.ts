import type { FastifyInstance } from 'fastify';
import { normalizeEmail, type ServerConfig } from '../config.ts';
import type { SqlClient } from '../db/database.ts';
import {
  authenticateBearerToken,
  countActiveVerifiedOwners,
  createOrGetPendingApprovalRecord,
  createSession,
  createVerificationToken,
  ensurePendingApprovalAndNotify,
  findUserByEmail,
  findUserById,
  getGroupDetails,
  recordAuditLog,
  revokeAllUserSessions,
  revokeSessionByToken,
} from '../db/queries.ts';
import { validateMobileNumber } from '../policy/approverPolicy.ts';
import {
  findForbiddenPrivilegeFields,
  isAllowlistedDeveloper,
  isAllowlistedOwner,
  normalizeAcademicRank,
  serializeUserForClient,
} from '../policy/rolePolicy.ts';
import {
  escapeHtml,
  generateId,
  hashPassword,
  hashToken,
  verifyPassword,
} from '../security/crypto.ts';
import type { MailService } from '../services/mailService.ts';

export function registerAuthRoutes(
  app: FastifyInstance,
  db: SqlClient,
  config: ServerConfig,
  mailService: MailService,
): void {
  // POST /api/auth/register
  app.post('/api/auth/register', async (request, reply) => {
    const body = (request.body ?? {}) as Record<string, unknown>;
    const forbidden = findForbiddenPrivilegeFields(body);
    if (forbidden.length > 0) {
      await recordAuditLog(db, {
        eventType: 'privileged_field_rejected',
        details: { route: '/api/auth/register', fields: forbidden },
      });
      return reply.code(400).send({
        code: 'PRIVILEGED_FIELDS_FORBIDDEN',
        message: `Client-supplied privilege or status fields are not permitted: ${forbidden.join(', ')}`,
      });
    }

    const displayName = String(body.displayName || '').trim();
    const email = normalizeEmail(String(body.email || ''));
    const password = String(body.password || '');
    const requestedRank = normalizeAcademicRank(
      body.requestedAcademicRank ?? body.academicRank,
    );
    const requestedSupervisorId = String(body.requestedSupervisorId || '').trim();
    const researchFocus = String(body.researchFocus ?? body.note ?? '').trim();
    const mobileValidation = validateMobileNumber(
      body.mobileNumber ?? body.mobile ?? body.phone,
    );

    if (!displayName || !email.includes('@') || password.length < 8) {
      return reply.code(400).send({
        code: 'INVALID_INPUT',
        message:
          'Display name, a valid email address, and a password of at least 8 characters are required.',
      });
    }
    if (!mobileValidation.ok) {
      return reply.code(400).send({
        code: 'INVALID_MOBILE_NUMBER',
        message: mobileValidation.error || 'Enter a valid mobile number.',
      });
    }
    const mobileNumber = mobileValidation.value;

    const existing = await findUserByEmail(db, email);
    if (existing) {
      return reply.code(409).send({
        code: 'EMAIL_IN_USE',
        message: 'An account with this email already exists.',
      });
    }

    const userId = generateId('usr');
    const now = new Date().toISOString();
    const passwordHash = await hashPassword(password);

    // Never grant Owner, Developer, Category Admin, or active access during registration.
    await db.execute(
      `INSERT INTO users (
        id, display_name, email, normalized_email, password_hash,
        requested_academic_rank, approved_academic_rank,
        account_status, approval_status, email_verified, email_verified_at,
        is_owner, is_developer, research_focus, mobile_number,
        supervisor_ids_json, co_supervisor_ids_json, mentor_ids_json,
        avatar_color, created_at, updated_at
      ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$20,$21)`,
      [
        userId,
        displayName,
        email,
        email,
        passwordHash,
        requestedRank,
        'other',
        'pending_verification',
        'pending',
        false,
        null,
        false,
        false,
        researchFocus,
        mobileNumber,
        requestedSupervisorId ? JSON.stringify([requestedSupervisorId]) : '[]',
        '[]',
        '[]',
        0xFF0A6670,
        now,
        now,
      ],
    );

    const createdUser = await findUserById(db, userId);
    const inAllowlist =
      config.ownerAllowlist.has(email) || config.developerAllowlist.has(email);

    // Pre-create pending approval record with backend-resolved approver metadata.
    // Approver email is sent only after the applicant verifies their email address.
    const approvalMeta =
      createdUser && !inAllowlist
        ? await createOrGetPendingApprovalRecord(
            db,
            config,
            createdUser,
            requestedSupervisorId,
            researchFocus,
          )
        : null;

    const verifyToken = await createVerificationToken(
      db,
      userId,
      'verify_email',
      email,
      config.verificationTokenTtlHours,
    );
    const verifyUrl = `${config.publicBaseUrl}/api/auth/verify-email?token=${encodeURIComponent(verifyToken)}`;
    const safeName = escapeHtml(displayName);
    const safeRank = escapeHtml(requestedRank);
    const safeVerifyUrl = escapeHtml(verifyUrl);
    const mailRes = await mailService.send({
      to: [email],
      subject: '[WTMG] Verify your institutional email',
      text:
        `Hello ${displayName},\n\n` +
        `Please verify your email address for WTMG by opening this confirmation link:\n${verifyUrl}\n\n` +
        `Requested academic role: ${requestedRank}\n` +
        (mobileNumber ? `Mobile number: ${mobileNumber}\n` : '') +
        `Your account cannot access workspace data until email verification and approval are complete.\n`,
      html:
        `<!doctype html><html><body style="font-family:Arial,Helvetica,sans-serif;color:#111827;line-height:1.5;max-width:540px;margin:0 auto;padding:24px">` +
        `<h2 style="margin:0 0 12px;color:#0A6670;">Verify Your WTMG Email</h2>` +
        `<p>Hello <strong>${safeName}</strong>, please confirm your email address for requested role <strong>${safeRank}</strong>.</p>` +
        `<p style="margin:20px 0;"><a href="${safeVerifyUrl}" style="display:inline-block;background:#0A6670;color:#ffffff;text-decoration:none;font-weight:bold;padding:11px 20px;border-radius:6px;">Verify Email Address</a></p>` +
        `<p style="font-size:12px;color:#64748B;">Your account cannot access the workspace until your email is verified and approved.</p>` +
        `</body></html>`,
    });

    await recordAuditLog(db, {
      targetUserId: userId,
      eventType: 'user_registered',
      details: {
        email,
        requestedAcademicRank: requestedRank,
        hasMobileNumber: mobileNumber.length > 0,
        emailProvider: mailRes.provider,
        mailConfigured: mailRes.configured,
        verificationEmailSent: mailRes.delivered,
        approverConfigured: approvalMeta?.approver.configured ?? inAllowlist,
        approverLabel: approvalMeta?.approver.label ?? null,
      },
    });

    const approverConfigured = approvalMeta?.approver.configured ?? inAllowlist;
    const approverLabel = approvalMeta?.approver.label ?? '';
    let message: string;
    if (mailRes.delivered) {
      message = inAllowlist
        ? 'Registration submitted. Verification email sent — verify your email to activate your account.'
        : approverConfigured
          ? `Registration submitted. Verification email sent. After you verify your email, an approval request will be sent to ${approverLabel || 'your assigned approver'}.`
          : 'Registration submitted. Verification email sent, but no approver email is configured on the server for your role yet.';
    } else if (!mailRes.configured) {
      message =
        'Registration saved, but no verification email was sent because email delivery is not configured on the server yet.';
    } else {
      message = `Registration saved, but sending the verification email failed (${mailRes.reason || 'delivery error'}).`;
    }

    return reply.code(201).send({
      user: createdUser ? serializeUserForClient(createdUser, config) : null,
      mailConfigured: mailRes.configured,
      emailProvider: mailRes.provider,
      verificationEmailSent: mailRes.delivered,
      verificationEmailReason: mailRes.reason ?? null,
      approverConfigured,
      approverLabel,
      approvalEmailSent: false,
      approvalEmailStatus: inAllowlist ? 'not_required' : 'awaiting_email_verification',
      message,
    });
  });

  // GET /api/auth/verify-email?token=... -> safe confirmation screen (no side effects on GET)
  app.get('/api/auth/verify-email', async (request, reply) => {
    const query = (request.query ?? {}) as Record<string, string | undefined>;
    const token = String(query.token || '').trim();
    if (!token) {
      return reply.code(400).type('text/html').send('<p>Missing verification token.</p>');
    }
    const rows = await db.query<{
      purpose: string;
      target_email: string;
      expires_at: string;
      used_at: string | null;
    }>(`SELECT purpose, target_email, expires_at, used_at FROM verification_tokens WHERE token_hash = $1 LIMIT 1`, [
      hashToken(token),
    ]);
    if (rows.length === 0 || rows[0].used_at || new Date(rows[0].expires_at).getTime() <= Date.now()) {
      return reply
        .code(400)
        .type('text/html')
        .send('<p>Verification link is invalid, already used, or expired.</p>');
    }
    const safeToken = escapeHtml(token);
    const safeEmail = escapeHtml(String(rows[0].target_email));
    return reply.type('text/html').send(`<!doctype html>
<html><body style="font-family:sans-serif;max-width:480px;margin:48px auto;padding:16px">
  <h2>Confirm WTMG Email Verification</h2>
  <p>Confirm verification for <strong>${safeEmail}</strong>:</p>
  <form method="post" action="/api/auth/verify-email">
    <input type="hidden" name="token" value="${safeToken}" />
    <button type="submit" style="padding:10px 18px;font-weight:bold;">Confirm Email</button>
  </form>
</body></html>`);
  });

  // POST /api/auth/verify-email
  app.post('/api/auth/verify-email', async (request, reply) => {
    const body = (request.body ?? {}) as Record<string, unknown>;
    const rawToken = String(body.token || '').trim();
    if (!rawToken) {
      return reply.code(400).send({
        code: 'TOKEN_REQUIRED',
        message: 'Verification token is required.',
      });
    }

    const tokenHash = hashToken(rawToken);
    const rows = await db.query<{
      id: string;
      user_id: string;
      purpose: string;
      target_email: string;
      expires_at: string;
      used_at: string | null;
    }>(`SELECT * FROM verification_tokens WHERE token_hash = $1 LIMIT 1`, [tokenHash]);

    if (rows.length === 0) {
      return reply.code(400).send({
        code: 'INVALID_TOKEN',
        message: 'Verification token is invalid.',
      });
    }
    const tok = rows[0];
    if (tok.used_at || new Date(tok.expires_at).getTime() <= Date.now()) {
      return reply.code(400).send({
        code: 'TOKEN_EXPIRED',
        message: 'Verification token is expired or already used.',
      });
    }

    const user = await findUserById(db, String(tok.user_id));
    if (!user) {
      return reply.code(404).send({ code: 'USER_NOT_FOUND', message: 'User not found.' });
    }

    const now = new Date().toISOString();
    await db.execute(`UPDATE verification_tokens SET used_at = $1 WHERE id = $2`, [now, tok.id]);

    if (tok.purpose === 'change_email') {
      const nextEmail = normalizeEmail(String(tok.target_email));
      const conflict = await findUserByEmail(db, nextEmail);
      if (conflict && conflict.id !== user.id) {
        return reply.code(409).send({
          code: 'EMAIL_IN_USE',
          message: 'Target email is already claimed by another account.',
        });
      }

      const wasOwner = user.isOwner;
      const nextOwner = isAllowlistedOwner(nextEmail, true, user.accountStatus, config);
      const nextDev = isAllowlistedDeveloper(nextEmail, true, user.accountStatus, config);

      if (wasOwner && !nextOwner) {
        const remainingOwners = await countActiveVerifiedOwners(db, config, user.id);
        if (remainingOwners === 0) {
          return reply.code(409).send({
            code: 'LAST_OWNER_PROTECTED',
            message:
              'Cannot change the last active Owner email to a non-allowlisted address.',
          });
        }
      }

      await db.execute(
        `UPDATE users
         SET email = $1, normalized_email = $2, email_verified = $3, email_verified_at = $4,
             is_owner = $5, is_developer = $6, updated_at = $7
         WHERE id = $8`,
        [nextEmail, nextEmail, true, now, nextOwner, nextDev, now, user.id],
      );

      await recordAuditLog(db, {
        actorUserId: user.id,
        targetUserId: user.id,
        eventType: 'email_changed',
        details: {
          previousEmail: user.normalizedEmail,
          nextEmail,
          nextOwner,
          nextDeveloper: nextDev,
        },
      });

      const updated = await findUserById(db, user.id);
      return reply.send({
        user: updated ? serializeUserForClient(updated, config) : null,
        message: 'Email address updated and allowlist permissions re-evaluated.',
      });
    }

    if (tok.purpose !== 'verify_email') {
      return reply.code(400).send({
        code: 'WRONG_TOKEN_PURPOSE',
        message: 'Token is not an email verification token.',
      });
    }

    const inOwnerAllowlist = config.ownerAllowlist.has(user.normalizedEmail);
    const inDevAllowlist = config.developerAllowlist.has(user.normalizedEmail);

    if (inOwnerAllowlist || inDevAllowlist) {
      await db.execute(
        `UPDATE users
         SET email_verified = $1, email_verified_at = $2,
             account_status = $3, approval_status = $4,
             approved_academic_rank = $5,
             is_owner = $6, is_developer = $7,
             approved_at = $8, updated_at = $9
         WHERE id = $10`,
        [
          true,
          now,
          'active',
          'approved',
          user.requestedAcademicRank,
          inOwnerAllowlist,
          inDevAllowlist,
          now,
          now,
          user.id,
        ],
      );

      await recordAuditLog(db, {
        targetUserId: user.id,
        eventType: 'email_verified',
        details: {
          allowlistActivated: true,
          isOwner: inOwnerAllowlist,
          isDeveloper: inDevAllowlist,
        },
      });

      const updated = await findUserById(db, user.id);
      return reply.send({
        user: updated ? serializeUserForClient(updated, config) : null,
        message: 'Allowlisted email verified and account activated.',
      });
    }

    // Non-allowlisted registration remains pending until Owner/Developer approval.
    await db.execute(
      `UPDATE users
       SET email_verified = $1, email_verified_at = $2,
           account_status = $3, approval_status = $4, updated_at = $5
       WHERE id = $6`,
      [true, now, 'pending_approval', 'pending', now, user.id],
    );

    await recordAuditLog(db, {
      targetUserId: user.id,
      eventType: 'email_verified',
      details: { awaitingApproval: true },
    });

    const refreshed = await findUserById(db, user.id);
    const notifyResult = refreshed
      ? await ensurePendingApprovalAndNotify(
          db,
          config,
          mailService,
          refreshed,
          refreshed.supervisorIds[0] ?? '',
          refreshed.researchFocus,
        )
      : null;

    let verifyMessage: string;
    if (notifyResult?.approvalEmailSent) {
      verifyMessage = `Email verified. An approval request was sent to ${notifyResult.approverLabel || 'your assigned approver'}.`;
    } else if (notifyResult?.approvalEmailStatus === 'approver_not_configured') {
      verifyMessage =
        'Email verified, and your request is pending. No approver email is configured on the server for your role yet.';
    } else if (notifyResult?.approvalEmailStatus === 'mail_not_configured') {
      verifyMessage =
        'Email verified, and your request is pending. No approval email was sent because email delivery is not configured on the server yet.';
    } else if (notifyResult?.approvalEmailStatus === 'delivery_failed') {
      verifyMessage =
        `Email verified, and your request is pending, but sending the approval email failed (${notifyResult.approvalEmailReason || 'delivery error'}).`;
    } else {
      verifyMessage = 'Email verified. Awaiting administrator approval.';
    }

    return reply.send({
      user: refreshed ? serializeUserForClient(refreshed, config) : null,
      mailConfigured: notifyResult?.mailConfigured ?? mailService.isConfigured,
      emailProvider: mailService.provider,
      approverConfigured: notifyResult?.approverConfigured ?? false,
      approverLabel: notifyResult?.approverLabel ?? '',
      approvalEmailSent: notifyResult?.approvalEmailSent ?? false,
      approvalEmailStatus: notifyResult?.approvalEmailStatus ?? 'mail_not_configured',
      approvalEmailReason: notifyResult?.approvalEmailReason ?? null,
      message: verifyMessage,
    });
  });

  // POST /api/auth/resend-verification
  app.post('/api/auth/resend-verification', async (request, reply) => {
    const body = (request.body ?? {}) as Record<string, unknown>;
    const email = normalizeEmail(String(body.email || ''));
    const user = await findUserByEmail(db, email);
    let dispatched = false;
    let reason: string | null = null;
    if (user && !user.emailVerified) {
      const token = await createVerificationToken(
        db,
        user.id,
        'verify_email',
        user.normalizedEmail,
        config.verificationTokenTtlHours,
      );
      const verifyUrl = `${config.publicBaseUrl}/api/auth/verify-email?token=${encodeURIComponent(token)}`;
      const res = await mailService.send({
        to: [user.normalizedEmail],
        subject: '[WTMG] Verify your institutional email',
        text: `Verify your WTMG account by opening:\n${verifyUrl}\n`,
      });
      dispatched = res.delivered;
      reason = res.reason ?? null;
    }
    return reply.send({
      mailConfigured: mailService.isConfigured,
      verificationEmailSent: dispatched,
      message: mailService.isConfigured
        ? 'If an unverified account exists for that email, a verification email dispatch was attempted.'
        : 'Email delivery is not configured on the server, so no verification email was sent.',
      ...(reason && !mailService.isConfigured ? { reason } : {}),
    });
  });

  // POST /api/auth/login
  app.post('/api/auth/login', async (request, reply) => {
    const body = (request.body ?? {}) as Record<string, unknown>;
    const email = normalizeEmail(String(body.email || ''));
    const password = String(body.password || '');
    if (!email || !password) {
      return reply.code(400).send({
        code: 'INVALID_CREDENTIALS',
        message: 'Email and password are required.',
      });
    }

    const user = await findUserByEmail(db, email);
    if (!user) {
      return reply.code(401).send({
        code: 'INVALID_CREDENTIALS',
        message: 'Invalid email or password.',
      });
    }

    const passwordOk = await verifyPassword(password, user.passwordHash);
    if (!passwordOk) {
      return reply.code(401).send({
        code: 'INVALID_CREDENTIALS',
        message: 'Invalid email or password.',
      });
    }

    if (!user.emailVerified || user.accountStatus === 'pending_verification') {
      return reply.code(403).send({
        code: 'EMAIL_UNVERIFIED',
        message: 'Please verify your email address before signing in.',
        user: serializeUserForClient(user, config),
      });
    }
    if (user.accountStatus === 'pending_approval' || user.approvalStatus === 'pending') {
      return reply.code(403).send({
        code: 'APPROVAL_PENDING',
        message: 'Your registration is awaiting Owner or Developer approval.',
        user: serializeUserForClient(user, config),
      });
    }
    if (user.accountStatus === 'rejected' || user.approvalStatus === 'rejected') {
      return reply.code(403).send({
        code: 'ACCOUNT_REJECTED',
        message: 'Your registration request was rejected.',
        user: serializeUserForClient(user, config),
      });
    }
    if (user.accountStatus === 'deactivated') {
      return reply.code(403).send({
        code: 'ACCOUNT_DEACTIVATED',
        message: 'This account has been deactivated.',
        user: serializeUserForClient(user, config),
      });
    }

    // Re-evaluate allowlists on login to guarantee trusted server state
    const expectedOwner = isAllowlistedOwner(
      user.normalizedEmail,
      user.emailVerified,
      user.accountStatus,
      config,
    );
    const expectedDev = isAllowlistedDeveloper(
      user.normalizedEmail,
      user.emailVerified,
      user.accountStatus,
      config,
    );
    if (user.isOwner !== expectedOwner || user.isDeveloper !== expectedDev) {
      await db.execute(
        `UPDATE users SET is_owner = $1, is_developer = $2, updated_at = $3 WHERE id = $4`,
        [expectedOwner, expectedDev, new Date().toISOString(), user.id],
      );
    }

    const refreshed = (await findUserById(db, user.id)) ?? user;
    const session = await createSession(db, refreshed.id, config.sessionTtlHours);
    const groupDetails = await getGroupDetails(db);

    return reply.send({
      token: session.token,
      expiresAt: session.expiresAt,
      user: serializeUserForClient(refreshed, config),
      groupDetails,
    });
  });

  // GET /api/auth/me
  app.get('/api/auth/me', async (request, reply) => {
    const auth = await authenticateBearerToken(db, config, request.headers.authorization);
    if (!auth.ok) {
      return reply.code(auth.statusCode).send({ code: auth.code, message: auth.message });
    }
    const groupDetails = await getGroupDetails(db);
    return reply.send({
      user: serializeUserForClient(auth.context.user, config),
      groupDetails,
    });
  });

  // POST /api/auth/logout
  app.post('/api/auth/logout', async (request, reply) => {
    const header = request.headers.authorization || '';
    if (header.startsWith('Bearer ')) {
      const userId = await revokeSessionByToken(db, header.slice('Bearer '.length).trim());
      if (userId) {
        await recordAuditLog(db, {
          actorUserId: userId,
          targetUserId: userId,
          eventType: 'session_revoked',
          details: { scope: 'single' },
        });
      }
    }
    return reply.send({ ok: true });
  });

  // POST /api/auth/logout-all
  app.post('/api/auth/logout-all', async (request, reply) => {
    const auth = await authenticateBearerToken(db, config, request.headers.authorization);
    if (!auth.ok) {
      return reply.code(auth.statusCode).send({ code: auth.code, message: auth.message });
    }
    await revokeAllUserSessions(db, auth.context.user.id);
    await recordAuditLog(db, {
      actorUserId: auth.context.user.id,
      targetUserId: auth.context.user.id,
      eventType: 'session_revoked',
      details: { scope: 'all' },
    });
    return reply.send({ ok: true });
  });

  // POST /api/auth/change-password (requires re-authentication via currentPassword)
  app.post('/api/auth/change-password', async (request, reply) => {
    const auth = await authenticateBearerToken(db, config, request.headers.authorization);
    if (!auth.ok) {
      return reply.code(auth.statusCode).send({ code: auth.code, message: auth.message });
    }
    const body = (request.body ?? {}) as Record<string, unknown>;
    const currentPassword = String(body.currentPassword || '');
    const newPassword = String(body.newPassword || '');
    if (!currentPassword || newPassword.length < 8) {
      return reply.code(400).send({
        code: 'REAUTH_REQUIRED',
        message: 'Current password and a new password of at least 8 characters are required.',
      });
    }
    const ok = await verifyPassword(currentPassword, auth.context.user.passwordHash);
    if (!ok) {
      return reply.code(403).send({
        code: 'INVALID_CURRENT_PASSWORD',
        message: 'Current password is incorrect.',
      });
    }

    const nextHash = await hashPassword(newPassword);
    await db.execute(`UPDATE users SET password_hash = $1, updated_at = $2 WHERE id = $3`, [
      nextHash,
      new Date().toISOString(),
      auth.context.user.id,
    ]);
    await revokeAllUserSessions(db, auth.context.user.id, auth.context.sessionId);
    await recordAuditLog(db, {
      actorUserId: auth.context.user.id,
      targetUserId: auth.context.user.id,
      eventType: 'password_changed',
      details: { otherSessionsRevoked: true },
    });
    return reply.send({ ok: true, message: 'Password updated. Other device sessions were signed out.' });
  });

  // POST /api/auth/change-email (requires re-authentication + verifies new email before swap)
  app.post('/api/auth/change-email', async (request, reply) => {
    const auth = await authenticateBearerToken(db, config, request.headers.authorization);
    if (!auth.ok) {
      return reply.code(auth.statusCode).send({ code: auth.code, message: auth.message });
    }
    const body = (request.body ?? {}) as Record<string, unknown>;
    const forbidden = findForbiddenPrivilegeFields(body);
    if (forbidden.length > 0) {
      return reply.code(400).send({
        code: 'PRIVILEGED_FIELDS_FORBIDDEN',
        message: `Cannot set privileged fields: ${forbidden.join(', ')}`,
      });
    }

    const currentPassword = String(body.currentPassword || '');
    const newEmail = normalizeEmail(String(body.newEmail || ''));
    if (!currentPassword || !newEmail.includes('@')) {
      return reply.code(400).send({
        code: 'REAUTH_REQUIRED',
        message: 'Current password and a valid new email address are required.',
      });
    }
    const ok = await verifyPassword(currentPassword, auth.context.user.passwordHash);
    if (!ok) {
      return reply.code(403).send({
        code: 'INVALID_CURRENT_PASSWORD',
        message: 'Current password is incorrect.',
      });
    }

    const conflict = await findUserByEmail(db, newEmail);
    if (conflict) {
      return reply.code(409).send({
        code: 'EMAIL_IN_USE',
        message: 'That email address is already registered.',
      });
    }

    const verifyToken = await createVerificationToken(
      db,
      auth.context.user.id,
      'change_email',
      newEmail,
      config.verificationTokenTtlHours,
    );
    const verifyUrl = `${config.publicBaseUrl}/api/auth/verify-email?token=${encodeURIComponent(verifyToken)}`;
    await mailService.send({
      to: [newEmail],
      subject: '[WTMG] Confirm your new email address',
      text:
        `Confirm updating your WTMG account email to ${newEmail}:\n${verifyUrl}\n\n` +
        `Owner/Developer privileges are re-evaluated only after this email is verified.\n`,
    });

    return reply.send({
      ok: true,
      mailConfigured: mailService.isConfigured,
      message:
        'Verification dispatched to your new email. Existing email stays active until verified, and privileges will be re-evaluated upon verification.',
    });
  });

  // POST /api/auth/request-password-reset
  app.post('/api/auth/request-password-reset', async (request, reply) => {
    const body = (request.body ?? {}) as Record<string, unknown>;
    const email = normalizeEmail(String(body.email || ''));
    const user = await findUserByEmail(db, email);
    if (user && user.accountStatus === 'active') {
      const token = await createVerificationToken(
        db,
        user.id,
        'password_reset',
        user.normalizedEmail,
        2,
      );
      await mailService.send({
        to: [user.normalizedEmail],
        subject: '[WTMG] Password reset request',
        text: `Use this single-use reset token within 2 hours to reset your WTMG password: ${token}`,
      });
    }
    return reply.send({
      ok: true,
      mailConfigured: mailService.isConfigured,
      message: 'If an active account exists for that email, a reset message was sent.',
    });
  });

  // POST /api/auth/reset-password
  app.post('/api/auth/reset-password', async (request, reply) => {
    const body = (request.body ?? {}) as Record<string, unknown>;
    const rawToken = String(body.token || '').trim();
    const newPassword = String(body.newPassword || '');
    if (!rawToken || newPassword.length < 8) {
      return reply.code(400).send({
        code: 'INVALID_INPUT',
        message: 'Valid reset token and a new password of at least 8 characters are required.',
      });
    }
    const rows = await db.query<{
      id: string;
      user_id: string;
      purpose: string;
      expires_at: string;
      used_at: string | null;
    }>(`SELECT * FROM verification_tokens WHERE token_hash = $1 LIMIT 1`, [hashToken(rawToken)]);
    if (rows.length === 0) {
      return reply.code(400).send({ code: 'INVALID_TOKEN', message: 'Invalid reset token.' });
    }
    const tok = rows[0];
    if (tok.purpose !== 'password_reset' || tok.used_at || new Date(tok.expires_at).getTime() <= Date.now()) {
      return reply.code(400).send({ code: 'TOKEN_EXPIRED', message: 'Reset token is expired or already used.' });
    }
    const now = new Date().toISOString();
    const nextHash = await hashPassword(newPassword);
    await db.execute(`UPDATE verification_tokens SET used_at = $1 WHERE id = $2`, [now, tok.id]);
    await db.execute(`UPDATE users SET password_hash = $1, updated_at = $2 WHERE id = $3`, [
      nextHash,
      now,
      tok.user_id,
    ]);
    await revokeAllUserSessions(db, String(tok.user_id));
    await recordAuditLog(db, {
      targetUserId: String(tok.user_id),
      eventType: 'password_changed',
      details: { viaResetToken: true },
    });
    return reply.send({ ok: true, message: 'Password reset successfully. Please sign in.' });
  });
}
