import { normalizeEmail, type ServerConfig } from '../config.ts';
import {
  isAllowlistedDeveloper,
  isAllowlistedOwner,
  type AccountStatus,
} from '../policy/rolePolicy.ts';
import { generateId } from '../security/crypto.ts';
import type { SqlClient } from './database.ts';

export interface ReconcileChange {
  userId: string;
  normalizedEmail: string;
  previousOwner: boolean;
  nextOwner: boolean;
  previousDeveloper: boolean;
  nextDeveloper: boolean;
}

export interface ReconcileReport {
  status: 'APPLIED' | 'NO_CHANGES' | 'LOCKOUT_PREVENTED';
  totalUsers: number;
  eligibleActiveVerifiedOwners: number;
  message: string;
  changes: ReconcileChange[];
}

interface RawUserRow {
  id: string;
  email: string;
  normalized_email: string;
  account_status: string;
  approval_status: string;
  email_verified: boolean | number;
  is_owner: boolean | number;
  is_developer: boolean | number;
}

function asBool(val: boolean | number | null | undefined): boolean {
  return val === true || val === 1;
}

/**
 * Safely reconciles existing user accounts against trusted server Owner & Developer allowlists:
 * - Preserves approved academic ranks and workspace records.
 * - Grants Owner/Developer only to active, email-verified, allowlisted accounts.
 * - Blocks enforcement and reports a lockout warning if revoking unauthorized Owners would leave zero active Owners.
 * - Logs every change to audit_logs.
 */
export async function reconcileExistingAccounts(
  db: SqlClient,
  config: ServerConfig,
  options: { dryRun?: boolean; actorUserId?: string | null } = {},
): Promise<ReconcileReport> {
  const rows = await db.query<RawUserRow>(
    `SELECT id, email, normalized_email, account_status, approval_status, email_verified, is_owner, is_developer
     FROM users`,
  );

  if (rows.length === 0) {
    return {
      status: 'NO_CHANGES',
      totalUsers: 0,
      eligibleActiveVerifiedOwners: 0,
      message: 'No existing accounts found; clean database.',
      changes: [],
    };
  }

  let eligibleOwners = 0;
  let currentlyFlaggedOwners = 0;

  const planned: ReconcileChange[] = [];

  for (const row of rows) {
    const normalized = normalizeEmail(row.normalized_email || row.email);
    const verified = asBool(row.email_verified);
    const status = (row.account_status || 'pending_verification') as AccountStatus;
    const approved = row.approval_status === 'approved';
    const prevOwner = asBool(row.is_owner);
    const prevDev = asBool(row.is_developer);

    if (prevOwner) currentlyFlaggedOwners += 1;

    const nextOwner =
      approved && isAllowlistedOwner(normalized, verified, status, config);
    const nextDev =
      approved && isAllowlistedDeveloper(normalized, verified, status, config);

    if (nextOwner) eligibleOwners += 1;

    if (prevOwner !== nextOwner || prevDev !== nextDev) {
      planned.push({
        userId: row.id,
        normalizedEmail: normalized,
        previousOwner: prevOwner,
        nextOwner,
        previousDeveloper: prevDev,
        nextDeveloper: nextDev,
      });
    }
  }

  if (rows.length > 0 && eligibleOwners === 0) {
    const warnMsg =
      currentlyFlaggedOwners > 0
        ? 'LOCKOUT_PREVENTED: Enforcing Owner allowlist would leave zero active verified Owners. Ensure at least one allowlisted Owner account is active and email-verified before enforcing.'
        : 'LOCKOUT_PREVENTED: Zero active verified accounts match WTMG_OWNER_ALLOWLIST. Skipping destructive privilege enforcement until an allowlisted Owner is active and verified.';

    await db.execute(
      `INSERT INTO audit_logs (id, actor_user_id, target_user_id, event_type, details_json, created_at)
       VALUES ($1, $2, $3, $4, $5, $6)`,
      [
        generateId('aud'),
        options.actorUserId ?? null,
        null,
        'migration_lockout_prevented',
        JSON.stringify({ message: warnMsg, totalUsers: rows.length }),
        new Date().toISOString(),
      ],
    );

    return {
      status: 'LOCKOUT_PREVENTED',
      totalUsers: rows.length,
      eligibleActiveVerifiedOwners: 0,
      message: warnMsg,
      changes: [],
    };
  }

  if (planned.length === 0) {
    return {
      status: 'NO_CHANGES',
      totalUsers: rows.length,
      eligibleActiveVerifiedOwners: eligibleOwners,
      message: 'All existing accounts already match server Owner and Developer allowlists.',
      changes: [],
    };
  }

  if (options.dryRun) {
    return {
      status: 'APPLIED',
      totalUsers: rows.length,
      eligibleActiveVerifiedOwners: eligibleOwners,
      message: `Dry-run: ${planned.length} account(s) would be reconciled.`,
      changes: planned,
    };
  }

  const now = new Date().toISOString();
  for (const ch of planned) {
    await db.execute(
      `UPDATE users SET is_owner = $1, is_developer = $2, updated_at = $3 WHERE id = $4`,
      [ch.nextOwner, ch.nextDeveloper, now, ch.userId],
    );
    await db.execute(
      `INSERT INTO audit_logs (id, actor_user_id, target_user_id, event_type, details_json, created_at)
       VALUES ($1, $2, $3, $4, $5, $6)`,
      [
        generateId('aud'),
        options.actorUserId ?? null,
        ch.userId,
        'migration_reconcile',
        JSON.stringify(ch),
        now,
      ],
    );
  }

  return {
    status: 'APPLIED',
    totalUsers: rows.length,
    eligibleActiveVerifiedOwners: eligibleOwners,
    message: `Reconciled ${planned.length} account(s) against server allowlists.`,
    changes: planned,
  };
}
