import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';

export interface RoleApproverConfig {
  label: string;
  emails: string[];
}

export type EmailProvider = 'smtp' | 'gmail_api' | 'gmail_service_account';

export interface ServerConfig {
  port: number;
  publicBaseUrl: string;
  databaseUrl: string;
  sqlitePath: string;
  sessionSecret: string;
  sessionTtlHours: number;
  verificationTokenTtlHours: number;
  approvalLinkTtlHours: number;
  ownerAllowlist: Set<string>;
  developerAllowlist: Set<string>;
  categoryAdminRanks: Set<string>;
  allowedCorsOrigins: string[];
  roleApproverMap: Record<string, RoleApproverConfig>;
  defaultApprover: RoleApproverConfig;
  approvalCcOwners: boolean;
  approvalCcDevelopers: boolean;
  emailProvider: EmailProvider;
  smtp: {
    host: string;
    port: number;
    secure: boolean;
    user: string;
    pass: string;
    from: string;
  };
  gmailApi: {
    clientId: string;
    clientSecret: string;
    refreshToken: string;
    senderEmail: string;
    from: string;
  };
  gmailServiceAccount: {
    clientEmail: string;
    privateKey: string;
    delegatedUser: string;
    from: string;
  };
}

const DEFAULT_OWNER_ALLOWLIST = [
  'anshul.yadav@wr.iitr.ac.in',
  'anshulyadav.iitr@gmail.com',
  'anshulyadav.iitk@gmail.com',
];

const DEFAULT_DEVELOPER_ALLOWLIST = [
  'yaswanth_a@wr.iitr.ac.in',
];

const DEFAULT_CATEGORY_ADMIN_RANKS = ['phd'];

const RANK_ENV_SUFFIXES: Array<{ key: string; suffix: string }> = [
  { key: 'professor', suffix: 'PROFESSOR' },
  { key: 'postdoc', suffix: 'POSTDOC' },
  { key: 'phd', suffix: 'PHD' },
  { key: 'mtech', suffix: 'MTECH' },
  { key: 'projectStudent', suffix: 'PROJECT_STUDENT' },
  { key: 'intern', suffix: 'INTERN' },
  { key: 'other', suffix: 'OTHER' },
];

export function normalizeEmail(email: string): string {
  return String(email || '').trim().toLowerCase();
}

function parseEmailList(raw: unknown): string[] {
  const values: string[] = [];
  if (Array.isArray(raw)) {
    for (const item of raw) {
      if (typeof item === 'string') values.push(...item.split(','));
    }
  } else if (typeof raw === 'string') {
    values.push(...raw.split(','));
  }
  const seen = new Set<string>();
  for (const entry of values) {
    const normalized = normalizeEmail(entry);
    if (normalized && normalized.includes('@') && !normalized.includes(' ')) {
      seen.add(normalized);
    }
  }
  return Array.from(seen);
}

function parseRoleApproverMapEnv(): Record<string, RoleApproverConfig> {
  const map: Record<string, RoleApproverConfig> = {};
  const rawJson = (process.env.ROLE_APPROVER_MAP_JSON || '').trim();
  if (rawJson) {
    try {
      const parsed = JSON.parse(rawJson) as Record<string, unknown>;
      if (parsed && typeof parsed === 'object' && !Array.isArray(parsed)) {
        for (const [rankKey, value] of Object.entries(parsed)) {
          const normalizedKey = rankKey.trim() === 'projectStudent'
            ? 'projectStudent'
            : rankKey.trim().toLowerCase() === 'project_student' ||
                rankKey.trim().toLowerCase() === 'projectstudent'
              ? 'projectStudent'
              : rankKey.trim().toLowerCase();
          if (typeof value === 'string' || Array.isArray(value)) {
            const emails = parseEmailList(value);
            if (emails.length > 0) {
              map[normalizedKey] = { label: 'Assigned Approver', emails };
            }
          } else if (value && typeof value === 'object') {
            const rec = value as Record<string, unknown>;
            const emails = parseEmailList(rec.emails ?? rec.email);
            const label = String(rec.label ?? rec.name ?? 'Assigned Approver').trim();
            if (emails.length > 0 || label) {
              map[normalizedKey] = { label: label || 'Assigned Approver', emails };
            }
          }
        }
      }
    } catch {
      // Ignore malformed JSON instead of crashing startup; fallback resolution still applies safely.
      console.warn('[WTMG config] Invalid ROLE_APPROVER_MAP_JSON; ignoring it.');
    }
  }

  for (const { key, suffix } of RANK_ENV_SUFFIXES) {
    const envEmails = parseEmailList(process.env[`APPROVER_EMAIL_${suffix}`]);
    const envLabel = (process.env[`APPROVER_NAME_${suffix}`] || '').trim();
    if (envEmails.length > 0 || envLabel) {
      const existing = map[key];
      map[key] = {
        label: envLabel || existing?.label || 'Assigned Approver',
        emails: envEmails.length > 0 ? envEmails : existing?.emails ?? [],
      };
    }
  }

  return map;
}

function parseAllowlistEnv(raw: string | undefined, defaults: string[]): Set<string> {
  const source = raw && raw.trim().length > 0 ? raw.split(',') : defaults;
  const set = new Set<string>();
  for (const entry of source) {
    const normalized = normalizeEmail(entry);
    if (normalized.length > 0 && normalized.includes('@')) {
      set.add(normalized);
    }
  }
  return set;
}

function parseRankListEnv(raw: string | undefined, defaults: string[]): Set<string> {
  const source = raw && raw.trim().length > 0 ? raw.split(',') : defaults;
  const set = new Set<string>();
  for (const entry of source) {
    const normalized = entry.trim().toLowerCase();
    if (normalized.length > 0) {
      set.add(normalized);
    }
  }
  return set;
}

let cachedFallbackSecret: string | null = null;

function getSessionSecret(envSecret: string | undefined): string {
  if (envSecret && envSecret.trim().length >= 16) {
    return envSecret.trim();
  }
  if (!cachedFallbackSecret) {
    cachedFallbackSecret = crypto.randomBytes(32).toString('hex');
  }
  return cachedFallbackSecret;
}

function parseGmailServiceAccountEnv(mailFrom: string): ServerConfig['gmailServiceAccount'] {
  let jsonEmail = '';
  let jsonPrivateKey = '';

  const rawJson = (process.env.GMAIL_SERVICE_ACCOUNT_JSON || '').trim();
  const rawBase64 = (process.env.GMAIL_SERVICE_ACCOUNT_JSON_BASE64 || '').trim();
  const keyPath = (process.env.GMAIL_SERVICE_ACCOUNT_KEY_PATH || '').trim();

  let candidateJson = rawJson;
  if (!candidateJson && rawBase64) {
    try {
      candidateJson = Buffer.from(rawBase64, 'base64').toString('utf8').trim();
    } catch {
      console.warn('[WTMG config] Invalid GMAIL_SERVICE_ACCOUNT_JSON_BASE64; ignoring it.');
    }
  }
  if (!candidateJson && keyPath) {
    try {
      if (fs.existsSync(keyPath)) {
        candidateJson = fs.readFileSync(keyPath, 'utf8').trim();
      }
    } catch {
      console.warn('[WTMG config] Unable to read GMAIL_SERVICE_ACCOUNT_KEY_PATH; ignoring it.');
    }
  }

  if (candidateJson) {
    try {
      const parsed = JSON.parse(candidateJson) as {
        client_email?: unknown;
        private_key?: unknown;
      };
      if (parsed && typeof parsed === 'object') {
        if (typeof parsed.client_email === 'string') {
          jsonEmail = normalizeEmail(parsed.client_email);
        }
        if (typeof parsed.private_key === 'string') {
          jsonPrivateKey = parsed.private_key;
        }
      }
    } catch {
      // Never log credential payload contents.
      console.warn('[WTMG config] Invalid Gmail service account JSON; ignoring it.');
    }
  }

  const envEmail = normalizeEmail(process.env.GMAIL_SERVICE_ACCOUNT_EMAIL || '');
  const envPrivateKey = process.env.GMAIL_SERVICE_ACCOUNT_PRIVATE_KEY || '';
  const rawPrivateKey = (envPrivateKey || jsonPrivateKey).trim();
  const normalizedPrivateKey = rawPrivateKey.replace(/\\n/g, '\n');

  const delegatedUser = normalizeEmail(
    process.env.GMAIL_DELEGATED_USER || process.env.GMAIL_SENDER_EMAIL || '',
  );

  return {
    clientEmail: envEmail || jsonEmail,
    privateKey: normalizedPrivateKey,
    delegatedUser,
    from: mailFrom,
  };
}

export function loadServerConfig(overrides: Partial<ServerConfig> = {}): ServerConfig {
  const port = Number(process.env.PORT || 4000);
  const sqliteDefault = path.resolve(process.cwd(), 'server', 'data', 'wtmg.sqlite');
  const originsRaw = process.env.WTMG_CORS_ORIGINS || '';
  const allowedCorsOrigins = originsRaw
    .split(',')
    .map((o) => o.trim())
    .filter(Boolean);

  const rawProvider = (process.env.EMAIL_PROVIDER || process.env.EMAIL_MODE || 'smtp')
    .trim()
    .toLowerCase();
  const emailProvider: EmailProvider =
    rawProvider === 'gmail_service_account'
      ? 'gmail_service_account'
      : rawProvider === 'gmail_api'
        ? 'gmail_api'
        : 'smtp';
  const mailFrom = (process.env.MAIL_FROM || process.env.EMAIL_FROM || '').trim();

  return {
    port: Number.isFinite(port) && port > 0 ? port : 4000,
    publicBaseUrl: (process.env.PUBLIC_BASE_URL || `http://localhost:${port}`).replace(/\/+$/, ''),
    databaseUrl: (process.env.DATABASE_URL || '').trim(),
    sqlitePath: (process.env.WTMG_SQLITE_PATH || sqliteDefault).trim(),
    sessionSecret: getSessionSecret(process.env.SESSION_SECRET),
    sessionTtlHours: Number(process.env.WTMG_SESSION_TTL_HOURS || 24 * 30),
    verificationTokenTtlHours: Number(process.env.WTMG_VERIFICATION_TTL_HOURS || 24),
    approvalLinkTtlHours: Number(process.env.WTMG_APPROVAL_TTL_HOURS || 72),
    ownerAllowlist: parseAllowlistEnv(
      process.env.WTMG_OWNER_ALLOWLIST,
      DEFAULT_OWNER_ALLOWLIST,
    ),
    developerAllowlist: parseAllowlistEnv(
      process.env.WTMG_DEVELOPER_ALLOWLIST,
      DEFAULT_DEVELOPER_ALLOWLIST,
    ),
    categoryAdminRanks: parseRankListEnv(
      process.env.WTMG_CATEGORY_ADMIN_RANKS,
      DEFAULT_CATEGORY_ADMIN_RANKS,
    ),
    allowedCorsOrigins,
    roleApproverMap: parseRoleApproverMapEnv(),
    defaultApprover: {
      label: (process.env.DEFAULT_APPROVER_NAME || 'Workspace Approver').trim(),
      emails: parseEmailList(process.env.DEFAULT_APPROVER_EMAIL),
    },
    approvalCcOwners: (process.env.APPROVAL_CC_OWNERS || 'false').toLowerCase() === 'true',
    approvalCcDevelopers: (process.env.APPROVAL_CC_DEVELOPERS || 'false').toLowerCase() === 'true',
    emailProvider,
    smtp: {
      host: (process.env.SMTP_HOST || '').trim(),
      port: Number(process.env.SMTP_PORT || 587),
      secure: (process.env.SMTP_SECURE || 'false').toLowerCase() === 'true',
      user: (process.env.SMTP_USER || '').trim(),
      pass: (process.env.SMTP_PASS || '').trim(),
      from: mailFrom,
    },
    gmailApi: {
      clientId: (process.env.GMAIL_CLIENT_ID || '').trim(),
      clientSecret: (process.env.GMAIL_CLIENT_SECRET || '').trim(),
      refreshToken: (process.env.GMAIL_REFRESH_TOKEN || '').trim(),
      senderEmail: normalizeEmail(process.env.GMAIL_SENDER_EMAIL || ''),
      from: mailFrom,
    },
    gmailServiceAccount: parseGmailServiceAccountEnv(mailFrom),
    ...overrides,
  };
}
