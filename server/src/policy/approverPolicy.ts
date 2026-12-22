import { normalizeEmail, type RoleApproverConfig, type ServerConfig } from '../config.ts';
import type { AcademicRankKey, DbUserRecord } from './rolePolicy.ts';

export interface ResolvedApprover {
  configured: boolean;
  label: string;
  emails: string[];
  source: 'role_map' | 'default_env' | 'owner_allowlist' | 'none';
}

export function validateMobileNumber(raw: unknown): {
  ok: boolean;
  value: string;
  error?: string;
} {
  if (raw === undefined || raw === null) {
    return { ok: true, value: '' };
  }
  const trimmed = String(raw).trim();
  if (!trimmed) {
    return { ok: true, value: '' };
  }
  if (!/^[+\d\s\-()]{7,24}$/.test(trimmed)) {
    return {
      ok: false,
      value: '',
      error: 'Enter a valid mobile number (digits, spaces, +, -, or parentheses).',
    };
  }
  const digitsOnly = trimmed.replace(/\D/g, '');
  if (digitsOnly.length < 7 || digitsOnly.length > 15) {
    return {
      ok: false,
      value: '',
      error: 'Mobile number must contain between 7 and 15 digits.',
    };
  }
  return { ok: true, value: trimmed };
}

function uniqueValidEmails(candidates: Iterable<string>): string[] {
  const out = new Set<string>();
  for (const raw of candidates) {
    const email = normalizeEmail(raw);
    if (email && email.includes('@') && !email.includes(' ')) {
      out.add(email);
    }
  }
  return Array.from(out);
}

/**
 * Determines the backend-trusted approver(s) for a requested academic rank.
 * Priority:
 *   1. Explicit role-to-approver mapping (ROLE_APPROVER_MAP_JSON or APPROVER_EMAIL_<RANK>)
 *   2. Explicit DEFAULT_APPROVER_EMAIL fallback
 *   3. Workspace Owner allowlist (WTMG_OWNER_ALLOWLIST / default owner allowlist)
 * Never reads client-supplied approver values.
 */
export function resolveApproverForRank(
  rank: AcademicRankKey,
  config: ServerConfig,
  activeUsers: DbUserRecord[] = [],
): ResolvedApprover {
  const mapped: RoleApproverConfig | undefined = config.roleApproverMap[rank];
  if (mapped) {
    const mappedEmails = uniqueValidEmails(mapped.emails);
    if (mappedEmails.length > 0) {
      const recipients = new Set<string>(mappedEmails);
      if (config.approvalCcOwners) {
        for (const ownerEmail of config.ownerAllowlist) {
          recipients.add(normalizeEmail(ownerEmail));
        }
      }
      return {
        configured: true,
        label: mapped.label.trim() || 'Assigned Approver',
        emails: Array.from(recipients),
        source: 'role_map',
      };
    }
  }

  const defaultEmails = uniqueValidEmails(config.defaultApprover.emails);
  if (defaultEmails.length > 0) {
    const recipients = new Set<string>(defaultEmails);
    if (config.approvalCcOwners) {
      for (const ownerEmail of config.ownerAllowlist) {
        recipients.add(normalizeEmail(ownerEmail));
      }
    }
    return {
      configured: true,
      label: config.defaultApprover.label.trim() || 'Workspace Approver',
      emails: Array.from(recipients),
      source: 'default_env',
    };
  }

  const ownerEmails = new Set<string>();
  for (const u of activeUsers) {
    if (
      u.approvalStatus === 'approved' &&
      u.emailVerified &&
      u.accountStatus === 'active' &&
      config.ownerAllowlist.has(normalizeEmail(u.normalizedEmail))
    ) {
      ownerEmails.add(normalizeEmail(u.normalizedEmail));
    }
  }
  for (const ownerEmail of config.ownerAllowlist) {
    const normalized = normalizeEmail(ownerEmail);
    if (normalized && normalized.includes('@')) ownerEmails.add(normalized);
  }
  if (config.approvalCcDevelopers) {
    for (const devEmail of config.developerAllowlist) {
      const normalized = normalizeEmail(devEmail);
      if (normalized && normalized.includes('@')) ownerEmails.add(normalized);
    }
  }

  const list = Array.from(ownerEmails);
  if (list.length > 0) {
    return {
      configured: true,
      label: mapped?.label.trim() || 'Workspace Owner',
      emails: list,
      source: 'owner_allowlist',
    };
  }

  return {
    configured: false,
    label: '',
    emails: [],
    source: 'none',
  };
}

export function isAuthorizedApproverForRequest(
  actorEmail: string,
  isOwner: boolean,
  isDeveloper: boolean,
  assignedApproverEmails: string[],
): boolean {
  if (isOwner || isDeveloper) return true;
  const normalizedActor = normalizeEmail(actorEmail);
  return assignedApproverEmails.some((e) => normalizeEmail(e) === normalizedActor);
}
