import assert from 'node:assert/strict';
import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import { describe, it } from 'node:test';

const CODE_GS_PATH = path.resolve(process.cwd(), 'apps-script', 'Code.gs');
const CODE_GS_SOURCE = fs.readFileSync(CODE_GS_PATH, 'utf8');

function createMockGasEnv({
  props = {},
  tokenInfoHandler = null,
  mailQuota = 100,
  mailThrows = false,
  activeUserEmail = '',
} = {}) {
  const scriptProps = new Map(Object.entries(props));
  const sheets = new Map();
  const sentEmails = [];
  let lockCount = 0;
  let currentQuota = mailQuota;
  let shouldMailThrow = mailThrows;
  let currentActiveUser = activeUserEmail;

  class MockRange {
    constructor(sheet, row, col, numRows, numCols) {
      this.sheet = sheet;
      this.row = row;
      this.col = col;
      this.numRows = numRows;
      this.numCols = numCols;
    }
    setValues(matrix) {
      for (let r = 0; r < matrix.length; r++) {
        const targetRow = this.row - 1 + r;
        while (this.sheet.rows.length <= targetRow) this.sheet.rows.push([]);
        for (let c = 0; c < matrix[r].length; c++) {
          this.sheet.rows[targetRow][this.col - 1 + c] = matrix[r][c];
        }
      }
      return this;
    }
    getValues() {
      const out = [];
      for (let r = 0; r < this.numRows; r++) {
        const srcRow = this.sheet.rows[this.row - 1 + r] || [];
        const line = [];
        for (let c = 0; c < this.numCols; c++) {
          const val = srcRow[this.col - 1 + c];
          line.push(val === undefined ? '' : val);
        }
        out.push(line);
      }
      return out;
    }
    setFontWeight() {
      return this;
    }
    setNumberFormat() {
      return this;
    }
  }

  class MockSheet {
    constructor(name) {
      this.name = name;
      this.rows = [];
      this.frozen = 0;
    }
    getLastRow() {
      return this.rows.length;
    }
    getRange(row, col, numRows = 1, numCols = 1) {
      return new MockRange(this, row, col, numRows, numCols);
    }
    setFrozenRows(n) {
      this.frozen = n;
    }
  }

  const spreadsheet = {
    getName: () => 'WTMG Mock Sheet',
    getSheetByName: (name) => sheets.get(name) || null,
    insertSheet: (name) => {
      const s = new MockSheet(name);
      sheets.set(name, s);
      return s;
    },
  };

  const sandbox = {
    console,
    Date,
    Math,
    JSON,
    Object,
    Array,
    String,
    Number,
    Boolean,
    RegExp,
    Error,
    isFinite,
    encodeURIComponent,
    decodeURIComponent,
    PropertiesService: {
      getScriptProperties: () => ({
        getProperty: (k) => (scriptProps.has(k) ? String(scriptProps.get(k)) : null),
        setProperty: (k, v) => scriptProps.set(k, String(v)),
      }),
    },
    SpreadsheetApp: {
      getActiveSpreadsheet: () => spreadsheet,
      openById: () => spreadsheet,
    },
    LockService: {
      getScriptLock: () => ({
        waitLock: () => {
          lockCount += 1;
        },
        releaseLock: () => {
          lockCount = Math.max(0, lockCount - 1);
        },
      }),
    },
    UrlFetchApp: {
      fetch: (url, opts) => {
        if (url === 'https://oauth2.googleapis.com/tokeninfo' && tokenInfoHandler) {
          const out = tokenInfoHandler(opts?.payload?.id_token || '', opts);
          return {
            getResponseCode: () => out.status ?? 200,
            getContentText: () => JSON.stringify(out.body ?? {}),
          };
        }
        return { getResponseCode: () => 404, getContentText: () => '{}' };
      },
    },
    MailApp: {
      getRemainingDailyQuota: () => currentQuota,
      sendEmail: (msg) => {
        if (shouldMailThrow) throw new Error('Simulated MailApp failure');
        sentEmails.push(msg);
        currentQuota = Math.max(0, currentQuota - 1);
      },
    },
    Session: {
      getActiveUser: () => ({
        getEmail: () => currentActiveUser,
      }),
    },
    Utilities: {
      DigestAlgorithm: { SHA_256: 'SHA-256' },
      Charset: { UTF_8: 'UTF-8' },
      getUuid: () => crypto.randomUUID(),
      computeDigest: (_alg, str) => Array.from(crypto.createHash('sha256').update(String(str), 'utf8').digest()),
    },
    ContentService: {
      MimeType: { JSON: 'JSON' },
      createTextOutput: (txt) => ({
        _content: txt,
        _mime: 'TEXT',
        setMimeType(m) {
          this._mime = m;
          return this;
        },
        getContent() {
          return this._content;
        },
      }),
    },
    HtmlService: {
      XFrameOptionsMode: { DEFAULT: 'DEFAULT' },
      createHtmlOutput: (html) => ({
        _html: html,
        setTitle() {
          return this;
        },
        setXFrameOptionsMode() {
          return this;
        },
        getContent() {
          return this._html;
        },
      }),
    },
  };

  vm.runInNewContext(CODE_GS_SOURCE, sandbox, { filename: 'Code.gs' });

  return {
    ctx: sandbox,
    sheets,
    sentEmails,
    setProp: (k, v) => {
      if (v === null || v === undefined) scriptProps.delete(k);
      else scriptProps.set(k, String(v));
    },
    getQuota: () => currentQuota,
    setQuota: (q) => {
      currentQuota = q;
    },
    setMailThrows: (flag) => {
      shouldMailThrow = flag;
    },
    setActiveUser: (email) => {
      currentActiveUser = email;
    },
    getLockCount: () => lockCount,
    postJson: (body) => {
      const out = sandbox.doPost({
        parameter: {},
        postData: { contents: JSON.stringify(body), type: 'text/plain' },
      });
      return JSON.parse(out.getContent());
    },
    postForm: (params) => {
      const out = sandbox.doPost({
        parameter: params,
        postData: { contents: 'form', type: 'application/x-www-form-urlencoded' },
      });
      return out.getContent();
    },
    get: (params = {}) => sandbox.doGet({ parameter: params }).getContent(),
  };
}

function makeFakeToken(sub) {
  return `hdr.${sub}.sig`;
}

function extractTokenFromEmail(body, label) {
  const regex = new RegExp(`${label}:\\s*https:\\/\\/script\\.google\\.com\\/macros\\/s\\/[^\\s]+\\?action=review&token=([A-Za-z0-9_-]+)`);
  const m = body.match(regex);
  assert.ok(m && m[1], `Expected ${label} link token in email body:\n${body}`);
  return decodeURIComponent(m[1]);
}

describe('WTMG Google Apps Script + Sheets Auth Backend', () => {
  const WEB_APP_URL = 'https://script.google.com/macros/s/AKfycbTestDeploy123/exec';
  const CLIENT_ID = '12345-web.apps.googleusercontent.com';

  function baseProps(overrides = {}) {
    return {
      ALLOWED_GOOGLE_CLIENT_IDS: CLIENT_ID,
      WEB_APP_URL,
      ROLE_APPROVER_MAP_JSON: JSON.stringify({
        phd: { label: 'Anshul Sir', emails: ['anshul.sir@iitr.example.edu'] },
        mtech: { label: 'M.Tech Coordinator', emails: ['mtech@iitr.example.edu'] },
      }),
      DEFAULT_APPROVER_NAME: 'Default Approver',
      DEFAULT_APPROVER_EMAIL: 'owner@iitr.example.edu',
      OWNER_EMAILS: 'owner@iitr.example.edu',
      APPROVAL_TOKEN_TTL_HOURS: '72',
      ...overrides,
    };
  }

  function makeTokenVerifier(overrides = {}) {
    return (token) => {
      if (overrides[token]) return overrides[token];
      const exp = Math.floor(Date.now() / 1000) + 3600;
      if (token === makeFakeToken('sub-meera')) {
        return {
          status: 200,
          body: {
            iss: 'https://accounts.google.com',
            aud: CLIENT_ID,
            exp,
            email_verified: 'true',
            sub: 'sub-meera',
            email: 'Meera.PhD@iitr.example.edu',
            name: 'Meera <script>alert(1)</script>',
          },
        };
      }
      return { status: 400, body: { error: 'invalid_token' } };
    };
  }

  it('initializes sheets idempotently and fails closed when client IDs are unconfigured', () => {
    const env = createMockGasEnv({ props: {} });
    const setup = env.ctx.setupSpreadsheet();
    assert.equal(setup.ok, true);
    assert.ok(env.sheets.has('SignupRequests'));
    assert.ok(env.sheets.has('ApprovalTokens'));
    assert.ok(env.sheets.has('AuditLogs'));

    const res = env.postJson({
      action: 'googleAuth',
      idToken: makeFakeToken('sub-meera'),
      requestedRole: 'phd',
    });
    assert.equal(res.ok, false);
    assert.equal(res.code, 'CONFIG_ERROR');
    assert.equal(env.getLockCount(), 0);
  });

  it('rejects bad issuer, wrong audience, expired token, unverified email, and forbidden client fields', () => {
    const nowSec = Math.floor(Date.now() / 1000);
    const env = createMockGasEnv({
      props: baseProps(),
      tokenInfoHandler: makeTokenVerifier({
        [makeFakeToken('bad-iss')]: {
          status: 200,
          body: { iss: 'https://evil.example', aud: CLIENT_ID, exp: nowSec + 60, email_verified: true, sub: '1', email: 'a@b.com' },
        },
        [makeFakeToken('bad-aud')]: {
          status: 200,
          body: { iss: 'accounts.google.com', aud: 'wrong-client-id', exp: nowSec + 60, email_verified: true, sub: '1', email: 'a@b.com' },
        },
        [makeFakeToken('expired')]: {
          status: 200,
          body: { iss: 'accounts.google.com', aud: CLIENT_ID, exp: nowSec - 10, email_verified: true, sub: '1', email: 'a@b.com' },
        },
        [makeFakeToken('unverified')]: {
          status: 200,
          body: { iss: 'accounts.google.com', aud: CLIENT_ID, exp: nowSec + 60, email_verified: false, sub: '1', email: 'a@b.com' },
        },
      }),
    });

    assert.equal(env.postJson({ action: 'googleAuth', idToken: makeFakeToken('bad-iss'), requestedRole: 'phd' }).code, 'INVALID_TOKEN_ISSUER');
    assert.equal(env.postJson({ action: 'googleAuth', idToken: makeFakeToken('bad-aud'), requestedRole: 'phd' }).code, 'INVALID_TOKEN_AUDIENCE');
    assert.equal(env.postJson({ action: 'googleAuth', idToken: makeFakeToken('expired'), requestedRole: 'phd' }).code, 'TOKEN_EXPIRED');
    assert.equal(env.postJson({ action: 'googleAuth', idToken: makeFakeToken('unverified'), requestedRole: 'phd' }).code, 'EMAIL_NOT_VERIFIED');
    assert.equal(
      env.postJson({
        action: 'googleAuth',
        idToken: makeFakeToken('sub-meera'),
        requestedRole: 'phd',
        approverEmail: 'me@evil.com',
      }).code,
      'FORBIDDEN_FIELDS',
    );
    assert.equal(
      env.postJson({
        action: 'googleAuth',
        idToken: makeFakeToken('sub-meera'),
        requestedRole: 'phd',
        status: 'APPROVED',
      }).code,
      'FORBIDDEN_FIELDS',
    );
  });

  it('runs full PENDING -> GET review -> self-approval block -> POST approve -> single-use replay block -> APPROVED login flow', () => {
    const env = createMockGasEnv({
      props: baseProps(),
      tokenInfoHandler: makeTokenVerifier(),
    });
    env.ctx.setupSpreadsheet();

    // Missing role on first signup prompts role selection
    const needRole = env.postJson({
      action: 'googleAuth',
      idToken: makeFakeToken('sub-meera'),
    });
    assert.equal(needRole.ok, false);
    assert.equal(needRole.code, 'ROLE_REQUIRED');

    // First signup ignores spoofed email/displayName and neutralizes formula injection in note & mobile
    const first = env.postJson({
      action: 'googleAuth',
      idToken: makeFakeToken('sub-meera'),
      requestedRole: 'phd',
      mobileNumber: '+91 98765 43210',
      note: '=HYPERLINK("https://evil.test","click")',
      email: 'spoofed@evil.com',
      displayName: 'Spoofed Name',
    });
    assert.equal(first.ok, true);
    assert.equal(first.isNewRequest, true);
    assert.equal(first.status, 'PENDING');
    assert.equal(first.email, 'meera.phd@iitr.example.edu');
    assert.equal(first.assignedApproverLabel, 'Anshul Sir');
    assert.equal(first.approvalEmailSent, true);
    assert.equal(first.approvalEmailStatus, 'sent');

    // Formula neutralization persisted in Sheet
    const reqRows = env.sheets.get('SignupRequests').rows;
    assert.equal(reqRows.length, 2);
    assert.equal(reqRows[1][6], "'+91 98765 43210");
    assert.equal(reqRows[1][7], "'=HYPERLINK(\"https://evil.test\",\"click\")");

    // Duplicate sign-in does NOT create a second row or send another email
    const dup = env.postJson({
      action: 'googleAuth',
      idToken: makeFakeToken('sub-meera'),
      requestedRole: 'phd',
    });
    assert.equal(dup.ok, true);
    assert.equal(dup.isNewRequest, false);
    assert.equal(dup.status, 'PENDING');
    assert.equal(env.sheets.get('SignupRequests').rows.length, 2);
    assert.equal(env.sentEmails.length, 1);

    // Approver email sent ONLY to mapped PhD approver and HTML is escaped
    const mail = env.sentEmails[0];
    assert.equal(mail.to, 'anshul.sir@iitr.example.edu');
    assert.ok(!mail.htmlBody.includes('<script>'));
    assert.ok(mail.htmlBody.includes('&lt;script&gt;'));

    const approveTok = extractTokenFromEmail(mail.body, 'Approve');
    const rejectTok = extractTokenFromEmail(mail.body, 'Reject');
    assert.notEqual(approveTok, rejectTok);

    // Raw tokens are NOT stored in ApprovalTokens Sheet (only SHA-256 hex)
    const tokenRows = env.sheets.get('ApprovalTokens').rows;
    assert.equal(tokenRows.length, 3);
    assert.ok(!JSON.stringify(tokenRows).includes(approveTok));
    assert.ok(!JSON.stringify(tokenRows).includes(rejectTok));
    assert.match(tokenRows[1][3], /^[0-9a-f]{64}$/);

    // GET confirmation page does NOT mutate status and escapes XSS
    const reviewHtml = env.get({ action: 'review', token: approveTok });
    assert.ok(reviewHtml.includes('Confirm Approve Request'));
    assert.ok(!reviewHtml.includes('<script>'));
    assert.ok(reviewHtml.includes('&lt;script&gt;'));
    assert.equal(env.sheets.get('SignupRequests').rows[1][8], 'PENDING');

    // Action mismatch rejected (reject token cannot approve)
    const mismatchHtml = env.postForm({
      action: 'confirmDecision',
      token: rejectTok,
      decision: 'APPROVE',
      approverEmail: 'anshul.sir@iitr.example.edu',
    });
    assert.match(mismatchHtml, /only valid for/i);

    // Self-approval blocked
    const selfHtml = env.postForm({
      action: 'confirmDecision',
      token: approveTok,
      decision: 'APPROVE',
      approverEmail: 'meera.phd@iitr.example.edu',
    });
    assert.match(selfHtml, /cannot approve or reject their own/i);

    // Unauthorized approver blocked
    const unauthHtml = env.postForm({
      action: 'confirmDecision',
      token: approveTok,
      decision: 'APPROVE',
      approverEmail: 'stranger@iitr.example.edu',
    });
    assert.match(unauthHtml, /not authorized/i);

    // Authorized approver confirms via explicit POST
    const okHtml = env.postForm({
      action: 'confirmDecision',
      token: approveTok,
      decision: 'APPROVE',
      approverEmail: 'anshul.sir@iitr.example.edu',
      approvedRole: 'phd',
      decisionNote: 'Welcome to WTMG!',
    });
    assert.match(okHtml, /Request Approved/i);
    assert.equal(env.sentEmails.length, 2);
    assert.equal(env.sentEmails[1].to, 'meera.phd@iitr.example.edu');
    assert.match(env.sentEmails[1].subject, /approved/i);

    // Replay on BOTH Approve and Reject tokens is rejected
    assert.match(env.get({ action: 'review', token: approveTok }), /Already Used|Already Decided/i);
    assert.match(env.get({ action: 'review', token: rejectTok }), /Already Used|Already Decided/i);

    // Subsequent Google sign-in returns APPROVED from Sheet
    const later = env.postJson({
      action: 'checkStatus',
      idToken: makeFakeToken('sub-meera'),
    });
    assert.equal(later.ok, true);
    assert.equal(later.status, 'APPROVED');
    assert.equal(later.approvedRole, 'phd');
    assert.equal(env.getLockCount(), 0);
  });

  it('reports quota exhaustion and MailApp failures honestly without claiming email was sent', () => {
    const quotaEnv = createMockGasEnv({
      props: baseProps(),
      tokenInfoHandler: makeTokenVerifier(),
      mailQuota: 0,
    });
    quotaEnv.ctx.setupSpreadsheet();
    const qRes = quotaEnv.postJson({
      action: 'googleAuth',
      idToken: makeFakeToken('sub-meera'),
      requestedRole: 'phd',
    });
    assert.equal(qRes.ok, true);
    assert.equal(qRes.status, 'PENDING');
    assert.equal(qRes.approvalEmailSent, false);
    assert.equal(qRes.approvalEmailStatus, 'quota_exceeded');
    assert.match(qRes.message, /no approval email was sent/i);

    const failEnv = createMockGasEnv({
      props: baseProps(),
      tokenInfoHandler: makeTokenVerifier(),
      mailQuota: 10,
      mailThrows: true,
    });
    failEnv.ctx.setupSpreadsheet();
    const fRes = failEnv.postJson({
      action: 'googleAuth',
      idToken: makeFakeToken('sub-meera'),
      requestedRole: 'phd',
    });
    assert.equal(fRes.ok, true);
    assert.equal(fRes.status, 'PENDING');
    assert.equal(fRes.approvalEmailSent, false);
    assert.equal(fRes.approvalEmailStatus, 'failed');
    assert.match(fRes.message, /failed/i);
  });

  it('returns UNREGISTERED on checkStatus and ROLE_REQUIRED on googleAuth for new users without creating a row', () => {
    const env = createMockGasEnv({
      props: baseProps(),
      tokenInfoHandler: makeTokenVerifier(),
    });
    env.ctx.setupSpreadsheet();

    const checkRes = env.postJson({
      action: 'checkStatus',
      idToken: makeFakeToken('sub-meera'),
    });
    assert.equal(checkRes.ok, true);
    assert.equal(checkRes.code, 'NOT_REGISTERED');
    assert.equal(checkRes.status, 'UNREGISTERED');
    assert.equal(env.sheets.get('SignupRequests').rows.length, 1);

    const noRoleRes = env.postJson({
      action: 'googleAuth',
      idToken: makeFakeToken('sub-meera'),
    });
    assert.equal(noRoleRes.ok, false);
    assert.equal(noRoleRes.code, 'ROLE_REQUIRED');
    assert.equal(env.sheets.get('SignupRequests').rows.length, 1);
  });

  it('enforces admin auth, blocks forbidden fields/non-pending/missing requests, replaces tokens, and resends to updated recipients', () => {
    const exp = Math.floor(Date.now() / 1000) + 3600;
    const ownerToken = makeFakeToken('sub-owner');
    const nonAdminToken = makeFakeToken('sub-random');

    const env = createMockGasEnv({
      props: baseProps({
        OWNER_EMAILS: 'mohit.admin@example.edu',
        ADMIN_EMAILS: 'ops.admin@example.edu',
        ROLE_APPROVER_MAP_JSON: JSON.stringify({
          phd: { label: 'PhD Approvers', emails: ['anshulyadav.iitr@gmail.com'] },
        }),
      }),
      activeUserEmail: 'mohit.admin@example.edu',
      tokenInfoHandler: makeTokenVerifier({
        [ownerToken]: {
          status: 200,
          body: {
            iss: 'https://accounts.google.com',
            aud: CLIENT_ID,
            exp,
            email_verified: 'true',
            sub: 'sub-owner',
            email: 'mohit.admin@example.edu',
            name: 'Owner Admin',
          },
        },
        [nonAdminToken]: {
          status: 200,
          body: {
            iss: 'https://accounts.google.com',
            aud: CLIENT_ID,
            exp,
            email_verified: 'true',
            sub: 'sub-random',
            email: 'random.user@example.edu',
            name: 'Random User',
          },
        },
      }),
    });
    env.ctx.setupSpreadsheet();

    // Create initial pending request routed only to anshulyadav.iitr@gmail.com
    const created = env.postJson({
      action: 'googleAuth',
      idToken: makeFakeToken('sub-meera'),
      requestedRole: 'phd',
      mobileNumber: '+91 98765 43210',
      note: 'Initial note',
    });
    assert.equal(created.ok, true);
    assert.equal(created.status, 'PENDING');
    assert.equal(env.sentEmails.length, 1);
    assert.equal(env.sentEmails[0].to, 'anshulyadav.iitr@gmail.com');
    const oldApproveTok = extractTokenFromEmail(env.sentEmails[0].body, 'Approve');
    const oldRejectTok = extractTokenFromEmail(env.sentEmails[0].body, 'Reject');

    // GET never resends emails
    const getRes = env.get({ action: 'resendApprovalRequest', requestId: created.requestId });
    assert.doesNotMatch(getRes, /RESENT/);
    assert.equal(env.sentEmails.length, 1);

    // Reject missing ID token
    const noAuth = env.postJson({
      action: 'resendApprovalRequest',
      requestId: created.requestId,
    });
    assert.equal(noAuth.ok, false);
    assert.equal(noAuth.code, 'ID_TOKEN_REQUIRED');

    // Reject forbidden client-supplied recipient override
    const forbiddenRes = env.postJson({
      action: 'resendApprovalRequest',
      idToken: ownerToken,
      requestId: created.requestId,
      recipients: ['evil@example.com'],
    });
    assert.equal(forbiddenRes.ok, false);
    assert.equal(forbiddenRes.code, 'FORBIDDEN_FIELDS');

    // Reject non-admin verified Google user
    const unauth = env.postJson({
      action: 'resendApprovalRequest',
      idToken: nonAdminToken,
      requestId: created.requestId,
    });
    assert.equal(unauth.ok, false);
    assert.equal(unauth.code, 'UNAUTHORIZED_ADMIN');

    // Reject missing requestId & unknown requestId
    assert.equal(
      env.postJson({ action: 'resendApprovalRequest', idToken: ownerToken }).code,
      'REQUEST_ID_REQUIRED'
    );
    assert.equal(
      env.postJson({ action: 'resendApprovalRequest', idToken: ownerToken, requestId: 'req_missing' }).code,
      'REQUEST_NOT_FOUND'
    );

    // Update ROLE_APPROVER_MAP_JSON to include BOTH anshulyadav.iitr@gmail.com and reaquaflow@gmail.com
    env.setProp(
      'ROLE_APPROVER_MAP_JSON',
      JSON.stringify({
        phd: {
          label: 'PhD Approvers',
          emails: ['anshulyadav.iitr@gmail.com', 'reaquaflow@gmail.com'],
        },
      })
    );

    // Insufficient quota preserves existing unused tokens and reports failure honestly
    env.setQuota(1);
    const quotaFail = env.postJson({
      action: 'resendApprovalRequest',
      idToken: ownerToken,
      requestId: created.requestId,
    });
    assert.equal(quotaFail.ok, false);
    assert.equal(quotaFail.code, 'QUOTA_EXCEEDED');
    assert.equal(quotaFail.approvalEmailSent, false);
    assert.match(env.get({ action: 'review', token: oldApproveTok }), /Confirm Member Approval/i);

    // MailApp send failure invalidates newly issued unsent tokens and reports failure accurately
    env.setQuota(20);
    env.setMailThrows(true);
    const sendFail = env.postJson({
      action: 'resendApprovalRequest',
      idToken: ownerToken,
      requestId: created.requestId,
    });
    assert.equal(sendFail.ok, false);
    assert.equal(sendFail.code, 'EMAIL_SEND_FAILED');
    assert.equal(sendFail.approvalEmailSent, false);
    assert.equal(env.sentEmails.length, 1);

    // Successful resend sends to BOTH recipients, invalidates old links, updates row in place, logs audit
    env.setMailThrows(false);
    const resent = env.postJson({
      action: 'resendApprovalRequest',
      idToken: ownerToken,
      requestId: created.requestId,
    });
    assert.equal(resent.ok, true);
    assert.equal(resent.code, 'RESENT');
    assert.equal(resent.status, 'PENDING');
    assert.equal(resent.approvalEmailSent, true);
    assert.deepEqual(resent.assignedApproverEmails, [
      'anshulyadav.iitr@gmail.com',
      'reaquaflow@gmail.com',
    ]);
    assert.equal(env.sentEmails.length, 2);
    assert.equal(
      env.sentEmails[1].to,
      'anshulyadav.iitr@gmail.com,reaquaflow@gmail.com'
    );
    assert.match(env.sentEmails[1].subject, /Resent/i);
    assert.doesNotMatch(env.sentEmails[1].body, /'\+91/);

    // No duplicate row created; existing row updated with both approver emails & status stays PENDING
    const reqRows = env.sheets.get('SignupRequests').rows;
    assert.equal(reqRows.length, 2);
    assert.equal(reqRows[1][8], 'PENDING');
    assert.equal(reqRows[1][10], 'anshulyadav.iitr@gmail.com,reaquaflow@gmail.com');
    assert.equal(reqRows[1][11], 'sent');

    // Old links are invalidated
    assert.match(env.get({ action: 'review', token: oldApproveTok }), /Already Used/i);
    assert.match(env.get({ action: 'review', token: oldRejectTok }), /Already Used/i);

    // New tokens are stored ONLY as SHA-256 hashes (never raw tokens in Sheets or AuditLogs)
    const newApproveTok = extractTokenFromEmail(env.sentEmails[1].body, 'Approve');
    const allTokenText = JSON.stringify(env.sheets.get('ApprovalTokens').rows);
    const allAuditText = JSON.stringify(env.sheets.get('AuditLogs').rows);
    assert.doesNotMatch(allTokenText, new RegExp(newApproveTok));
    assert.doesNotMatch(allAuditText, new RegExp(newApproveTok));
    assert.match(allAuditText, /approval_request_resent/);
    assert.match(allAuditText, /reaquaflow@gmail\.com/);

    // Editor helper blocks non-admin and succeeds for owner
    env.setActiveUser('not-admin@example.edu');
    assert.equal(env.ctx.resendPendingRequestAsOwner(created.requestId).code, 'UNAUTHORIZED_ADMIN');
    env.setActiveUser('mohit.admin@example.edu');
    const editorResent = env.ctx.resendPendingRequestAsOwner(created.requestId);
    assert.equal(editorResent.ok, true);
    assert.equal(env.sentEmails.length, 3);
    assert.equal(env.sentEmails[2].to, 'anshulyadav.iitr@gmail.com,reaquaflow@gmail.com');

    // Newly added recipient reaquaflow@gmail.com can approve using the latest token
    const latestApproveTok = extractTokenFromEmail(env.sentEmails[2].body, 'Approve');
    const approveHtml = env.postForm({
      action: 'confirmDecision',
      token: latestApproveTok,
      decision: 'APPROVE',
      approverEmail: 'reaquaflow@gmail.com',
      approvedRole: 'phd',
    });
    assert.match(approveHtml, /Request Approved/i);

    // Non-pending (APPROVED) request can no longer be resent
    const afterApproved = env.postJson({
      action: 'resendApprovalRequest',
      idToken: ownerToken,
      requestId: created.requestId,
    });
    assert.equal(afterApproved.ok, false);
    assert.equal(afterApproved.code, 'NOT_PENDING');
    assert.equal(afterApproved.status, 'APPROVED');
    assert.equal(env.getLockCount(), 0);
  });

  it('returns NO_APPROVER_CONFIGURED when role, default, and owner approvers are empty on resend', () => {
    const exp = Math.floor(Date.now() / 1000) + 3600;
    const adminToken = makeFakeToken('sub-admin');
    const env = createMockGasEnv({
      props: baseProps({
        OWNER_EMAILS: '',
        ADMIN_EMAILS: 'ops.admin@example.edu',
        DEFAULT_APPROVER_EMAIL: '',
        ROLE_APPROVER_MAP_JSON: JSON.stringify({
          phd: { label: 'PhD Approvers', emails: ['anshulyadav.iitr@gmail.com'] },
        }),
      }),
      tokenInfoHandler: makeTokenVerifier({
        [adminToken]: {
          status: 200,
          body: {
            iss: 'https://accounts.google.com',
            aud: CLIENT_ID,
            exp,
            email_verified: 'true',
            sub: 'sub-admin',
            email: 'ops.admin@example.edu',
            name: 'Ops Admin',
          },
        },
      }),
    });
    env.ctx.setupSpreadsheet();
    const created = env.postJson({
      action: 'googleAuth',
      idToken: makeFakeToken('sub-meera'),
      requestedRole: 'phd',
    });
    assert.equal(created.ok, true);

    env.setProp('ROLE_APPROVER_MAP_JSON', '{}');
    const noApproverRes = env.postJson({
      action: 'resendApprovalRequest',
      idToken: adminToken,
      requestId: created.requestId,
    });
    assert.equal(noApproverRes.ok, false);
    assert.equal(noApproverRes.code, 'NO_APPROVER_CONFIGURED');
    assert.equal(noApproverRes.approvalEmailSent, false);
    assert.equal(env.sentEmails.length, 1);

    // Adding OWNER_EMAILS fallback lets resend succeed
    env.setProp('OWNER_EMAILS', 'mohit.admin@example.edu');
    const fallbackRes = env.postJson({
      action: 'resendApprovalRequest',
      idToken: adminToken,
      requestId: created.requestId,
    });
    assert.equal(fallbackRes.ok, true);
    assert.deepEqual(fallbackRes.assignedApproverEmails, ['mohit.admin@example.edu']);
  });
});
