/**
 * WTMG Free-Tier Admin-Approved Signup Backend (Google Apps Script + Google Sheets)
 *
 * Architecture:
 * - Flutter sends a Google OAuth ID token over HTTPS.
 * - This script validates the token with Google (issuer, audience/client ID, expiry,
 *   verified email), checks or creates a signup request row in Google Sheets under
 *   LockService, emails the role-configured approver with single-use hashed expiring
 *   Approve/Reject confirmation links, and processes explicit POST confirmations.
 *
 * Security invariants:
 * - All configuration lives in Script Properties (never hardcoded here or in Flutter).
 * - Never trust identity, status, or approver fields supplied by the client.
 * - GET requests NEVER mutate approval state (protects against email link scanners).
 * - Only SHA-256 hashes of approval tokens are stored in the Sheet.
 * - Self-approval is explicitly blocked on the server.
 * - Text written to Sheets is neutralized against formula injection.
 * - Dynamic HTML output is strictly escaped.
 */

var SHEET_NAMES = {
  SIGNUP_REQUESTS: 'SignupRequests',
  APPROVAL_TOKENS: 'ApprovalTokens',
  AUDIT_LOGS: 'AuditLogs',
};

var SIGNUP_HEADERS = [
  'request_id',
  'google_sub',
  'email',
  'display_name',
  'requested_role',
  'approved_role',
  'mobile_number',
  'note',
  'status',
  'assigned_approver_label',
  'assigned_approver_emails',
  'approval_email_status',
  'approval_email_error',
  'decision_email_status',
  'decided_by',
  'decided_at',
  'decision_note',
  'created_at',
  'updated_at',
];

var TOKEN_HEADERS = [
  'token_id',
  'request_id',
  'action',
  'token_hash',
  'recipient_email',
  'expires_at',
  'used_at',
  'used_by',
  'created_at',
];

var AUDIT_HEADERS = [
  'event_id',
  'timestamp',
  'event_type',
  'request_id',
  'actor_email',
  'details_json',
];

var ALLOWED_ROLES = [
  'professor',
  'postdoc',
  'phd',
  'mtech',
  'projectStudent',
  'intern',
  'other',
];

var ROLE_LABELS = {
  professor: 'Professor / Group Head',
  postdoc: 'Postdoctoral Researcher',
  phd: 'PhD Scholar',
  mtech: 'M.Tech Scholar',
  projectStudent: 'Project Student',
  intern: 'Intern',
  other: 'Other member',
};

var FORBIDDEN_CLIENT_FIELDS = [
  'status',
  'approvalStatus',
  'approval_status',
  'approved',
  'isAdmin',
  'is_admin',
  'isOwner',
  'is_owner',
  'isDeveloper',
  'is_developer',
  'isCategoryAdmin',
  'is_category_admin',
  'approverEmail',
  'approver_email',
  'approverEmails',
  'approver_emails',
  'assignedApproverEmails',
  'assigned_approver_emails',
  'roleApproverMap',
  'role_approver_map',
  'decidedBy',
  'decided_by',
  'decidedAt',
  'decided_at',
  'approvedRole',
  'approved_role',
  'recipients',
  'recipientEmails',
  'recipient_emails',
  'to',
  'toEmail',
  'to_email',
  'toEmails',
  'to_emails',
];

var GOOGLE_TOKENINFO_URL = 'https://oauth2.googleapis.com/tokeninfo';
var DEFAULT_TOKEN_TTL_HOURS = 72;
var LOCK_TIMEOUT_MS = 15000;
var MAX_NOTE_LENGTH = 500;
var MAX_DECISION_NOTE_LENGTH = 300;
var WEB_APP_URL_REGEX = /^https:\/\/script\.google\.com\/(?:a\/[^/]+\/)?macros\/s\/[A-Za-z0-9_-]+\/exec$/;

// =============================================================================
// Public Apps Script Entry Points
// =============================================================================

/**
 * Idempotently creates the required tabs, frozen headers, and plain-text formatting.
 * Safe to run multiple times — never deletes existing rows.
 */
function setupSpreadsheet() {
  var lock = LockService.getScriptLock();
  lock.waitLock(LOCK_TIMEOUT_MS);
  try {
    var ss = getSpreadsheet_();
    var created = [];
    created.push(ensureSheetWithHeaders_(ss, SHEET_NAMES.SIGNUP_REQUESTS, SIGNUP_HEADERS));
    created.push(ensureSheetWithHeaders_(ss, SHEET_NAMES.APPROVAL_TOKENS, TOKEN_HEADERS));
    created.push(ensureSheetWithHeaders_(ss, SHEET_NAMES.AUDIT_LOGS, AUDIT_HEADERS));
    return {
      ok: true,
      spreadsheetName: ss.getName(),
      sheets: [
        SHEET_NAMES.SIGNUP_REQUESTS,
        SHEET_NAMES.APPROVAL_TOKENS,
        SHEET_NAMES.AUDIT_LOGS,
      ],
      initialized: created,
    };
  } finally {
    lock.releaseLock();
  }
}

/**
 * HTTP GET handler.
 * - ?action=review&token=<raw> : Renders a read-only HTML confirmation page.
 *   NEVER changes approval status on GET (protects against email link scanners).
 * - Default : Returns a minimal health payload (no secrets or user data).
 */
function doGet(e) {
  var params = (e && e.parameter) || {};
  var action = String(params.action || '').trim();
  if (action === 'review') {
    return handleReviewPageGet_(String(params.token || '').trim());
  }

  var cfg = getConfig_();
  return jsonResponse_({
    ok: true,
    service: 'wtmg-apps-script-auth',
    version: '1.1.0',
    configured: cfg.allowedClientIds.length > 0 && isValidWebAppUrl_(cfg.webAppUrl),
    requireApproverGoogleOAuth: cfg.requireApproverGoogleOAuth,
  });
}

/**
 * HTTP POST handler.
 * Supports:
 * - JSON body sent as application/json or text/plain (avoids CORS preflight on Flutter Web).
 * - HTML form POST (application/x-www-form-urlencoded) for explicit approval confirmation.
 */
function doPost(e) {
  var parsed = parsePostPayload_(e);
  var payload = parsed.data || {};
  var action = String(payload.action || '').trim();

  if (action === 'googleAuth' || action === 'checkStatus') {
    return jsonResponse_(handleGoogleAuth_(payload, action === 'checkStatus'));
  }

  if (action === 'confirmDecision') {
    var result = handleConfirmDecision_(payload);
    if (parsed.isFormPost) {
      return renderDecisionResultHtml_(result);
    }
    return jsonResponse_(result);
  }

  if (action === 'resendApprovalRequest') {
    return jsonResponse_(handleResendApprovalRequest_(payload));
  }

  var errPayload = {
    ok: false,
    code: 'UNKNOWN_ACTION',
    message: 'Unsupported action. Expected googleAuth, checkStatus, confirmDecision, or resendApprovalRequest.',
  };
  if (parsed.isFormPost) {
    return renderHtmlPage_('Invalid Request', '<p>' + escapeHtml_(errPayload.message) + '</p>', '#B42318');
  }
  return jsonResponse_(errPayload);
}

/**
 * Manual Apps Script Editor helper for authorized owners/admins.
 * Not exposed to doGet or doPost (HTTP callers MUST use POST action="resendApprovalRequest"
 * with a verified Google ID token).
 *
 * Usage in Apps Script Editor:
 *   function resendOne() {
 *     Logger.log(JSON.stringify(resendPendingRequestAsOwner('req_xxxxxxxxxxxxxxxx'), null, 2));
 *   }
 */
function resendPendingRequestAsOwner(requestId) {
  var cfg = getConfig_();
  var actorEmail = normalizeEmail_(Session.getActiveUser().getEmail());
  if (!actorEmail || actorEmail.indexOf('@') === -1) {
    return {
      ok: false,
      code: 'ADMIN_IDENTITY_UNAVAILABLE',
      message: 'Could not determine the active Apps Script editor email. Use the authenticated POST endpoint with a verified Google ID token.',
    };
  }
  if (!isAuthorizedAdminEmail_(actorEmail, cfg)) {
    safeAuditLog_(null, 'unauthorized_resend_attempt', String(requestId || '').trim(), actorEmail, {
      source: 'editor',
      reason: 'not_in_admin_allowlist',
    });
    return {
      ok: false,
      code: 'UNAUTHORIZED_ADMIN',
      message: 'Your Google account (' + actorEmail + ') is not listed in OWNER_EMAILS or ADMIN_EMAILS.',
    };
  }
  return executeResendApproval_(requestId, actorEmail, cfg, 'editor');
}

// =============================================================================
// Core Flows
// =============================================================================

function handleGoogleAuth_(payload, statusOnly) {
  var cfg = getConfig_();
  if (cfg.allowedClientIds.length === 0) {
    return {
      ok: false,
      code: 'CONFIG_ERROR',
      message: 'ALLOWED_GOOGLE_CLIENT_IDS is not configured in Apps Script Properties.',
    };
  }

  var forbidden = findForbiddenFields_(payload);
  if (forbidden.length > 0) {
    safeAuditLog_(null, 'forbidden_fields_rejected', '', '', {
      fields: forbidden,
    });
    return {
      ok: false,
      code: 'FORBIDDEN_FIELDS',
      message: 'Client-supplied status, identity, or approver fields are not allowed: ' + forbidden.join(', '),
    };
  }

  var idToken = String(payload.idToken || '').trim();
  if (!idToken) {
    return {
      ok: false,
      code: 'ID_TOKEN_REQUIRED',
      message: 'A valid Google ID token is required.',
    };
  }

  var verified = verifyGoogleIdToken_(idToken, cfg.allowedClientIds);
  if (!verified.ok) {
    return verified;
  }

  var sub = verified.sub;
  var email = verified.email;
  var displayName = verified.name;

  var lock = LockService.getScriptLock();
  try {
    lock.waitLock(LOCK_TIMEOUT_MS);
  } catch (lockErr) {
    return {
      ok: false,
      code: 'BUSY',
      message: 'The signup service is busy handling another request. Please try again in a moment.',
    };
  }

  try {
    var ss = getSpreadsheet_();
    ensureSheetWithHeaders_(ss, SHEET_NAMES.SIGNUP_REQUESTS, SIGNUP_HEADERS);
    ensureSheetWithHeaders_(ss, SHEET_NAMES.APPROVAL_TOKENS, TOKEN_HEADERS);
    ensureSheetWithHeaders_(ss, SHEET_NAMES.AUDIT_LOGS, AUDIT_HEADERS);

    var reqSheet = ss.getSheetByName(SHEET_NAMES.SIGNUP_REQUESTS);
    var tokenSheet = ss.getSheetByName(SHEET_NAMES.APPROVAL_TOKENS);
    var auditSheet = ss.getSheetByName(SHEET_NAMES.AUDIT_LOGS);

    var existing = findSignupRequestBySubOrEmail_(reqSheet, sub, email);
    if (existing) {
      if (existing.google_sub && existing.google_sub !== sub) {
        appendAuditLog_(auditSheet, 'identity_mismatch', existing.request_id, email, {
          reason: 'different_google_sub_for_existing_email',
        });
        return {
          ok: false,
          code: 'IDENTITY_MISMATCH',
          message: 'This email address is already linked to a different Google account.',
        };
      }

      var existingStatus = normalizeStatus_(existing.status);
      return buildAuthStatusResponse_(existing, existingStatus, false);
    }

    if (statusOnly) {
      return {
        ok: true,
        code: 'NOT_REGISTERED',
        status: 'UNREGISTERED',
        email: email,
        displayName: displayName,
        message: 'No WTMG signup request exists for this Google account yet. Select your role to submit a request.',
      };
    }

    var role = normalizeRole_(payload.requestedRole);
    if (!role) {
      return {
        ok: false,
        code: 'ROLE_REQUIRED',
        email: email,
        displayName: displayName,
        message: 'Please select your academic role before submitting your first Google sign-up request.',
      };
    }

    var mobileCheck = validateMobileNumber_(payload.mobileNumber);
    if (!mobileCheck.ok) {
      return {
        ok: false,
        code: 'INVALID_MOBILE_NUMBER',
        message: mobileCheck.error,
      };
    }

    var note = String(payload.note || '').trim().slice(0, MAX_NOTE_LENGTH);
    var approver = resolveApproverForRole_(role, cfg);
    var nowIso = new Date().toISOString();
    var requestId = generateRequestId_();

    var approvalEmailStatus = 'not_configured';
    var approvalEmailError = '';

    if (!approver.configured || approver.emails.length === 0) {
      approvalEmailStatus = 'not_configured';
      approvalEmailError = 'No approver email is configured in Script Properties for role "' + role + '".';
    } else if (!isValidWebAppUrl_(cfg.webAppUrl)) {
      approvalEmailStatus = 'not_configured';
      approvalEmailError = 'WEB_APP_URL is not configured with a valid Apps Script HTTPS /exec URL.';
    } else {
      var tokenPair = createApprovalTokenPair_(
        tokenSheet,
        requestId,
        approver.emails,
        cfg.tokenTtlHours,
        nowIso
      );
      var emailResult = sendApprovalRequestEmail_({
        webAppUrl: cfg.webAppUrl,
        approverLabel: approver.label,
        approverEmails: approver.emails,
        requestId: requestId,
        displayName: displayName,
        email: email,
        role: role,
        mobileNumber: mobileCheck.value,
        note: note,
        approveToken: tokenPair.approveToken,
        rejectToken: tokenPair.rejectToken,
        ttlHours: cfg.tokenTtlHours,
      });
      approvalEmailStatus = emailResult.status;
      approvalEmailError = emailResult.error || '';
    }

    var record = {
      request_id: requestId,
      google_sub: sub,
      email: email,
      display_name: displayName,
      requested_role: role,
      approved_role: '',
      mobile_number: mobileCheck.value,
      note: note,
      status: 'PENDING',
      assigned_approver_label: approver.label,
      assigned_approver_emails: approver.emails.join(','),
      approval_email_status: approvalEmailStatus,
      approval_email_error: approvalEmailError,
      decision_email_status: '',
      decided_by: '',
      decided_at: '',
      decision_note: '',
      created_at: nowIso,
      updated_at: nowIso,
    };

    appendRecord_(reqSheet, SIGNUP_HEADERS, record);
    appendAuditLog_(auditSheet, 'signup_request_created', requestId, email, {
      requestedRole: role,
      approverConfigured: approver.configured,
      approverLabel: approver.label,
      approvalEmailStatus: approvalEmailStatus,
    });

    return buildAuthStatusResponse_(record, 'PENDING', true);
  } catch (err) {
    return {
      ok: false,
      code: 'SERVER_ERROR',
      message: 'Unable to process signup request: ' + safeErrorMessage_(err),
    };
  } finally {
    lock.releaseLock();
  }
}

function handleResendApprovalRequest_(payload) {
  var cfg = getConfig_();
  if (cfg.allowedClientIds.length === 0) {
    return {
      ok: false,
      code: 'CONFIG_ERROR',
      message: 'ALLOWED_GOOGLE_CLIENT_IDS is not configured in Apps Script Properties.',
    };
  }

  var adminAllowlistCount = cfg.ownerEmails.length + cfg.adminEmails.length;
  if (adminAllowlistCount === 0) {
    return {
      ok: false,
      code: 'CONFIG_ERROR',
      message: 'OWNER_EMAILS or ADMIN_EMAILS must be configured in Apps Script Properties before resending requests.',
    };
  }

  var forbidden = findForbiddenFields_(payload);
  if (forbidden.length > 0) {
    safeAuditLog_(null, 'forbidden_fields_rejected', String(payload.requestId || '').trim(), '', {
      action: 'resendApprovalRequest',
      fields: forbidden,
    });
    return {
      ok: false,
      code: 'FORBIDDEN_FIELDS',
      message: 'Client-supplied recipient, status, or approver fields are not allowed: ' + forbidden.join(', '),
    };
  }

  var idToken = String(payload.idToken || '').trim();
  if (!idToken) {
    return {
      ok: false,
      code: 'ID_TOKEN_REQUIRED',
      message: 'A valid administrator Google ID token is required to resend an approval request.',
    };
  }

  var verified = verifyGoogleIdToken_(idToken, cfg.allowedClientIds);
  if (!verified.ok) {
    return verified;
  }

  var actorEmail = verified.email;
  var requestId = String(payload.requestId || '').trim();
  if (!isAuthorizedAdminEmail_(actorEmail, cfg)) {
    safeAuditLog_(null, 'unauthorized_resend_attempt', requestId, actorEmail, {
      source: 'post_api',
      reason: 'not_in_admin_allowlist',
    });
    return {
      ok: false,
      code: 'UNAUTHORIZED_ADMIN',
      message: 'This Google account is not authorized to resend approval requests.',
    };
  }

  return executeResendApproval_(requestId, actorEmail, cfg, 'post_api');
}

function executeResendApproval_(rawRequestId, actorEmail, cfg, source) {
  var requestId = String(rawRequestId || '').trim();
  if (!requestId) {
    return {
      ok: false,
      code: 'REQUEST_ID_REQUIRED',
      message: 'A non-empty requestId is required to resend an approval request.',
    };
  }

  var lock = LockService.getScriptLock();
  try {
    lock.waitLock(LOCK_TIMEOUT_MS);
  } catch (lockErr) {
    return {
      ok: false,
      code: 'BUSY',
      message: 'The signup service is busy handling another request. Please try again in a moment.',
    };
  }

  try {
    var ss = getSpreadsheet_();
    var reqSheet = ss.getSheetByName(SHEET_NAMES.SIGNUP_REQUESTS);
    var tokenSheet = ss.getSheetByName(SHEET_NAMES.APPROVAL_TOKENS);
    var auditSheet = ss.getSheetByName(SHEET_NAMES.AUDIT_LOGS);

    if (!reqSheet || !tokenSheet) {
      return {
        ok: false,
        code: 'SETUP_INCOMPLETE',
        message: 'Spreadsheet tabs are not initialized. Run setupSpreadsheet() first.',
      };
    }

    var reqEntry = findSignupRequestById_(reqSheet, requestId);
    if (!reqEntry) {
      safeAuditLog_(auditSheet, 'approval_request_resend_failed', requestId, actorEmail, {
        source: source,
        reason: 'request_not_found',
      });
      return {
        ok: false,
        code: 'REQUEST_NOT_FOUND',
        requestId: requestId,
        message: 'No signup request was found with request ID "' + requestId + '".',
      };
    }

    var req = reqEntry.record;
    var currentStatus = normalizeStatus_(req.status);
    if (currentStatus !== 'PENDING') {
      appendAuditLog_(auditSheet, 'approval_request_resend_failed', req.request_id, actorEmail, {
        source: source,
        reason: 'not_pending',
        currentStatus: currentStatus,
      });
      return {
        ok: false,
        code: 'NOT_PENDING',
        requestId: req.request_id,
        status: currentStatus,
        message: 'Only PENDING signup requests can be resent. Current status is ' + currentStatus + '.',
      };
    }

    var role = normalizeRole_(req.requested_role) || req.requested_role;
    var approver = resolveApproverForRole_(role, cfg);
    var previousApprovers = parseEmailList_(req.assigned_approver_emails);
    var nowIso = new Date().toISOString();

    if (!approver.configured || approver.emails.length === 0) {
      var noApproverErr = 'No approver email is configured in Script Properties for role "' + role + '".';
      req.assigned_approver_label = '';
      req.assigned_approver_emails = '';
      req.approval_email_status = 'not_configured';
      req.approval_email_error = noApproverErr;
      req.updated_at = nowIso;
      updateRowFromRecord_(reqSheet, reqEntry.rowIndex, SIGNUP_HEADERS, req);
      appendAuditLog_(auditSheet, 'approval_request_resend_failed', req.request_id, actorEmail, {
        source: source,
        requestedRole: role,
        recipients: [],
        previousApprovers: previousApprovers,
        approvalEmailStatus: 'not_configured',
        error: noApproverErr,
      });
      return {
        ok: false,
        code: 'NO_APPROVER_CONFIGURED',
        requestId: req.request_id,
        status: 'PENDING',
        approvalEmailSent: false,
        approvalEmailStatus: 'not_configured',
        approvalEmailError: noApproverErr,
        message: noApproverErr,
      };
    }

    if (!isValidWebAppUrl_(cfg.webAppUrl)) {
      var badUrlErr = 'WEB_APP_URL is not configured with a valid Apps Script HTTPS /exec URL.';
      req.assigned_approver_label = approver.label;
      req.assigned_approver_emails = approver.emails.join(',');
      req.approval_email_status = 'not_configured';
      req.approval_email_error = badUrlErr;
      req.updated_at = nowIso;
      updateRowFromRecord_(reqSheet, reqEntry.rowIndex, SIGNUP_HEADERS, req);
      appendAuditLog_(auditSheet, 'approval_request_resend_failed', req.request_id, actorEmail, {
        source: source,
        requestedRole: role,
        recipients: approver.emails,
        previousApprovers: previousApprovers,
        approvalEmailStatus: 'not_configured',
        error: badUrlErr,
      });
      return {
        ok: false,
        code: 'CONFIG_ERROR',
        requestId: req.request_id,
        status: 'PENDING',
        approvalEmailSent: false,
        approvalEmailStatus: 'not_configured',
        approvalEmailError: badUrlErr,
        message: badUrlErr,
      };
    }

    // Check MailApp daily quota BEFORE invalidating existing unused tokens so
    // live links in an approver's inbox are preserved if quota is exhausted.
    var remainingQuota = 0;
    try {
      remainingQuota = MailApp.getRemainingDailyQuota();
    } catch (quotaErr) {
      var quotaCheckErr = 'Unable to check Apps Script daily email quota: ' + safeErrorMessage_(quotaErr);
      req.assigned_approver_label = approver.label;
      req.assigned_approver_emails = approver.emails.join(',');
      req.approval_email_status = 'failed';
      req.approval_email_error = quotaCheckErr;
      req.updated_at = nowIso;
      updateRowFromRecord_(reqSheet, reqEntry.rowIndex, SIGNUP_HEADERS, req);
      appendAuditLog_(auditSheet, 'approval_request_resend_failed', req.request_id, actorEmail, {
        source: source,
        requestedRole: role,
        recipients: approver.emails,
        previousApprovers: previousApprovers,
        approvalEmailStatus: 'failed',
        error: quotaCheckErr,
      });
      return {
        ok: false,
        code: 'EMAIL_SEND_FAILED',
        requestId: req.request_id,
        status: 'PENDING',
        assignedApproverLabel: approver.label,
        assignedApproverEmails: approver.emails,
        approvalEmailSent: false,
        approvalEmailStatus: 'failed',
        approvalEmailError: quotaCheckErr,
        message: quotaCheckErr,
      };
    }

    if (remainingQuota < approver.emails.length) {
      var quotaMsg =
        'Apps Script daily email quota is insufficient (' + remainingQuota + ' remaining; need ' + approver.emails.length + '). Existing unused links were left unchanged.';
      req.assigned_approver_label = approver.label;
      req.assigned_approver_emails = approver.emails.join(',');
      req.approval_email_status = 'quota_exceeded';
      req.approval_email_error = quotaMsg;
      req.updated_at = nowIso;
      updateRowFromRecord_(reqSheet, reqEntry.rowIndex, SIGNUP_HEADERS, req);
      appendAuditLog_(auditSheet, 'approval_request_resend_failed', req.request_id, actorEmail, {
        source: source,
        requestedRole: role,
        recipients: approver.emails,
        previousApprovers: previousApprovers,
        remainingQuota: remainingQuota,
        approvalEmailStatus: 'quota_exceeded',
        error: quotaMsg,
      });
      return {
        ok: false,
        code: 'QUOTA_EXCEEDED',
        requestId: req.request_id,
        status: 'PENDING',
        assignedApproverLabel: approver.label,
        assignedApproverEmails: approver.emails,
        approvalEmailSent: false,
        approvalEmailStatus: 'quota_exceeded',
        approvalEmailError: quotaMsg,
        message: quotaMsg,
      };
    }

    // Invalidate all older unused tokens for this request BEFORE issuing fresh replacements.
    var invalidatedCount = invalidateTokensForRequest_(
      tokenSheet,
      req.request_id,
      nowIso,
      'superseded_by_resend:' + actorEmail
    );

    // Issue fresh CSPRNG approve/reject tokens (only SHA-256 hashes are written to the Sheet).
    var tokenPair = createApprovalTokenPair_(
      tokenSheet,
      req.request_id,
      approver.emails,
      cfg.tokenTtlHours,
      nowIso
    );

    var emailResult = sendApprovalRequestEmail_({
      webAppUrl: cfg.webAppUrl,
      approverLabel: approver.label,
      approverEmails: approver.emails,
      requestId: req.request_id,
      displayName: stripFormulaPrefix_(req.display_name),
      email: normalizeEmail_(req.email),
      role: role,
      mobileNumber: stripFormulaPrefix_(req.mobile_number),
      note: stripFormulaPrefix_(req.note),
      approveToken: tokenPair.approveToken,
      rejectToken: tokenPair.rejectToken,
      ttlHours: cfg.tokenTtlHours,
      isResend: true,
    });

    if (emailResult.status !== 'sent') {
      // Do not leave unsent replacement tokens active if delivery failed.
      invalidateTokensForRequest_(
        tokenSheet,
        req.request_id,
        nowIso,
        'send_failed:' + actorEmail
      );
    }

    // Preserve status as PENDING and update only the existing row.
    req.status = 'PENDING';
    req.assigned_approver_label = approver.label;
    req.assigned_approver_emails = approver.emails.join(',');
    req.approval_email_status = emailResult.status;
    req.approval_email_error = emailResult.error || '';
    req.updated_at = nowIso;
    updateRowFromRecord_(reqSheet, reqEntry.rowIndex, SIGNUP_HEADERS, req);

    var sentOk = emailResult.status === 'sent';
    appendAuditLog_(
      auditSheet,
      sentOk ? 'approval_request_resent' : 'approval_request_resend_failed',
      req.request_id,
      actorEmail,
      {
        source: source,
        requestedRole: role,
        recipients: approver.emails,
        previousApprovers: previousApprovers,
        invalidatedTokenCount: invalidatedCount,
        tokenExpiresAt: sentOk ? tokenPair.expiresAt : null,
        approvalEmailStatus: emailResult.status,
        error: emailResult.error || null,
      }
    );

    if (!sentOk) {
      return {
        ok: false,
        code: emailResult.status === 'quota_exceeded' ? 'QUOTA_EXCEEDED' : 'EMAIL_SEND_FAILED',
        requestId: req.request_id,
        status: 'PENDING',
        email: normalizeEmail_(req.email),
        displayName: stripFormulaPrefix_(req.display_name),
        requestedRole: role,
        assignedApproverLabel: approver.label,
        assignedApproverEmails: approver.emails,
        invalidatedTokenCount: invalidatedCount,
        approvalEmailSent: false,
        approvalEmailStatus: emailResult.status,
        approvalEmailError: emailResult.error || 'Email delivery failed.',
        message: 'Failed to resend approval email (' + emailResult.status + '): ' + (emailResult.error || 'Unexpected mail error.'),
      };
    }

    return {
      ok: true,
      code: 'RESENT',
      requestId: req.request_id,
      status: 'PENDING',
      email: normalizeEmail_(req.email),
      displayName: stripFormulaPrefix_(req.display_name),
      requestedRole: role,
      assignedApproverLabel: approver.label,
      assignedApproverEmails: approver.emails,
      invalidatedTokenCount: invalidatedCount,
      tokenExpiresAt: tokenPair.expiresAt,
      approvalEmailSent: true,
      approvalEmailStatus: 'sent',
      approvalEmailError: null,
      message: 'Approval request resent to ' + approver.emails.join(', ') + '. Earlier unused links have been invalidated.',
    };
  } catch (err) {
    return {
      ok: false,
      code: 'SERVER_ERROR',
      message: 'Unable to resend approval request: ' + safeErrorMessage_(err),
    };
  } finally {
    lock.releaseLock();
  }
}

function isAuthorizedAdminEmail_(email, cfg) {
  var normalized = normalizeEmail_(email);
  if (!normalized) return false;
  return (
    cfg.ownerEmails.indexOf(normalized) !== -1 ||
    cfg.adminEmails.indexOf(normalized) !== -1
  );
}

function handleReviewPageGet_(rawToken) {
  if (!rawToken) {
    return renderHtmlPage_(
      'Invalid Link',
      '<p>This approval link is missing its security token.</p>',
      '#B42318'
    );
  }

  var cfg = getConfig_();
  if (!isValidWebAppUrl_(cfg.webAppUrl)) {
    return renderHtmlPage_(
      'Configuration Required',
      '<p><code>WEB_APP_URL</code> is not configured in Apps Script Properties, so confirmation links cannot be verified safely.</p>',
      '#B54708'
    );
  }

  var ss = getSpreadsheet_();
  var tokenSheet = ss.getSheetByName(SHEET_NAMES.APPROVAL_TOKENS);
  var reqSheet = ss.getSheetByName(SHEET_NAMES.SIGNUP_REQUESTS);
  if (!tokenSheet || !reqSheet) {
    return renderHtmlPage_(
      'Setup Incomplete',
      '<p>The WTMG spreadsheet tabs have not been initialized yet. Run <code>setupSpreadsheet()</code> in Apps Script.</p>',
      '#B54708'
    );
  }

  var tokenHash = sha256Hex_(rawToken);
  var tokenEntry = findTokenByHash_(tokenSheet, tokenHash);
  if (!tokenEntry) {
    return renderHtmlPage_(
      'Invalid Link',
      '<p>This approval link is invalid or was not recognized.</p>',
      '#B42318'
    );
  }
  if (tokenEntry.record.used_at) {
    return renderHtmlPage_(
      'Link Already Used',
      '<p>This approval link has already been used or superseded.</p>',
      '#B54708'
    );
  }
  if (isExpired_(tokenEntry.record.expires_at)) {
    return renderHtmlPage_(
      'Link Expired',
      '<p>This approval link has expired. Ask the administrator to review the request in the Google Sheet.</p>',
      '#B54708'
    );
  }

  var reqEntry = findSignupRequestById_(reqSheet, tokenEntry.record.request_id);
  if (!reqEntry) {
    return renderHtmlPage_(
      'Request Not Found',
      '<p>The signup request linked to this token could not be found.</p>',
      '#B42318'
    );
  }
  if (normalizeStatus_(reqEntry.record.status) !== 'PENDING') {
    return renderHtmlPage_(
      'Already Decided',
      '<p>This signup request is already marked <strong>' +
        escapeHtml_(normalizeStatus_(reqEntry.record.status)) +
        '</strong>.</p>',
      '#475467'
    );
  }

  var req = reqEntry.record;
  var intendedAction = String(tokenEntry.record.action || '').toUpperCase();
  if (intendedAction !== 'APPROVE' && intendedAction !== 'REJECT') {
    return renderHtmlPage_(
      'Invalid Link',
      '<p>The token action is invalid.</p>',
      '#B42318'
    );
  }

  var isApprove = intendedAction === 'APPROVE';
  var accent = isApprove ? '#0A6670' : '#B42318';
  var title = isApprove ? 'Confirm Member Approval' : 'Confirm Request Rejection';
  var roleOptionsHtml = ALLOWED_ROLES.map(function (r) {
    var selected = r === req.requested_role ? ' selected' : '';
    return '<option value="' + escapeHtml_(r) + '"' + selected + '>' + escapeHtml_(ROLE_LABELS[r] || r) + '</option>';
  }).join('');

  var detailsRows =
    '<tr><td style="padding:6px 0;color:#475467;">Request ID</td><td style="padding:6px 0;font-weight:600;">' + escapeHtml_(req.request_id) + '</td></tr>' +
    '<tr><td style="padding:6px 0;color:#475467;">Applicant</td><td style="padding:6px 0;font-weight:600;">' + escapeHtml_(req.display_name) + '</td></tr>' +
    '<tr><td style="padding:6px 0;color:#475467;">Verified Email</td><td style="padding:6px 0;font-weight:600;">' + escapeHtml_(req.email) + '</td></tr>' +
    '<tr><td style="padding:6px 0;color:#475467;">Requested Role</td><td style="padding:6px 0;font-weight:600;">' + escapeHtml_(ROLE_LABELS[req.requested_role] || req.requested_role) + '</td></tr>' +
    (req.mobile_number
      ? '<tr><td style="padding:6px 0;color:#475467;">Mobile</td><td style="padding:6px 0;">' + escapeHtml_(stripFormulaPrefix_(req.mobile_number)) + '</td></tr>'
      : '') +
    (req.note
      ? '<tr><td style="padding:6px 0;color:#475467;">Note</td><td style="padding:6px 0;">' + escapeHtml_(stripFormulaPrefix_(req.note)) + '</td></tr>'
      : '') +
    '<tr><td style="padding:6px 0;color:#475467;">Assigned Approver</td><td style="padding:6px 0;">' + escapeHtml_(req.assigned_approver_label || 'Assigned Approver') + '</td></tr>';

  var requireOAuthNote = cfg.requireApproverGoogleOAuth
    ? '<p style="font-size:12px;color:#B42318;background:#FEF3F2;padding:10px;border-radius:6px;">This workspace requires a verified approver Google ID token (<code>approverIdToken</code>) to confirm decisions.</p>'
    : '';

  var bodyHtml =
    '<p style="color:#475467;font-size:14px;margin:0 0 14px;">No action has been taken yet. Review the applicant details below and submit the confirmation button to finalize.</p>' +
    '<table style="width:100%;border-collapse:collapse;font-size:14px;margin-bottom:18px;border-top:1px solid #EAECF0;border-bottom:1px solid #EAECF0;">' +
    detailsRows +
    '</table>' +
    requireOAuthNote +
    '<form method="POST" action="' + escapeHtml_(cfg.webAppUrl) + '" target="_top">' +
    '<input type="hidden" name="action" value="confirmDecision" />' +
    '<input type="hidden" name="token" value="' + escapeHtml_(rawToken) + '" />' +
    '<input type="hidden" name="decision" value="' + escapeHtml_(intendedAction) + '" />' +
    '<label style="display:block;font-size:13px;font-weight:600;margin-bottom:6px;">Authorized Approver Email</label>' +
    '<input type="email" name="approverEmail" required placeholder="Enter your authorized approver email" style="width:100%;box-sizing:border-box;padding:10px;border:1px solid #D0D5DD;border-radius:6px;margin-bottom:14px;font-size:14px;" />' +
    (isApprove
      ? '<label style="display:block;font-size:13px;font-weight:600;margin-bottom:6px;">Approved Role</label>' +
        '<select name="approvedRole" style="width:100%;box-sizing:border-box;padding:10px;border:1px solid #D0D5DD;border-radius:6px;margin-bottom:14px;font-size:14px;">' +
        roleOptionsHtml +
        '</select>'
      : '') +
    '<label style="display:block;font-size:13px;font-weight:600;margin-bottom:6px;">Decision Note (Optional)</label>' +
    '<textarea name="decisionNote" rows="2" maxlength="300" placeholder="Optional note sent to the applicant" style="width:100%;box-sizing:border-box;padding:10px;border:1px solid #D0D5DD;border-radius:6px;margin-bottom:16px;font-size:14px;"></textarea>' +
    '<button type="submit" style="width:100%;padding:12px 16px;border:none;border-radius:6px;background:' + accent + ';color:#FFFFFF;font-size:14px;font-weight:700;cursor:pointer;">' +
    (isApprove ? 'Confirm Approve Request' : 'Confirm Reject Request') +
    '</button>' +
    '</form>' +
    '<p style="font-size:11px;color:#667085;margin-top:14px;">Link expires at ' + escapeHtml_(tokenEntry.record.expires_at) + ' (UTC). Self-approval is blocked.</p>';

  return renderHtmlPage_(title, bodyHtml, accent);
}

function handleConfirmDecision_(payload) {
  var rawToken = String(payload.token || '').trim();
  var submittedDecision = String(payload.decision || '').trim().toUpperCase();
  var decisionNote = String(payload.decisionNote || '').trim().slice(0, MAX_DECISION_NOTE_LENGTH);

  if (!rawToken) {
    return {
      ok: false,
      code: 'TOKEN_REQUIRED',
      message: 'Approval token is required.',
    };
  }
  if (submittedDecision !== 'APPROVE' && submittedDecision !== 'REJECT') {
    return {
      ok: false,
      code: 'INVALID_DECISION',
      message: 'Decision must be APPROVE or REJECT.',
    };
  }

  var cfg = getConfig_();
  var actorEmail = '';
  var actorSub = '';

  if (cfg.requireApproverGoogleOAuth || String(payload.approverIdToken || '').trim()) {
    var approverIdToken = String(payload.approverIdToken || '').trim();
    if (!approverIdToken) {
      return {
        ok: false,
        code: 'APPROVER_AUTH_REQUIRED',
        message: 'A verified approver Google ID token is required.',
      };
    }
    var verifiedActor = verifyGoogleIdToken_(approverIdToken, cfg.allowedClientIds);
    if (!verifiedActor.ok) {
      return verifiedActor;
    }
    actorEmail = verifiedActor.email;
    actorSub = verifiedActor.sub;
  } else {
    actorEmail = normalizeEmail_(payload.approverEmail);
    if (!actorEmail || actorEmail.indexOf('@') === -1) {
      return {
        ok: false,
        code: 'APPROVER_EMAIL_REQUIRED',
        message: 'Enter your authorized approver email address to confirm this action.',
      };
    }
  }

  var lock = LockService.getScriptLock();
  try {
    lock.waitLock(LOCK_TIMEOUT_MS);
  } catch (lockErr) {
    return {
      ok: false,
      code: 'BUSY',
      message: 'Service is busy processing another decision. Please retry.',
    };
  }

  try {
    var ss = getSpreadsheet_();
    var tokenSheet = ss.getSheetByName(SHEET_NAMES.APPROVAL_TOKENS);
    var reqSheet = ss.getSheetByName(SHEET_NAMES.SIGNUP_REQUESTS);
    var auditSheet = ss.getSheetByName(SHEET_NAMES.AUDIT_LOGS);

    if (!tokenSheet || !reqSheet) {
      return {
        ok: false,
        code: 'SETUP_INCOMPLETE',
        message: 'Spreadsheet tabs are not initialized.',
      };
    }

    var tokenHash = sha256Hex_(rawToken);
    var tokenEntry = findTokenByHash_(tokenSheet, tokenHash);
    if (!tokenEntry) {
      return {
        ok: false,
        code: 'INVALID_TOKEN',
        message: 'Approval link token is invalid.',
      };
    }
    if (tokenEntry.record.used_at) {
      return {
        ok: false,
        code: 'TOKEN_USED',
        message: 'This approval link has already been used or invalidated.',
      };
    }
    if (isExpired_(tokenEntry.record.expires_at)) {
      return {
        ok: false,
        code: 'TOKEN_EXPIRED',
        message: 'This approval link has expired.',
      };
    }

    var intendedAction = String(tokenEntry.record.action || '').toUpperCase();
    if (intendedAction !== submittedDecision) {
      return {
        ok: false,
        code: 'ACTION_MISMATCH',
        message: 'This link is only valid for "' + intendedAction + '", not "' + submittedDecision + '".',
      };
    }

    var reqEntry = findSignupRequestById_(reqSheet, tokenEntry.record.request_id);
    if (!reqEntry) {
      return {
        ok: false,
        code: 'REQUEST_NOT_FOUND',
        message: 'Signup request not found.',
      };
    }

    var req = reqEntry.record;
    if (normalizeStatus_(req.status) !== 'PENDING') {
      return {
        ok: false,
        code: 'ALREADY_DECIDED',
        message: 'This signup request has already been decided (' + normalizeStatus_(req.status) + ').',
      };
    }

    // Block self-approval by email or Google subject ID
    var applicantEmail = normalizeEmail_(req.email);
    if (actorEmail === applicantEmail || (actorSub && req.google_sub && actorSub === req.google_sub)) {
      appendAuditLog_(auditSheet, 'self_approval_blocked', req.request_id, actorEmail, {
        decision: submittedDecision,
      });
      return {
        ok: false,
        code: 'SELF_APPROVAL_BLOCKED',
        message: 'Applicants cannot approve or reject their own signup requests.',
      };
    }

    // Authorize strictly against Sheet-stored assigned approvers + Script Property owners
    var assignedEmails = parseEmailList_(req.assigned_approver_emails);
    var isAuthorized =
      assignedEmails.indexOf(actorEmail) !== -1 ||
      cfg.ownerEmails.indexOf(actorEmail) !== -1;

    if (!isAuthorized) {
      appendAuditLog_(auditSheet, 'unauthorized_decision_attempt', req.request_id, actorEmail, {
        decision: submittedDecision,
      });
      return {
        ok: false,
        code: 'UNAUTHORIZED_APPROVER',
        message: 'This email address is not authorized to decide this signup request.',
      };
    }

    var nowIso = new Date().toISOString();
    var nextStatus = submittedDecision === 'APPROVE' ? 'APPROVED' : 'REJECTED';
    var approvedRole = '';
    if (nextStatus === 'APPROVED') {
      var candidateRole = normalizeRole_(payload.approvedRole || req.requested_role);
      approvedRole = candidateRole || req.requested_role;
    }

    // Invalidate BOTH approve and reject tokens for this request atomically under lock
    invalidateTokensForRequest_(tokenSheet, req.request_id, nowIso, actorEmail);

    // Send decision email to the applicant and record honest status
    var decisionEmailResult = sendDecisionEmail_({
      toEmail: applicantEmail,
      displayName: stripFormulaPrefix_(req.display_name),
      requestId: req.request_id,
      status: nextStatus,
      role: approvedRole || req.requested_role,
      decidedBy: actorEmail,
      decisionNote: decisionNote,
    });

    req.status = nextStatus;
    req.approved_role = approvedRole;
    req.decision_email_status = decisionEmailResult.status;
    req.decided_by = actorEmail;
    req.decided_at = nowIso;
    req.decision_note = decisionNote;
    req.updated_at = nowIso;

    updateRowFromRecord_(reqSheet, reqEntry.rowIndex, SIGNUP_HEADERS, req);
    appendAuditLog_(auditSheet, 'signup_request_' + nextStatus.toLowerCase(), req.request_id, actorEmail, {
      approvedRole: approvedRole || null,
      decisionEmailStatus: decisionEmailResult.status,
    });

    return {
      ok: true,
      code: nextStatus,
      status: nextStatus,
      requestId: req.request_id,
      email: applicantEmail,
      displayName: stripFormulaPrefix_(req.display_name),
      approvedRole: approvedRole || null,
      decisionEmailSent: decisionEmailResult.status === 'sent',
      decisionEmailStatus: decisionEmailResult.status,
      decisionEmailError: decisionEmailResult.error || null,
      message:
        nextStatus === 'APPROVED'
          ? 'Request approved for ' + applicantEmail + '.'
          : 'Request rejected for ' + applicantEmail + '.',
    };
  } catch (err) {
    return {
      ok: false,
      code: 'SERVER_ERROR',
      message: 'Unable to record decision: ' + safeErrorMessage_(err),
    };
  } finally {
    lock.releaseLock();
  }
}

// =============================================================================
// Google ID Token Verification
// =============================================================================

function verifyGoogleIdToken_(idToken, allowedClientIds) {
  if (!idToken || idToken.split('.').length !== 3) {
    return {
      ok: false,
      code: 'INVALID_ID_TOKEN',
      message: 'Malformed Google ID token.',
    };
  }

  var res;
  try {
    res = UrlFetchApp.fetch(GOOGLE_TOKENINFO_URL, {
      method: 'post',
      payload: { id_token: idToken },
      muteHttpExceptions: true,
    });
  } catch (err) {
    return {
      ok: false,
      code: 'TOKEN_VERIFY_NETWORK_ERROR',
      message: 'Unable to reach Google token verification service.',
    };
  }

  if (res.getResponseCode() !== 200) {
    return {
      ok: false,
      code: 'INVALID_ID_TOKEN',
      message: 'Google rejected the ID token. Please sign in again.',
    };
  }

  var claims;
  try {
    claims = JSON.parse(res.getContentText());
  } catch (err) {
    return {
      ok: false,
      code: 'INVALID_ID_TOKEN',
      message: 'Google returned an unreadable token verification response.',
    };
  }

  var iss = String(claims.iss || '').trim();
  if (iss !== 'https://accounts.google.com' && iss !== 'accounts.google.com') {
    return {
      ok: false,
      code: 'INVALID_TOKEN_ISSUER',
      message: 'Token issuer is not Google.',
    };
  }

  var aud = String(claims.aud || '').trim();
  if (!aud || allowedClientIds.indexOf(aud) === -1) {
    return {
      ok: false,
      code: 'INVALID_TOKEN_AUDIENCE',
      message: 'Google OAuth client ID (audience) is not authorized for this app.',
    };
  }

  var expSec = Number(claims.exp || 0);
  var nowSec = Math.floor(Date.now() / 1000);
  if (!isFinite(expSec) || expSec <= nowSec) {
    return {
      ok: false,
      code: 'TOKEN_EXPIRED',
      message: 'Google ID token has expired. Please sign in again.',
    };
  }

  var emailVerified = claims.email_verified === true || claims.email_verified === 'true';
  var email = normalizeEmail_(claims.email);
  var sub = String(claims.sub || '').trim();
  if (!emailVerified || !email || email.indexOf('@') === -1 || !sub) {
    return {
      ok: false,
      code: 'EMAIL_NOT_VERIFIED',
      message: 'Your Google account must have a verified email address.',
    };
  }

  var rawName = String(claims.name || '').trim();
  var fallbackName = email.split('@')[0].replace(/[._-]+/g, ' ');
  var name = (rawName || fallbackName).slice(0, 120);

  return {
    ok: true,
    sub: sub,
    email: email,
    name: name,
    picture: String(claims.picture || '').trim(),
  };
}

// =============================================================================
// Email Delivery (Google Apps Script MailApp — Free Tier Quotas Apply)
// =============================================================================

function sendApprovalRequestEmail_(params) {
  var recipients = parseEmailList_(params.approverEmails);
  if (recipients.length === 0) {
    return { status: 'not_configured', error: 'No valid approver email address configured.' };
  }

  var remaining = 0;
  try {
    remaining = MailApp.getRemainingDailyQuota();
  } catch (err) {
    return { status: 'failed', error: 'Unable to check Apps Script email quota.' };
  }
  if (remaining < recipients.length) {
    return {
      status: 'quota_exceeded',
      error: 'Apps Script daily email quota is insufficient (' + remaining + ' remaining).',
    };
  }

  var approveUrl = params.webAppUrl + '?action=review&token=' + encodeURIComponent(params.approveToken);
  var rejectUrl = params.webAppUrl + '?action=review&token=' + encodeURIComponent(params.rejectToken);
  var roleLabel = ROLE_LABELS[params.role] || params.role;

  var isResend = params.isResend === true;
  var subject = isResend
    ? '[WTMG] Approval request (Resent): ' + params.displayName + ' (' + roleLabel + ')'
    : '[WTMG] Approval request: ' + params.displayName + ' (' + roleLabel + ')';
  var introLine = isResend
    ? 'An administrator resent this pending WTMG signup request. Any earlier approval links for this request have been deactivated.'
    : 'A new WTMG member verified their Google identity and is waiting for your approval.';
  var plainBody =
    'Hello ' + params.approverLabel + ',\n\n' +
    introLine + '\n\n' +
    'Request ID: ' + params.requestId + '\n' +
    'Name: ' + params.displayName + '\n' +
    'Verified Google Email: ' + params.email + '\n' +
    'Requested Role: ' + roleLabel + '\n' +
    (params.mobileNumber ? 'Mobile Number: ' + params.mobileNumber + '\n' : '') +
    (params.note ? 'Note: ' + params.note + '\n' : '') +
    '\nReview and confirm your decision (no action happens just by opening a link):\n' +
    'Approve: ' + approveUrl + '\n' +
    'Reject: ' + rejectUrl + '\n\n' +
    'These single-use links expire in ' + params.ttlHours + ' hours.\n';

  var htmlBody =
    '<!doctype html><html><body style="font-family:Arial,Helvetica,sans-serif;color:#111827;line-height:1.5;max-width:560px;margin:0 auto;padding:24px">' +
    '<h2 style="margin:0 0 12px;color:#0A6670;">' + (isResend ? 'WTMG Access Request (Resent)' : 'WTMG Access Request') + '</h2>' +
    '<p>Hello <strong>' + escapeHtml_(params.approverLabel) + '</strong>, ' + escapeHtml_(introLine) + '</p>' +
    '<table style="width:100%;border-collapse:collapse;margin:16px 0;font-size:14px;border-top:1px solid #EAECF0;border-bottom:1px solid #EAECF0;">' +
    '<tr><td style="padding:6px 0;color:#475467;">Request ID</td><td style="padding:6px 0;font-weight:bold;">' + escapeHtml_(params.requestId) + '</td></tr>' +
    '<tr><td style="padding:6px 0;color:#475467;">Name</td><td style="padding:6px 0;font-weight:bold;">' + escapeHtml_(params.displayName) + '</td></tr>' +
    '<tr><td style="padding:6px 0;color:#475467;">Verified Email</td><td style="padding:6px 0;">' + escapeHtml_(params.email) + '</td></tr>' +
    '<tr><td style="padding:6px 0;color:#475467;">Requested Role</td><td style="padding:6px 0;">' + escapeHtml_(roleLabel) + '</td></tr>' +
    (params.mobileNumber ? '<tr><td style="padding:6px 0;color:#475467;">Mobile</td><td style="padding:6px 0;">' + escapeHtml_(params.mobileNumber) + '</td></tr>' : '') +
    (params.note ? '<tr><td style="padding:6px 0;color:#475467;">Note</td><td style="padding:6px 0;">' + escapeHtml_(params.note) + '</td></tr>' : '') +
    '</table>' +
    '<p style="margin:20px 0;">' +
    '<a href="' + escapeHtml_(approveUrl) + '" style="display:inline-block;background:#0A6670;color:#FFFFFF;text-decoration:none;font-weight:bold;padding:11px 20px;border-radius:6px;margin-right:10px;">Review &amp; Approve</a>' +
    '<a href="' + escapeHtml_(rejectUrl) + '" style="display:inline-block;background:#B42318;color:#FFFFFF;text-decoration:none;font-weight:bold;padding:11px 20px;border-radius:6px;">Review &amp; Reject</a>' +
    '</p>' +
    '<p style="font-size:12px;color:#667085;">Opening a link shows a confirmation page first and does not change status automatically. Links are single-use and expire in ' + params.ttlHours + ' hours.</p>' +
    '</body></html>';

  try {
    MailApp.sendEmail({
      to: recipients.join(','),
      subject: subject,
      body: plainBody,
      htmlBody: htmlBody,
    });
    return { status: 'sent', error: '' };
  } catch (err) {
    return { status: 'failed', error: safeErrorMessage_(err) };
  }
}

function sendDecisionEmail_(params) {
  var remaining = 0;
  try {
    remaining = MailApp.getRemainingDailyQuota();
  } catch (err) {
    return { status: 'failed', error: 'Unable to check Apps Script email quota.' };
  }
  if (remaining < 1) {
    return { status: 'quota_exceeded', error: 'Apps Script daily email quota exhausted.' };
  }

  var isApproved = params.status === 'APPROVED';
  var roleLabel = ROLE_LABELS[params.role] || params.role;
  var subject = isApproved
    ? '[WTMG] Your access request has been approved'
    : '[WTMG] Update on your access request';

  var plainBody =
    'Hello ' + params.displayName + ',\n\n' +
    (isApproved
      ? 'Your WTMG signup request (' + params.requestId + ') has been APPROVED for role: ' + roleLabel + '.\nYou can now open the WTMG app and tap "Continue with Google" to access your dashboard.\n'
      : 'Your WTMG signup request (' + params.requestId + ') was REJECTED.\n') +
    (params.decisionNote ? '\nNote from approver: ' + params.decisionNote + '\n' : '') +
    '\nDecided by: ' + params.decidedBy + '\n';

  var htmlBody =
    '<!doctype html><html><body style="font-family:Arial,Helvetica,sans-serif;color:#111827;line-height:1.5;max-width:540px;margin:0 auto;padding:24px">' +
    '<h2 style="margin:0 0 12px;color:' + (isApproved ? '#0A6670' : '#B42318') + ';">' +
    (isApproved ? 'Access Approved' : 'Access Request Rejected') +
    '</h2>' +
    '<p>Hello <strong>' + escapeHtml_(params.displayName) + '</strong>,</p>' +
    '<p>' +
    (isApproved
      ? 'Your WTMG access request (<strong>' + escapeHtml_(params.requestId) + '</strong>) has been approved for role <strong>' + escapeHtml_(roleLabel) + '</strong>. Open WTMG and tap <strong>Continue with Google</strong> to enter the dashboard.'
      : 'Your WTMG access request (<strong>' + escapeHtml_(params.requestId) + '</strong>) was declined.') +
    '</p>' +
    (params.decisionNote
      ? '<p style="background:#F2F4F7;padding:10px 12px;border-radius:6px;font-size:13px;"><strong>Note:</strong> ' + escapeHtml_(params.decisionNote) + '</p>'
      : '') +
    '<p style="font-size:12px;color:#667085;">Decision recorded by ' + escapeHtml_(params.decidedBy) + '.</p>' +
    '</body></html>';

  try {
    MailApp.sendEmail({
      to: params.toEmail,
      subject: subject,
      body: plainBody,
      htmlBody: htmlBody,
    });
    return { status: 'sent', error: '' };
  } catch (err) {
    return { status: 'failed', error: safeErrorMessage_(err) };
  }
}

// =============================================================================
// Configuration & Approver Resolution (Script Properties Only)
// =============================================================================

function getConfig_() {
  var props = PropertiesService.getScriptProperties();
  var allowedClientIds = parseList_(props.getProperty('ALLOWED_GOOGLE_CLIENT_IDS'));
  var ownerEmails = parseEmailList_(props.getProperty('OWNER_EMAILS'));
  var adminEmails = parseEmailList_(props.getProperty('ADMIN_EMAILS'));
  var webAppUrl = String(props.getProperty('WEB_APP_URL') || '').trim().replace(/\/+$/, '');
  var spreadsheetId = String(props.getProperty('SPREADSHEET_ID') || '').trim();
  var defaultApproverEmail = parseEmailList_(props.getProperty('DEFAULT_APPROVER_EMAIL'));
  var defaultApproverName = String(props.getProperty('DEFAULT_APPROVER_NAME') || 'Workspace Approver').trim();
  var requireApproverGoogleOAuth =
    String(props.getProperty('REQUIRE_APPROVER_GOOGLE_OAUTH') || 'false').toLowerCase() === 'true';

  var ttlRaw = Number(props.getProperty('APPROVAL_TOKEN_TTL_HOURS') || DEFAULT_TOKEN_TTL_HOURS);
  var tokenTtlHours = isFinite(ttlRaw) && ttlRaw >= 1 && ttlRaw <= 168 ? Math.floor(ttlRaw) : DEFAULT_TOKEN_TTL_HOURS;

  var roleApproverMap = {};
  var rawMap = String(props.getProperty('ROLE_APPROVER_MAP_JSON') || '').trim();
  if (rawMap) {
    try {
      var parsed = JSON.parse(rawMap);
      if (parsed && typeof parsed === 'object' && !Array.isArray(parsed)) {
        Object.keys(parsed).forEach(function (k) {
          var normalizedKey = normalizeRole_(k);
          if (!normalizedKey) return;
          var entry = parsed[k];
          if (typeof entry === 'string' || Array.isArray(entry)) {
            roleApproverMap[normalizedKey] = {
              label: 'Assigned Approver',
              emails: parseEmailList_(entry),
            };
          } else if (entry && typeof entry === 'object') {
            roleApproverMap[normalizedKey] = {
              label: String(entry.label || entry.name || 'Assigned Approver').trim(),
              emails: parseEmailList_(entry.emails || entry.email),
            };
          }
        });
      }
    } catch (err) {
      // Malformed JSON safely falls through to defaults without throwing secrets.
    }
  }

  return {
    allowedClientIds: allowedClientIds,
    ownerEmails: ownerEmails,
    adminEmails: adminEmails,
    webAppUrl: webAppUrl,
    spreadsheetId: spreadsheetId,
    roleApproverMap: roleApproverMap,
    defaultApprover: { label: defaultApproverName, emails: defaultApproverEmail },
    tokenTtlHours: tokenTtlHours,
    requireApproverGoogleOAuth: requireApproverGoogleOAuth,
  };
}

function resolveApproverForRole_(role, cfg) {
  var mapped = cfg.roleApproverMap[role];
  if (mapped && mapped.emails.length > 0) {
    return {
      configured: true,
      label: mapped.label || 'Assigned Approver',
      emails: mapped.emails,
    };
  }
  if (cfg.defaultApprover && cfg.defaultApprover.emails.length > 0) {
    return {
      configured: true,
      label: cfg.defaultApprover.label || 'Workspace Approver',
      emails: cfg.defaultApprover.emails,
    };
  }
  if (cfg.ownerEmails && cfg.ownerEmails.length > 0) {
    return {
      configured: true,
      label: 'Workspace Owner',
      emails: cfg.ownerEmails,
    };
  }
  return {
    configured: false,
    label: '',
    emails: [],
  };
}

// =============================================================================
// Sheet Storage Helpers
// =============================================================================

function getSpreadsheet_() {
  var cfg = getConfig_();
  if (cfg.spreadsheetId) {
    return SpreadsheetApp.openById(cfg.spreadsheetId);
  }
  var active = SpreadsheetApp.getActiveSpreadsheet();
  if (!active) {
    throw new Error('SPREADSHEET_ID is not set in Script Properties and script is not bound to a Sheet.');
  }
  return active;
}

function ensureSheetWithHeaders_(ss, name, headers) {
  var sheet = ss.getSheetByName(name);
  var created = false;
  if (!sheet) {
    sheet = ss.insertSheet(name);
    created = true;
  }
  if (sheet.getLastRow() === 0) {
    var range = sheet.getRange(1, 1, 1, headers.length);
    range.setValues([headers]);
    range.setFontWeight('bold');
    sheet.setFrozenRows(1);
    created = true;
  }
  return created;
}

function rowToRecord_(headers, rowValues) {
  var rec = {};
  for (var i = 0; i < headers.length; i++) {
    rec[headers[i]] = rowValues[i] === undefined || rowValues[i] === null ? '' : String(rowValues[i]);
  }
  return rec;
}

function recordToRow_(headers, rec) {
  return headers.map(function (h) {
    var raw = rec[h] === undefined || rec[h] === null ? '' : rec[h];
    return sanitizeSheetCell_(stripFormulaPrefix_(raw));
  });
}

function appendRecord_(sheet, headers, rec) {
  var nextRow = sheet.getLastRow() + 1;
  var range = sheet.getRange(nextRow, 1, 1, headers.length);
  range.setNumberFormat('@');
  range.setValues([recordToRow_(headers, rec)]);
}

function updateRowFromRecord_(sheet, rowIndex, headers, rec) {
  var range = sheet.getRange(rowIndex, 1, 1, headers.length);
  range.setNumberFormat('@');
  range.setValues([recordToRow_(headers, rec)]);
}

function findSignupRequestBySubOrEmail_(sheet, sub, email) {
  var lastRow = sheet.getLastRow();
  if (lastRow < 2) return null;
  var values = sheet.getRange(2, 1, lastRow - 1, SIGNUP_HEADERS.length).getValues();
  var normalizedEmail = normalizeEmail_(email);
  for (var i = 0; i < values.length; i++) {
    var rec = rowToRecord_(SIGNUP_HEADERS, values[i]);
    if (rec.google_sub === sub || normalizeEmail_(rec.email) === normalizedEmail) {
      return rec;
    }
  }
  return null;
}

function findSignupRequestById_(sheet, requestId) {
  var lastRow = sheet.getLastRow();
  if (lastRow < 2) return null;
  var values = sheet.getRange(2, 1, lastRow - 1, SIGNUP_HEADERS.length).getValues();
  for (var i = 0; i < values.length; i++) {
    var rec = rowToRecord_(SIGNUP_HEADERS, values[i]);
    if (rec.request_id === requestId) {
      return { rowIndex: i + 2, record: rec };
    }
  }
  return null;
}

function createApprovalTokenPair_(tokenSheet, requestId, recipientEmails, ttlHours, nowIso) {
  var expiresAt = new Date(Date.now() + ttlHours * 3600 * 1000).toISOString();
  var approveToken = generateOpaqueToken_();
  var rejectToken = generateOpaqueToken_();
  var recipientSummary = recipientEmails.join(',');

  appendRecord_(tokenSheet, TOKEN_HEADERS, {
    token_id: 'tok_' + Utilities.getUuid().slice(0, 12),
    request_id: requestId,
    action: 'APPROVE',
    token_hash: sha256Hex_(approveToken),
    recipient_email: recipientSummary,
    expires_at: expiresAt,
    used_at: '',
    used_by: '',
    created_at: nowIso,
  });

  appendRecord_(tokenSheet, TOKEN_HEADERS, {
    token_id: 'tok_' + Utilities.getUuid().slice(0, 12),
    request_id: requestId,
    action: 'REJECT',
    token_hash: sha256Hex_(rejectToken),
    recipient_email: recipientSummary,
    expires_at: expiresAt,
    used_at: '',
    used_by: '',
    created_at: nowIso,
  });

  return { approveToken: approveToken, rejectToken: rejectToken, expiresAt: expiresAt };
}

function findTokenByHash_(tokenSheet, targetHash) {
  var lastRow = tokenSheet.getLastRow();
  if (lastRow < 2) return null;
  var values = tokenSheet.getRange(2, 1, lastRow - 1, TOKEN_HEADERS.length).getValues();
  for (var i = 0; i < values.length; i++) {
    var rec = rowToRecord_(TOKEN_HEADERS, values[i]);
    if (timingSafeEqual_(rec.token_hash, targetHash)) {
      return { rowIndex: i + 2, record: rec };
    }
  }
  return null;
}

function invalidateTokensForRequest_(tokenSheet, requestId, nowIso, usedBy) {
  var lastRow = tokenSheet.getLastRow();
  if (lastRow < 2) return 0;
  var values = tokenSheet.getRange(2, 1, lastRow - 1, TOKEN_HEADERS.length).getValues();
  var count = 0;
  for (var i = 0; i < values.length; i++) {
    var rec = rowToRecord_(TOKEN_HEADERS, values[i]);
    if (rec.request_id === requestId && !rec.used_at) {
      rec.used_at = nowIso;
      rec.used_by = usedBy;
      updateRowFromRecord_(tokenSheet, i + 2, TOKEN_HEADERS, rec);
      count++;
    }
  }
  return count;
}

function appendAuditLog_(auditSheet, eventType, requestId, actorEmail, details) {
  if (!auditSheet) return;
  appendRecord_(auditSheet, AUDIT_HEADERS, {
    event_id: 'evt_' + Utilities.getUuid().slice(0, 12),
    timestamp: new Date().toISOString(),
    event_type: eventType,
    request_id: requestId || '',
    actor_email: actorEmail || '',
    details_json: JSON.stringify(details || {}),
  });
}

function safeAuditLog_(auditSheet, eventType, requestId, actorEmail, details) {
  try {
    var sheet = auditSheet;
    if (!sheet) {
      var ss = getSpreadsheet_();
      sheet = ss.getSheetByName(SHEET_NAMES.AUDIT_LOGS);
    }
    if (sheet) {
      appendAuditLog_(sheet, eventType, requestId, actorEmail, details);
    }
  } catch (err) {
    // Best-effort audit write on validation errors.
  }
}

// =============================================================================
// Response Builders & Security Utilities
// =============================================================================

function buildAuthStatusResponse_(rec, status, isNew) {
  var approvedRole = rec.approved_role || '';
  var effectiveRole = status === 'APPROVED' ? (approvedRole || rec.requested_role) : rec.requested_role;
  var emailStatus = rec.approval_email_status || '';
  var emailSent = emailStatus === 'sent';
  var msg;

  if (status === 'APPROVED') {
    msg = 'Your WTMG account is approved. Welcome to the dashboard.';
  } else if (status === 'REJECTED') {
    msg = rec.decision_note
      ? 'Your signup request was rejected: ' + stripFormulaPrefix_(rec.decision_note)
      : 'Your signup request was rejected by an administrator.';
  } else if (isNew) {
    if (emailSent) {
      msg = 'Signup request submitted. An approval email was sent to ' + (rec.assigned_approver_label || 'your assigned approver') + '.';
    } else if (emailStatus === 'quota_exceeded') {
      msg = 'Signup request saved as PENDING, but the daily email quota was reached so no approval email was sent.';
    } else if (emailStatus === 'not_configured') {
      msg = 'Signup request saved as PENDING, but email notification is not fully configured on Apps Script yet.';
    } else {
      msg = 'Signup request saved as PENDING, but sending the approval email failed. Contact your administrator.';
    }
  } else {
    msg = 'Your signup request is still PENDING approval.';
  }

  return {
    ok: true,
    isNewRequest: isNew,
    status: status,
    requestId: rec.request_id,
    email: normalizeEmail_(rec.email),
    displayName: stripFormulaPrefix_(rec.display_name),
    requestedRole: rec.requested_role,
    approvedRole: approvedRole || null,
    role: effectiveRole,
    mobileNumber: stripFormulaPrefix_(rec.mobile_number),
    assignedApproverLabel: rec.assigned_approver_label || '',
    approvalEmailSent: emailSent,
    approvalEmailStatus: emailStatus,
    approvalEmailError: rec.approval_email_error || null,
    decisionNote: stripFormulaPrefix_(rec.decision_note),
    createdAt: rec.created_at,
    updatedAt: rec.updated_at,
    message: msg,
  };
}

function parsePostPayload_(e) {
  var params = (e && e.parameter) || {};
  var rawBody = e && e.postData && typeof e.postData.contents === 'string'
    ? e.postData.contents.trim()
    : '';
  var contentType = e && e.postData && e.postData.type
    ? String(e.postData.type).toLowerCase()
    : '';

  if (params.action && contentType.indexOf('application/json') === -1 && rawBody.charAt(0) !== '{') {
    return { isFormPost: true, data: params };
  }

  if (rawBody) {
    try {
      var parsed = JSON.parse(rawBody);
      if (parsed && typeof parsed === 'object' && !Array.isArray(parsed)) {
        return { isFormPost: false, data: parsed };
      }
    } catch (err) {
      // Fall through to form params if body is url-encoded.
    }
  }

  return { isFormPost: Boolean(params.action), data: params };
}

function jsonResponse_(obj) {
  return ContentService
    .createTextOutput(JSON.stringify(obj))
    .setMimeType(ContentService.MimeType.JSON);
}

function renderDecisionResultHtml_(result) {
  if (result.ok) {
    var isApproved = result.status === 'APPROVED';
    var emailLine = result.decisionEmailSent
      ? '<p style="color:#027A48;font-size:13px;">Decision email confirmed sent to ' + escapeHtml_(result.email) + '.</p>'
      : '<p style="color:#B54708;font-size:13px;">Status saved, but decision email was not sent (' + escapeHtml_(result.decisionEmailStatus || 'unknown') + ').</p>';
    return renderHtmlPage_(
      isApproved ? 'Request Approved' : 'Request Rejected',
      '<p style="font-size:14px;">' + escapeHtml_(result.message) + '</p>' +
        '<p style="font-size:13px;color:#475467;">Request ID: <strong>' + escapeHtml_(result.requestId) + '</strong></p>' +
        emailLine,
      isApproved ? '#0A6670' : '#B42318'
    );
  }

  return renderHtmlPage_(
    'Action Not Completed',
    '<p style="font-size:14px;color:#B42318;">' + escapeHtml_(result.message || 'Unable to process decision.') + '</p>',
    '#B42318'
  );
}

function renderHtmlPage_(title, innerHtml, accentHex) {
  var safeTitle = escapeHtml_(title);
  var safeAccent = /^#[0-9A-Fa-f]{6}$/.test(String(accentHex || '')) ? accentHex : '#0A6670';
  var html =
    '<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">' +
    '<title>' + safeTitle + ' — WTMG</title></head>' +
    '<body style="margin:0;padding:24px;background:#F8FAFC;font-family:-apple-system,BlinkMacSystemFont,Segoe UI,Roboto,Arial,sans-serif;color:#111827;">' +
    '<div style="max-width:480px;margin:24px auto;background:#FFFFFF;border:1px solid #EAECF0;border-radius:12px;overflow:hidden;box-shadow:0 4px 16px rgba(15,23,42,0.06);">' +
    '<div style="height:5px;background:' + safeAccent + ';"></div>' +
    '<div style="padding:24px;">' +
    '<h1 style="margin:0 0 12px;font-size:20px;color:' + safeAccent + ';">' + safeTitle + '</h1>' +
    innerHtml +
    '</div></div></body></html>';

  return HtmlService
    .createHtmlOutput(html)
    .setTitle(title + ' — WTMG')
    .setXFrameOptionsMode(HtmlService.XFrameOptionsMode.DEFAULT);
}

function generateRequestId_() {
  return 'req_' + Utilities.getUuid().replace(/-/g, '').slice(0, 16);
}

function generateOpaqueToken_() {
  // Combine two CSPRNG UUIDv4 values (244 bits entropy) into a URL-safe token.
  var raw = Utilities.getUuid().replace(/-/g, '') + Utilities.getUuid().replace(/-/g, '');
  return raw;
}

function sha256Hex_(input) {
  var bytes = Utilities.computeDigest(
    Utilities.DigestAlgorithm.SHA_256,
    String(input),
    Utilities.Charset.UTF_8
  );
  var out = '';
  for (var i = 0; i < bytes.length; i++) {
    var val = bytes[i] < 0 ? bytes[i] + 256 : bytes[i];
    out += (val < 16 ? '0' : '') + val.toString(16);
  }
  return out;
}

function timingSafeEqual_(a, b) {
  var strA = String(a || '');
  var strB = String(b || '');
  if (strA.length !== strB.length || strA.length === 0) return false;
  var diff = 0;
  for (var i = 0; i < strA.length; i++) {
    diff |= strA.charCodeAt(i) ^ strB.charCodeAt(i);
  }
  return diff === 0;
}

function sanitizeSheetCell_(val) {
  var str = String(val);
  if (/^[=+\-@\t\r]/.test(str)) {
    return "'" + str;
  }
  return str;
}

function stripFormulaPrefix_(val) {
  var str = String(val || '');
  if (str.length >= 2 && str.charAt(0) === "'" && /^[=+\-@\t\r]/.test(str.charAt(1))) {
    return str.slice(1);
  }
  return str;
}

function escapeHtml_(value) {
  return String(value || '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function normalizeEmail_(raw) {
  return String(raw || '').trim().toLowerCase();
}

function normalizeStatus_(raw) {
  var upper = String(raw || '').trim().toUpperCase();
  if (upper === 'APPROVED' || upper === 'REJECTED' || upper === 'PENDING') {
    return upper;
  }
  return 'PENDING';
}

function normalizeRole_(raw) {
  var cleaned = String(raw || '').trim();
  if (!cleaned) return '';
  var lower = cleaned.toLowerCase();
  if (lower === 'project_student' || lower === 'projectstudent') {
    return 'projectStudent';
  }
  for (var i = 0; i < ALLOWED_ROLES.length; i++) {
    if (ALLOWED_ROLES[i].toLowerCase() === lower) {
      return ALLOWED_ROLES[i];
    }
  }
  return '';
}

function parseList_(raw) {
  return String(raw || '')
    .split(',')
    .map(function (s) { return s.trim(); })
    .filter(function (s) { return s.length > 0; });
}

function parseEmailList_(raw) {
  var source = [];
  if (Array.isArray(raw)) {
    for (var i = 0; i < raw.length; i++) {
      source = source.concat(String(raw[i] || '').split(','));
    }
  } else {
    source = String(raw || '').split(',');
  }
  var seen = {};
  var out = [];
  for (var j = 0; j < source.length; j++) {
    var e = normalizeEmail_(source[j]);
    if (e && e.indexOf('@') !== -1 && e.indexOf(' ') === -1 && !seen[e]) {
      seen[e] = true;
      out.push(e);
    }
  }
  return out;
}

function validateMobileNumber_(raw) {
  if (raw === undefined || raw === null) return { ok: true, value: '' };
  var trimmed = String(raw).trim();
  if (!trimmed) return { ok: true, value: '' };
  if (!/^[+\d\s\-()]{7,24}$/.test(trimmed)) {
    return {
      ok: false,
      value: '',
      error: 'Enter a valid mobile number (digits, spaces, +, -, or parentheses).',
    };
  }
  var digits = trimmed.replace(/\D/g, '');
  if (digits.length < 7 || digits.length > 15) {
    return {
      ok: false,
      value: '',
      error: 'Mobile number must contain between 7 and 15 digits.',
    };
  }
  return { ok: true, value: trimmed };
}

function findForbiddenFields_(payload) {
  var found = [];
  for (var i = 0; i < FORBIDDEN_CLIENT_FIELDS.length; i++) {
    var key = FORBIDDEN_CLIENT_FIELDS[i];
    if (Object.prototype.hasOwnProperty.call(payload, key) && payload[key] !== undefined && payload[key] !== null) {
      found.push(key);
    }
  }
  return found;
}

function isValidWebAppUrl_(url) {
  return WEB_APP_URL_REGEX.test(String(url || '').trim());
}

function isExpired_(isoStr) {
  var ts = Date.parse(String(isoStr || ''));
  return !isFinite(ts) || ts <= Date.now();
}

function safeErrorMessage_(err) {
  var msg = err && err.message ? String(err.message) : String(err || 'Unexpected error');
  return msg.slice(0, 200);
}
