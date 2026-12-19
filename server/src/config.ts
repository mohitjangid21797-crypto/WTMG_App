import crypto from 'node:crypto';
import path from 'node:path';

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
  smtp: {
    host: string;
    port: number;
    secure: boolean;
    user: string;
    pass: string;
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

export function normalizeEmail(email: string): string {
  return String(email || '').trim().toLowerCase();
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

export function loadServerConfig(overrides: Partial<ServerConfig> = {}): ServerConfig {
  const port = Number(process.env.PORT || 4000);
  const sqliteDefault = path.resolve(process.cwd(), 'server', 'data', 'wtmg.sqlite');
  const originsRaw = process.env.WTMG_CORS_ORIGINS || '';
  const allowedCorsOrigins = originsRaw
    .split(',')
    .map((o) => o.trim())
    .filter(Boolean);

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
    smtp: {
      host: (process.env.SMTP_HOST || '').trim(),
      port: Number(process.env.SMTP_PORT || 587),
      secure: (process.env.SMTP_SECURE || 'false').toLowerCase() === 'true',
      user: (process.env.SMTP_USER || '').trim(),
      pass: (process.env.SMTP_PASS || '').trim(),
      from: (process.env.MAIL_FROM || '').trim(),
    },
    ...overrides,
  };
}
