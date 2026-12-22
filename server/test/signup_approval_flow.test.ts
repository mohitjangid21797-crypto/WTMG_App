import assert from 'node:assert/strict';
import crypto from 'node:crypto';
import { after, before, describe, it } from 'node:test';
import { buildServer, type BuiltServer } from '../src/app.ts';
import { resolveApproverForRank } from '../src/policy/approverPolicy.ts';
import { hashPassword } from '../src/security/crypto.ts';

describe('WTMG Sign-Up Mobile Number, Role-to-Approver Routing, and Secure Email Actions', () => {
  let srv: BuiltServer;
  const anshulEmail = 'anshul.sir@example.edu';
  const mtechCoordEmail = 'mtech.coord@example.edu';

  before(async () => {
    srv = await buildServer({
      configOverrides: {
        sqlitePath: ':memory:',
        publicBaseUrl: 'https://wtmg.example.edu',
        ownerAllowlist: new Set(['owner@example.edu']),
        developerAllowlist: new Set(['dev@example.edu']),
        roleApproverMap: {
          phd: { label: 'Anshul Sir', emails: [anshulEmail] },
          mtech: { label: 'M.Tech Coordinator', emails: [mtechCoordEmail] },
        },
        approvalCcOwners: false,
        approvalCcDevelopers: false,
      },
      runStartupReconcile: false,
    });

    // Seed an active verified non-owner approver (Anshul Sir) to test role-mapped approval
    const now = new Date().toISOString();
    await srv.db.execute(
      `INSERT INTO users (
        id, display_name, email, normalized_email, password_hash,
        requested_academic_rank, approved_academic_rank,
        account_status, approval_status, email_verified, email_verified_at,
        is_owner, is_developer, mobile_number, created_at, updated_at
      ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16)`,
      [
        'usr-anshul-approver',
        'Anshul Sir',
        anshulEmail,
        anshulEmail,
        await hashPassword('ApproverPass123!'),
        'professor',
        'professor',
        'active',
        'approved',
        true,
        now,
        false,
        false,
        '+91 90000 00001',
        now,
        now,
      ],
    );
  });

  after(async () => {
    await srv.app.close();
  });

  function extractUrlToken(text: string, marker: string): string {
    const escaped = marker.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    const match = text.match(new RegExp(`${escaped}([A-Za-z0-9_-]+)`));
    assert.ok(match && match[1], `Expected token matching ${marker} in:\n${text}`);
    return decodeURIComponent(match[1]);
  }

  it('rejects invalid mobile numbers and client-supplied approver override fields', async () => {
    const badApprover = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/register',
      payload: {
        displayName: 'Mallory',
        email: 'mallory@example.edu',
        password: 'Password123!',
        requestedAcademicRank: 'phd',
        approverEmail: 'mallory@example.edu',
      },
    });
    assert.equal(badApprover.statusCode, 400);
    assert.equal(badApprover.json().code, 'PRIVILEGED_FIELDS_FORBIDDEN');

    const badMobile = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/register',
      payload: {
        displayName: 'Bob',
        email: 'bob@example.edu',
        password: 'Password123!',
        requestedAcademicRank: 'phd',
        mobileNumber: 'abc-invalid',
      },
    });
    assert.equal(badMobile.statusCode, 400);
    assert.equal(badMobile.json().code, 'INVALID_MOBILE_NUMBER');
  });

  it('honestly reports unconfigured SMTP and routes PhD approval solely to mapped approver with escaped Approve/Reject links', async () => {
    const regRes = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/register',
      payload: {
        displayName: 'Meera <script>alert(1)</script>',
        email: 'meera.phd@example.edu',
        password: 'Password123!',
        requestedAcademicRank: 'phd',
        mobileNumber: '+91 98765 43210',
        note: 'River basin hydrology',
      },
    });
    assert.equal(regRes.statusCode, 201);
    const regBody = regRes.json();
    assert.equal(regBody.mailConfigured, false);
    assert.equal(regBody.verificationEmailSent, false);
    assert.equal(regBody.approvalEmailSent, false);
    assert.equal(regBody.approverConfigured, true);
    assert.equal(regBody.approverLabel, 'Anshul Sir');
    assert.equal(regBody.user.mobileNumber, '+91 98765 43210');
    assert.match(regBody.message, /not configured/i);
    assert.doesNotMatch(regBody.message, /verification email sent/i);

    const verifyMail = srv.mailService.sentLog.find((m) =>
      m.to.includes('meera.phd@example.edu'),
    );
    assert.ok(verifyMail);
    const verifyTok = extractUrlToken(verifyMail.text, 'verify-email?token=');

    const verifyRes = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/verify-email',
      payload: { token: verifyTok },
    });
    assert.equal(verifyRes.statusCode, 200);
    const verifyBody = verifyRes.json();
    assert.equal(verifyBody.mailConfigured, false);
    assert.equal(verifyBody.approvalEmailSent, false);
    assert.equal(verifyBody.approvalEmailStatus, 'mail_not_configured');
    assert.equal(verifyBody.approverLabel, 'Anshul Sir');
    assert.match(verifyBody.message, /not configured/i);

    // Confirm email routed ONLY to Anshul Sir, not owner@example.edu or dev@example.edu
    const approvalMail = [...srv.mailService.sentLog]
      .reverse()
      .find((m) => m.subject.includes('Approval request'));
    assert.ok(approvalMail);
    assert.deepEqual(approvalMail.to, [anshulEmail]);
    assert.ok(approvalMail.text.includes('+91 98765 43210'));
    assert.ok(approvalMail.text.includes('River basin hydrology'));
    assert.ok(!approvalMail.html?.includes('<script>'));
    assert.ok(approvalMail.html?.includes('&lt;script&gt;'));

    const approveTok = extractUrlToken(
      approvalMail.text,
      'Approve: https://wtmg.example.edu/api/admin/approval-links/',
    );
    const rejectTok = extractUrlToken(
      approvalMail.text,
      'Reject: https://wtmg.example.edu/api/admin/approval-links/',
    );
    assert.notEqual(approveTok, rejectTok);

    // GET confirmation page displays escaped details & mobile without approving
    const getRes = await srv.app.inject({
      method: 'GET',
      url: `/api/admin/approval-links/${approveTok}?action=approve`,
    });
    assert.equal(getRes.statusCode, 200);
    assert.ok(!getRes.body.includes('<script>'));
    assert.ok(getRes.body.includes('&lt;script&gt;'));
    assert.ok(getRes.body.includes('+91 98765 43210'));
    assert.ok(getRes.body.includes('Anshul Sir'));

    // Applicant still blocked from logging in after GET
    const loginBlocked = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/login',
      payload: { email: 'meera.phd@example.edu', password: 'Password123!' },
    });
    assert.equal(loginBlocked.statusCode, 403);
    assert.equal(loginBlocked.json().code, 'APPROVAL_PENDING');

    // Intended action mismatch rejected on reject token
    const mismatchRes = await srv.app.inject({
      method: 'POST',
      url: `/api/admin/approval-links/${rejectTok}/web-confirm`,
      payload: {
        decision: 'approve',
        approverEmail: anshulEmail,
        approverPassword: 'ApproverPass123!',
      },
    });
    assert.equal(mismatchRes.statusCode, 400);
    assert.match(mismatchRes.body, /Action Mismatch/i);

    // Wrong password rejected
    const badCreds = await srv.app.inject({
      method: 'POST',
      url: `/api/admin/approval-links/${approveTok}/web-confirm`,
      payload: {
        decision: 'approve',
        approverEmail: anshulEmail,
        approverPassword: 'WrongPassword!',
      },
    });
    assert.equal(badCreds.statusCode, 401);

    // Assigned approver confirms via web-confirm
    const okConfirm = await srv.app.inject({
      method: 'POST',
      url: `/api/admin/approval-links/${approveTok}/web-confirm`,
      payload: {
        decision: 'approve',
        approverEmail: anshulEmail,
        approverPassword: 'ApproverPass123!',
        approvedAcademicRank: 'phd',
      },
    });
    assert.equal(okConfirm.statusCode, 200);
    assert.match(okConfirm.body, /Request Approved/i);

    // Both approve and reject tokens are now invalidated (single-use across request)
    const replayApprove = await srv.app.inject({
      method: 'GET',
      url: `/api/admin/approval-links/${approveTok}`,
    });
    assert.equal(replayApprove.statusCode, 410);
    const replayReject = await srv.app.inject({
      method: 'GET',
      url: `/api/admin/approval-links/${rejectTok}`,
    });
    assert.equal(replayReject.statusCode, 410);

    // Applicant can now sign in
    const loginOk = await srv.app.inject({
      method: 'POST',
      url: '/api/auth/login',
      payload: { email: 'meera.phd@example.edu', password: 'Password123!' },
    });
    assert.equal(loginOk.statusCode, 200);
    assert.equal(loginOk.json().user.approvedAcademicRank, 'phd');
  });

  it('blocks applicant self-approval and reports incomplete Gmail API credentials honestly', async () => {
    const gmailSrv = await buildServer({
      configOverrides: {
        sqlitePath: ':memory:',
        emailProvider: 'gmail_api',
        publicBaseUrl: 'https://wtmg.example.edu',
        ownerAllowlist: new Set(['self@example.edu']),
        gmailApi: {
          clientId: 'only-client-id',
          clientSecret: '',
          refreshToken: '',
          senderEmail: '',
          from: '',
        },
      },
      runStartupReconcile: false,
    });
    try {
      assert.equal(gmailSrv.mailService.isConfigured, false);
      const sendRes = await gmailSrv.mailService.send({
        to: ['approver@example.edu'],
        subject: 'Test',
        text: 'Test body',
      });
      assert.equal(sendRes.delivered, false);
      assert.equal(sendRes.configured, false);
      assert.equal(sendRes.provider, 'gmail_api');

      // Seed active applicant trying to self-approve their own pending request
      const now = new Date().toISOString();
      await gmailSrv.db.execute(
        `INSERT INTO users (
          id, display_name, email, normalized_email, password_hash,
          requested_academic_rank, approved_academic_rank,
          account_status, approval_status, email_verified, email_verified_at,
          is_owner, is_developer, created_at, updated_at
        ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)`,
        [
          'usr-self',
          'Self User',
          'self@example.edu',
          'self@example.edu',
          await hashPassword('SelfPass123!'),
          'phd',
          'phd',
          'active',
          'approved',
          true,
          now,
          true,
          false,
          now,
          now,
        ],
      );
      await gmailSrv.db.execute(
        `INSERT INTO approval_requests (
          id, user_id, display_name, normalized_email, requested_academic_rank,
          assigned_approver_label, assigned_approver_emails_json, status, expires_at, created_at
        ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10)`,
        [
          'apr-self',
          'usr-self',
          'Self User',
          'self@example.edu',
          'phd',
          'Owner',
          JSON.stringify(['self@example.edu']),
          'pending',
          new Date(Date.now() + 3600_000).toISOString(),
          now,
        ],
      );
      const loginRes = await gmailSrv.app.inject({
        method: 'POST',
        url: '/api/auth/login',
        payload: { email: 'self@example.edu', password: 'SelfPass123!' },
      });
      const tok = loginRes.json().token;
      const selfApprove = await gmailSrv.app.inject({
        method: 'POST',
        url: '/api/admin/approvals/apr-self/decision',
        headers: { authorization: `Bearer ${tok}` },
        payload: { decision: 'approve' },
      });
      assert.equal(selfApprove.statusCode, 403);
      assert.equal(selfApprove.json().code, 'SELF_APPROVAL_BLOCKED');
    } finally {
      await gmailSrv.app.close();
    }
  });

  it('validates Google Workspace service account config, signs RS256 JWT assertions, and handles provider failures honestly', async () => {
    const saEmail = 'wtmg-app@wtmgapp-518516.iam.gserviceaccount.com';
    const { privateKey, publicKey } = crypto.generateKeyPairSync('rsa', {
      modulusLength: 2048,
      privateKeyEncoding: { type: 'pkcs8', format: 'pem' },
      publicKeyEncoding: { type: 'spki', format: 'pem' },
    });

    // 1. Service account email alone is NOT configured
    const unconfSrv = await buildServer({
      configOverrides: {
        sqlitePath: ':memory:',
        emailProvider: 'gmail_service_account',
        gmailServiceAccount: {
          clientEmail: saEmail,
          privateKey: '',
          delegatedUser: '',
          from: '',
        },
      },
      runStartupReconcile: false,
    });
    try {
      assert.equal(unconfSrv.mailService.isConfigured, false);
      const res = await unconfSrv.mailService.send({
        to: ['approver@example.edu'],
        subject: 'Approval',
        text: 'Body',
      });
      assert.equal(res.delivered, false);
      assert.equal(res.configured, false);
      assert.equal(res.provider, 'gmail_service_account');
    } finally {
      await unconfSrv.app.close();
    }

    // 2. Rejects using the .iam.gserviceaccount.com identity as the sender mailbox
    const badMailboxSrv = await buildServer({
      configOverrides: {
        sqlitePath: ':memory:',
        emailProvider: 'gmail_service_account',
        gmailServiceAccount: {
          clientEmail: saEmail,
          privateKey,
          delegatedUser: saEmail,
          from: '',
        },
      },
      runStartupReconcile: false,
    });
    try {
      assert.equal(badMailboxSrv.mailService.isConfigured, false);
      const res = await badMailboxSrv.mailService.send({
        to: ['approver@example.edu'],
        subject: 'Approval',
        text: 'Body',
      });
      assert.equal(res.delivered, false);
      assert.equal(res.configured, false);
      assert.match(res.reason || '', /not a service account address/i);
    } finally {
      await badMailboxSrv.app.close();
    }

    // 3. Valid ephemeral keypair + mocked fetch: verifies RS256 JWT assertion, message id requirement, and unauthorized_client error
    const saSrv = await buildServer({
      configOverrides: {
        sqlitePath: ':memory:',
        emailProvider: 'gmail_service_account',
        gmailServiceAccount: {
          clientEmail: saEmail,
          privateKey,
          delegatedUser: 'noreply@workspace.example.edu',
          from: 'WTMG <noreply@workspace.example.edu>',
        },
      },
      runStartupReconcile: false,
    });
    const originalFetch = globalThis.fetch;
    try {
      assert.equal(saSrv.mailService.isConfigured, true);

      let capturedAssertion = '';
      let mode: 'ok' | 'no_id' | 'unauthorized_client' = 'ok';

      globalThis.fetch = (async (input: string | URL | Request, init?: RequestInit) => {
        const url = String(input);
        if (url === 'https://oauth2.googleapis.com/token') {
          const bodyParams = new URLSearchParams(String(init?.body || ''));
          assert.equal(
            bodyParams.get('grant_type'),
            'urn:ietf:params:oauth:grant-type:jwt-bearer',
          );
          capturedAssertion = bodyParams.get('assertion') || '';
          if (mode === 'unauthorized_client') {
            return new Response(JSON.stringify({ error: 'unauthorized_client' }), {
              status: 401,
              headers: { 'Content-Type': 'application/json' },
            });
          }
          return new Response(JSON.stringify({ access_token: 'mock-access-token' }), {
            status: 200,
            headers: { 'Content-Type': 'application/json' },
          });
        }
        if (url === 'https://gmail.googleapis.com/gmail/v1/users/me/messages/send') {
          const headers = new Headers(init?.headers);
          assert.equal(headers.get('authorization'), 'Bearer mock-access-token');
          return new Response(
            JSON.stringify(mode === 'no_id' ? {} : { id: 'gmail-msg-123' }),
            {
              status: 200,
              headers: { 'Content-Type': 'application/json' },
            },
          );
        }
        throw new Error(`Unexpected fetch URL: ${url}`);
      }) as typeof fetch;

      const okRes = await saSrv.mailService.send({
        to: ['approver@example.edu'],
        subject: '[WTMG] Approval request',
        text: 'Applicant details',
      });
      assert.equal(okRes.delivered, true);
      assert.equal(okRes.configured, true);
      assert.equal(okRes.provider, 'gmail_service_account');

      // Verify RS256 JWT signature and claims
      const [headerB64, payloadB64, sigB64] = capturedAssertion.split('.');
      assert.ok(headerB64 && payloadB64 && sigB64);
      const header = JSON.parse(Buffer.from(headerB64, 'base64url').toString('utf8')) as {
        alg: string;
        typ: string;
      };
      const payload = JSON.parse(Buffer.from(payloadB64, 'base64url').toString('utf8')) as {
        iss: string;
        sub: string;
        scope: string;
        aud: string;
      };
      assert.equal(header.alg, 'RS256');
      assert.equal(payload.iss, saEmail);
      assert.equal(payload.sub, 'noreply@workspace.example.edu');
      assert.equal(payload.scope, 'https://www.googleapis.com/auth/gmail.send');
      assert.equal(payload.aud, 'https://oauth2.googleapis.com/token');
      const verifier = crypto.createVerify('RSA-SHA256');
      verifier.update(`${headerB64}.${payloadB64}`);
      verifier.end();
      assert.equal(verifier.verify(publicKey, Buffer.from(sigB64, 'base64url')), true);

      // Missing message ID is NOT reported as delivered
      mode = 'no_id';
      const noIdRes = await saSrv.mailService.send({
        to: ['approver@example.edu'],
        subject: 'Approval',
        text: 'Body',
      });
      assert.equal(noIdRes.delivered, false);
      assert.match(noIdRes.reason || '', /message ID/i);

      // unauthorized_client gives actionable Domain-Wide Delegation guidance without leaking secrets
      mode = 'unauthorized_client';
      const unauthRes = await saSrv.mailService.send({
        to: ['approver@example.edu'],
        subject: 'Approval',
        text: 'Body',
      });
      assert.equal(unauthRes.delivered, false);
      assert.match(unauthRes.reason || '', /Domain-wide Delegation/i);
      assert.ok(!(unauthRes.reason || '').includes('PRIVATE KEY'));
    } finally {
      globalThis.fetch = originalFetch;
      await saSrv.app.close();
    }
  });

  it('resolves a backend approver for every applicant academic rank with safe fallback', async () => {
    const mapSrv = await buildServer({
      configOverrides: {
        sqlitePath: ':memory:',
        ownerAllowlist: new Set(['owner@example.edu']),
        developerAllowlist: new Set(['dev@example.edu']),
        roleApproverMap: {
          professor: { label: 'Dean', emails: ['dean@example.edu'] },
          postdoc: { label: 'PI Lead', emails: ['pi@example.edu'] },
          phd: { label: 'Anshul Sir', emails: [anshulEmail] },
          mtech: { label: 'M.Tech Coord', emails: [mtechCoordEmail] },
          projectStudent: { label: 'Project Coord', emails: ['proj@example.edu'] },
          intern: { label: 'Intern Lead', emails: ['intern@example.edu'] },
        },
        defaultApprover: { label: 'Default Approver', emails: ['default@example.edu'] },
      },
      runStartupReconcile: false,
    });
    try {
      const expected: Array<[Parameters<typeof resolveApproverForRank>[0], string]> = [
        ['professor', 'dean@example.edu'],
        ['postdoc', 'pi@example.edu'],
        ['phd', anshulEmail],
        ['mtech', mtechCoordEmail],
        ['projectStudent', 'proj@example.edu'],
        ['intern', 'intern@example.edu'],
        ['other', 'default@example.edu'],
      ];
      for (const [rank, email] of expected) {
        const resolved = resolveApproverForRank(rank, mapSrv.config);
        assert.equal(resolved.configured, true, `Expected approver configured for ${rank}`);
        assert.deepEqual(resolved.emails, [email]);
      }
    } finally {
      await mapSrv.app.close();
    }
  });
});
