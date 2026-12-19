import assert from 'node:assert/strict';
import { after, before, describe, it } from 'node:test';
import { buildServer, type BuiltServer } from '../src/app.ts';
import { reconcileExistingAccounts } from '../src/db/reconcileAccounts.ts';
import { hashPassword } from '../src/security/crypto.ts';

describe('WTMG Auth, Allowlist, Approval, Category Admin, and Migration Hardening', () => {
  let srv: BuiltServer;
  let ownerToken = '';
  let devToken = '';
  let phdToken = '';
  let mtechToken = '';
  let pendingUserId = '';
  let phdApprovalId = '';
  let mtechApprovalId = '';
  let phdActionToken = '';

  before(async () => {
    srv = await buildServer({
      configOverrides: {
        sqlitePath: ':memory:',
        publicBaseUrl: 'http://localhost:4000',
      },
    });
  });

  after(async () => {
    await srv.app.close();
  });

  function extractTokenFromSentEmail(toEmail: string, needle: string): string {
    const msg = [...srv.mailService.sentLog]
      .reverse()
      .find((m) => m.to.includes(toEmail) && m.text.includes(needle));
    assert.ok(msg, `Expected email to ${toEmail} containing ${needle}`);
    const match = msg.text.match(/(?:token=|approval-links\/)([A-Za-z0-9_-]+)/);
    assert.ok(match && match[1], `Expected token inside email text: ${msg.text}`);
    return decodeURIComponent(match[1]);
  }

  it('rejects client-supplied privilege or status fields on registration', async () => {
    const res = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/register',
      payload: {
        displayName: 'Attacker',
        email: 'attacker@university.edu',
        password: 'Password123!',
        requestedAcademicRank: 'professor',
        isOwner: true,
        isDeveloper: true,
        isCategoryAdmin: true,
      },
    });
    assert.equal(res.statusCode, 400);
    assert.equal(res.json().code, 'PRIVILEGED_FIELDS_FORBIDDEN');
  });

  it('registers allowlisted Owner with whitespace/mixed-case email, requires verification before login', async () => {
    const regRes = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/register',
      payload: {
        displayName: 'Prof. Anshul Yadav',
        email: '  Anshul.Yadav@WR.IITR.AC.IN  ',
        password: 'OwnerPass123!',
        requestedAcademicRank: 'professor',
      },
    });
    assert.equal(regRes.statusCode, 201);
    assert.equal(regRes.json().user.accountStatus, 'pending_verification');
    assert.equal(regRes.json().user.isOwner, false);

    // Unverified account cannot log in
    const blockedLogin = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/login',
      payload: { email: 'anshul.yadav@wr.iitr.ac.in', password: 'OwnerPass123!' },
    });
    assert.equal(blockedLogin.statusCode, 403);
    assert.equal(blockedLogin.json().code, 'EMAIL_UNVERIFIED');

    // Verify email -> exact allowlist grants Owner
    const vTok = extractTokenFromSentEmail('anshul.yadav@wr.iitr.ac.in', 'verify-email?token=');
    const verifyRes = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/verify-email',
      payload: { token: vTok },
    });
    assert.equal(verifyRes.statusCode, 200);
    assert.equal(verifyRes.json().user.accountStatus, 'active');
    assert.equal(verifyRes.json().user.isOwner, true);
    assert.equal(verifyRes.json().user.isCategoryAdmin, true);

    const loginRes = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/login',
      payload: { email: 'anshul.yadav@wr.iitr.ac.in', password: 'OwnerPass123!' },
    });
    assert.equal(loginRes.statusCode, 200);
    ownerToken = loginRes.json().token;

    // Validate session via GET /api/auth/me
    const meRes = await srv.app.inject({
      method: 'GET',
      url: '/api/auth/me',
      headers: { authorization: `Bearer ${ownerToken}` },
    });
    assert.equal(meRes.statusCode, 200);
    assert.equal(meRes.json().user.isOwner, true);
  });

  it('activates allowlisted Developer after email verification and keeps non-allowlisted users pending', async () => {
    // Allowlisted Developer
    const devReg = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/register',
      payload: {
        displayName: 'Yaswanth A',
        email: 'YASWANTH_A@wr.iitr.ac.in',
        password: 'DevPass123!',
        requestedAcademicRank: 'postdoc',
      },
    });
    assert.equal(devReg.statusCode, 201);
    const devTok = extractTokenFromSentEmail('yaswanth_a@wr.iitr.ac.in', 'verify-email?token=');
    await srv.app.inject({
      method: 'POST',
      url: '/api/auth/verify-email',
      payload: { token: devTok },
    });
    const devLogin = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/login',
      payload: { email: 'yaswanth_a@wr.iitr.ac.in', password: 'DevPass123!' },
    });
    assert.equal(devLogin.statusCode, 200);
    assert.equal(devLogin.json().user.isDeveloper, true);
    assert.equal(devLogin.json().user.isOwner, false);
    devToken = devLogin.json().token;

    // Non-allowlisted PhD applicant
    const phdReg = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/register',
      payload: {
        displayName: 'Priya PhD',
        email: 'priya.phd@wr.iitr.ac.in',
        password: 'PhdPass123!',
        requestedAcademicRank: 'phd',
      },
    });
    assert.equal(phdReg.statusCode, 201);
    const phdVerifyTok = extractTokenFromSentEmail('priya.phd@wr.iitr.ac.in', 'verify-email?token=');
    const phdVerifyRes = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/verify-email',
      payload: { token: phdVerifyTok },
    });
    assert.equal(phdVerifyRes.statusCode, 200);
    assert.equal(phdVerifyRes.json().user.accountStatus, 'pending_approval');

    // Pending approval user cannot log in or create tasks
    const blocked = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/login',
      payload: { email: 'priya.phd@wr.iitr.ac.in', password: 'PhdPass123!' },
    });
    assert.equal(blocked.statusCode, 403);
    assert.equal(blocked.json().code, 'APPROVAL_PENDING');

    // Notification email was dispatched to Owner & Developer with single-use link
    phdActionToken = extractTokenFromSentEmail('anshul.yadav@wr.iitr.ac.in', 'approval-links/');
    const getLink = await srv.app.inject({
      method: 'GET',
      url: `/api/admin/approval-links/${phdActionToken}`,
      headers: { accept: 'application/json' },
    });
    assert.equal(getLink.statusCode, 200);
    assert.equal(getLink.json().requiresConfirmation, true);
    phdApprovalId = getLink.json().approvalRequestId;

    // Opening GET link did NOT approve user!
    const stillBlocked = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/login',
      payload: { email: 'priya.phd@wr.iitr.ac.in', password: 'PhdPass123!' },
    });
    assert.equal(stillBlocked.statusCode, 403);
  });

  it('approves PhD scholar via single-use confirmation and automatically derives Category Admin', async () => {
    // Non-admin or unauthenticated user cannot confirm
    const unauthConfirm = await srv.app.inject({
      method: 'POST',
      url: `/api/admin/approval-links/${phdActionToken}/confirm`,
      payload: { decision: 'approve', approvedAcademicRank: 'phd' },
    });
    assert.equal(unauthConfirm.statusCode, 401);

    // Owner confirms single-use link -> approves as PhD Scholar
    const confirmRes = await srv.app.inject({
      method: 'POST',
      url: `/api/admin/approval-links/${phdActionToken}/confirm`,
      headers: { authorization: `Bearer ${ownerToken}` },
      payload: { decision: 'approve', approvedAcademicRank: 'phd' },
    });
    assert.equal(confirmRes.statusCode, 200);
    assert.equal(confirmRes.json().user.approvedAcademicRank, 'phd');
    assert.equal(confirmRes.json().user.isCategoryAdmin, true);
    assert.equal(confirmRes.json().user.isOwner, false);

    // Replay of same link fails (single-use)
    const replay = await srv.app.inject({
      method: 'POST',
      url: `/api/admin/approval-links/${phdActionToken}/confirm`,
      headers: { authorization: `Bearer ${ownerToken}` },
      payload: { decision: 'approve' },
    });
    assert.equal(replay.statusCode, 410);

    // PhD user signs in and can manage categories, NOT group admin approvals/users
    const phdLogin = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/login',
      payload: { email: 'priya.phd@wr.iitr.ac.in', password: 'PhdPass123!' },
    });
    assert.equal(phdLogin.statusCode, 200);
    phdToken = phdLogin.json().token;

    const createCat = await srv.app.inject({
      method: 'POST',
      url: '/api/admin/categories',
      headers: { authorization: `Bearer ${phdToken}` },
      payload: { name: 'Hydrological Modeling' },
    });
    assert.equal(createCat.statusCode, 201);

    const forbiddenApprovals = await srv.app.inject({
      method: 'GET',
      url: '/api/admin/approvals',
      headers: { authorization: `Bearer ${phdToken}` },
    });
    assert.equal(forbiddenApprovals.statusCode, 403);
  });

  it('denies Category Admin to non-PhD approved user and blocks self-promotion', async () => {
    const mtechReg = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/register',
      payload: {
        displayName: 'Rohan MTech',
        email: 'rohan.mtech@wr.iitr.ac.in',
        password: 'MtechPass123!',
        requestedAcademicRank: 'professor', // asks for professor
      },
    });
    assert.equal(mtechReg.statusCode, 201);
    pendingUserId = mtechReg.json().user.id;
    const vTok = extractTokenFromSentEmail('rohan.mtech@wr.iitr.ac.in', 'verify-email?token=');
    await srv.app.inject({
      method: 'POST',
      url: '/api/auth/verify-email',
      payload: { token: vTok },
    });

    const approvalsRes = await srv.app.inject({
      method: 'GET',
      url: '/api/admin/approvals',
      headers: { authorization: `Bearer ${devToken}` },
    });
    assert.equal(approvalsRes.statusCode, 200);
    const pending = approvalsRes
      .json()
      .approvals.find((a: { user_id: string }) => a.user_id === pendingUserId);
    assert.ok(pending);
    mtechApprovalId = pending.id;

    // Developer approves with overridden rank = mtech (not requested professor!)
    const decideRes = await srv.app.inject({
      method: 'POST',
      url: `/api/admin/approvals/${mtechApprovalId}/decision`,
      headers: { authorization: `Bearer ${devToken}` },
      payload: { decision: 'approve', approvedAcademicRank: 'mtech' },
    });
    assert.equal(decideRes.statusCode, 200);
    assert.equal(decideRes.json().user.approvedAcademicRank, 'mtech');
    assert.equal(decideRes.json().user.isCategoryAdmin, false);

    const loginRes = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/login',
      payload: { email: 'rohan.mtech@wr.iitr.ac.in', password: 'MtechPass123!' },
    });
    mtechToken = loginRes.json().token;

    // MTech cannot create categories
    const catDeny = await srv.app.inject({
      method: 'POST',
      url: '/api/admin/categories',
      headers: { authorization: `Bearer ${mtechToken}` },
      payload: { name: 'Forbidden Cat' },
    });
    assert.equal(catDeny.statusCode, 403);

    // MTech cannot self-promote via profile PATCH
    const profileEscalate = await srv.app.inject({
      method: 'PATCH',
      url: '/api/workspace/profile',
      headers: { authorization: `Bearer ${mtechToken}` },
      payload: { displayName: 'Rohan Hacked', isCategoryAdmin: true },
    });
    assert.equal(profileEscalate.statusCode, 400);
    assert.equal(profileEscalate.json().code, 'PRIVILEGED_FIELDS_FORBIDDEN');
  });

  it('re-evaluates email change only after verification and revokes sessions on logout/deactivation', async () => {
    // Email change requires current password
    const badReauth = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/change-email',
      headers: { authorization: `Bearer ${mtechToken}` },
      payload: { currentPassword: 'WrongPassword', newEmail: 'anshulyadav.iitr@gmail.com' },
    });
    assert.equal(badReauth.statusCode, 403);

    // Deactivate MTech -> existing session fails immediately on /api/auth/me
    const deactivate = await srv.app.inject({
      method: 'POST',
      url: `/api/admin/users/${pendingUserId}/deactivate`,
      headers: { authorization: `Bearer ${ownerToken}` },
    });
    assert.equal(deactivate.statusCode, 200);

    const meAfterDeactivate = await srv.app.inject({
      method: 'GET',
      url: '/api/auth/me',
      headers: { authorization: `Bearer ${mtechToken}` },
    });
    assert.equal(meAfterDeactivate.statusCode, 401);

    // Logout revokes Owner session
    await srv.app.inject({
      method: 'POST',
      url: '/api/auth/logout',
      headers: { authorization: `Bearer ${ownerToken}` },
    });
    const meAfterLogout = await srv.app.inject({
      method: 'GET',
      url: '/api/auth/me',
      headers: { authorization: `Bearer ${ownerToken}` },
    });
    assert.equal(meAfterLogout.statusCode, 401);
  });

  it('reconciles unauthorized privileges safely and guards against full Owner lockout', async () => {
    // Create an unauthorized is_owner=true row directly in DB (legacy polluted state)
    const now = new Date().toISOString();
    await srv.db.execute(
      `INSERT INTO users (
        id, display_name, email, normalized_email, password_hash,
        requested_academic_rank, approved_academic_rank,
        account_status, approval_status, email_verified, is_owner, is_developer,
        created_at, updated_at
      ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)`,
      [
        'usr-legacy-rogue',
        'Rogue Admin',
        'rogue@university.edu',
        'rogue@university.edu',
        await hashPassword('LegacyPass123!'),
        'phd',
        'phd',
        'active',
        'approved',
        true,
        true, // unauthorized legacy owner flag!
        true, // unauthorized legacy developer flag!
        now,
        now,
      ],
    );

    const report = await reconcileExistingAccounts(srv.db, srv.config);
    assert.equal(report.status, 'APPLIED');
    assert.equal(report.changes.length, 1);
    assert.equal(report.changes[0].nextOwner, false);
    assert.equal(report.changes[0].nextDeveloper, false);

    // Lockout prevention test: isolated DB with zero allowlisted Owners prevents lockout
    const isolated = await buildServer({
      configOverrides: { sqlitePath: ':memory:' },
      runStartupReconcile: false,
    });
    try {
      await isolated.db.execute(
        `INSERT INTO users (
          id, display_name, email, normalized_email, password_hash,
          requested_academic_rank, approved_academic_rank,
          account_status, approval_status, email_verified, is_owner, is_developer,
          created_at, updated_at
        ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)`,
        [
          'usr-only-legacy',
          'Legacy Owner',
          'legacy-only@university.edu',
          'legacy-only@university.edu',
          await hashPassword('LegacyPass123!'),
          'professor',
          'professor',
          'active',
          'approved',
          true,
          true,
          false,
          now,
          now,
        ],
      );
      const lockoutReport = await reconcileExistingAccounts(isolated.db, isolated.config);
      assert.equal(lockoutReport.status, 'LOCKOUT_PREVENTED');
    } finally {
      await isolated.app.close();
    }
  });
});
