import fs from 'node:fs';
import path from 'node:path';
import { DatabaseSync } from 'node:sqlite';
import pg from 'pg';
import type { ServerConfig } from '../config.ts';

export type SqlParam = string | number | boolean | null;

export interface SqlClient {
  readonly dialect: 'postgres' | 'sqlite';
  query<T = Record<string, unknown>>(sql: string, params?: SqlParam[]): Promise<T[]>;
  execute(sql: string, params?: SqlParam[]): Promise<void>;
  close(): Promise<void>;
}

const SQLITE_SCHEMA = `
CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  display_name TEXT NOT NULL,
  email TEXT NOT NULL,
  normalized_email TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  requested_academic_rank TEXT NOT NULL DEFAULT 'other',
  approved_academic_rank TEXT NOT NULL DEFAULT 'other',
  account_status TEXT NOT NULL DEFAULT 'pending_verification',
  approval_status TEXT NOT NULL DEFAULT 'pending',
  email_verified INTEGER NOT NULL DEFAULT 0,
  email_verified_at TEXT,
  is_owner INTEGER NOT NULL DEFAULT 0,
  is_developer INTEGER NOT NULL DEFAULT 0,
  research_focus TEXT NOT NULL DEFAULT '',
  supervisor_ids_json TEXT NOT NULL DEFAULT '[]',
  co_supervisor_ids_json TEXT NOT NULL DEFAULT '[]',
  mentor_ids_json TEXT NOT NULL DEFAULT '[]',
  mobile_number TEXT NOT NULL DEFAULT '',
  avatar_color INTEGER NOT NULL DEFAULT 4280110808,
  approved_by TEXT,
  approved_at TEXT,
  rejected_by TEXT,
  rejected_at TEXT,
  deactivated_by TEXT,
  deactivated_at TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS sessions (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash TEXT NOT NULL UNIQUE,
  expires_at TEXT NOT NULL,
  revoked_at TEXT,
  created_at TEXT NOT NULL,
  last_seen_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS verification_tokens (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  purpose TEXT NOT NULL,
  target_email TEXT NOT NULL,
  token_hash TEXT NOT NULL UNIQUE,
  expires_at TEXT NOT NULL,
  used_at TEXT,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS approval_requests (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  display_name TEXT NOT NULL,
  normalized_email TEXT NOT NULL,
  requested_academic_rank TEXT NOT NULL,
  approved_academic_rank TEXT,
  requested_supervisor_id TEXT NOT NULL DEFAULT '',
  mobile_number TEXT NOT NULL DEFAULT '',
  assigned_approver_label TEXT NOT NULL DEFAULT '',
  assigned_approver_emails_json TEXT NOT NULL DEFAULT '[]',
  note TEXT NOT NULL DEFAULT '',
  status TEXT NOT NULL DEFAULT 'pending',
  decided_by TEXT,
  decided_at TEXT,
  expires_at TEXT NOT NULL,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS approval_action_tokens (
  id TEXT PRIMARY KEY,
  approval_request_id TEXT NOT NULL REFERENCES approval_requests(id) ON DELETE CASCADE,
  token_hash TEXT NOT NULL UNIQUE,
  intended_action TEXT NOT NULL DEFAULT 'both',
  recipient_email TEXT NOT NULL DEFAULT '',
  expires_at TEXT NOT NULL,
  used_at TEXT,
  used_by TEXT,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS audit_logs (
  id TEXT PRIMARY KEY,
  actor_user_id TEXT,
  target_user_id TEXT,
  event_type TEXT NOT NULL,
  details_json TEXT NOT NULL DEFAULT '{}',
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS group_details (
  id TEXT PRIMARY KEY,
  group_name TEXT NOT NULL,
  institution TEXT NOT NULL DEFAULT '',
  department TEXT NOT NULL DEFAULT '',
  policy_summary TEXT NOT NULL DEFAULT '',
  senior_visibility_default INTEGER NOT NULL DEFAULT 1,
  require_approval_for_new_members INTEGER NOT NULL DEFAULT 1,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS categories (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  icon_label TEXT NOT NULL DEFAULT 'modeling',
  display_color INTEGER NOT NULL DEFAULT 4278871664,
  description TEXT NOT NULL DEFAULT '',
  created_by TEXT,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS projects (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  owner_id TEXT NOT NULL REFERENCES users(id),
  start_date TEXT NOT NULL,
  due_date TEXT NOT NULL,
  progress INTEGER NOT NULL DEFAULT 0,
  visible_to_whole_group INTEGER NOT NULL DEFAULT 1,
  visibility_label TEXT NOT NULL DEFAULT 'Visible to whole group',
  members_json TEXT NOT NULL DEFAULT '[]',
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS work_lists (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  type TEXT NOT NULL DEFAULT 'work',
  owner_id TEXT NOT NULL REFERENCES users(id),
  category_id TEXT NOT NULL DEFAULT '',
  project_id TEXT,
  visibility_label TEXT NOT NULL DEFAULT '',
  shared_with_user_ids_json TEXT NOT NULL DEFAULT '[]',
  senior_visibility_enabled INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS tasks (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  list_id TEXT NOT NULL,
  project_id TEXT,
  owner_id TEXT NOT NULL REFERENCES users(id),
  status TEXT NOT NULL DEFAULT 'todo',
  priority TEXT NOT NULL DEFAULT 'medium',
  category_id TEXT NOT NULL DEFAULT '',
  start_date TEXT NOT NULL,
  due_date TEXT NOT NULL,
  due_time_label TEXT NOT NULL DEFAULT '17:00',
  assignee_ids_json TEXT NOT NULL DEFAULT '[]',
  collaborator_ids_json TEXT NOT NULL DEFAULT '[]',
  reviewer_ids_json TEXT NOT NULL DEFAULT '[]',
  watcher_ids_json TEXT NOT NULL DEFAULT '[]',
  dependency_ids_json TEXT NOT NULL DEFAULT '[]',
  restricted INTEGER NOT NULL DEFAULT 0,
  progress INTEGER NOT NULL DEFAULT 0,
  review_decision TEXT NOT NULL DEFAULT 'pending',
  review_notes TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS task_comments (
  id TEXT PRIMARY KEY,
  task_id TEXT NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
  author_id TEXT NOT NULL REFERENCES users(id),
  text TEXT NOT NULL,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS app_releases (
  id TEXT PRIMARY KEY,
  version TEXT NOT NULL,
  released_at TEXT NOT NULL,
  channel TEXT NOT NULL,
  notes_json TEXT NOT NULL DEFAULT '[]',
  created_by TEXT,
  created_at TEXT NOT NULL
);
`;

function toSqliteQuery(sql: string, params: SqlParam[] = []) {
  const bound: (string | number | null)[] = [];
  const converted = sql.replace(/\$(\d+)/g, (_, idxStr) => {
    const idx = Number(idxStr) - 1;
    const val = params[idx];
    if (typeof val === 'boolean') {
      bound.push(val ? 1 : 0);
    } else {
      bound.push(val ?? null);
    }
    return '?';
  });
  return { sql: converted, params: bound };
}

export async function createDatabase(config: ServerConfig): Promise<SqlClient> {
  if (config.databaseUrl) {
    const pool = new pg.Pool({ connectionString: config.databaseUrl });
    const migrationFiles = [
      '001_session_approval_roles_hardening.sql',
      '002_signup_mobile_and_role_approvers.sql',
    ];
    for (const fileName of migrationFiles) {
      const migrationPath = path.resolve(process.cwd(), 'server', 'migrations', fileName);
      if (fs.existsSync(migrationPath)) {
        const ddl = fs.readFileSync(migrationPath, 'utf8');
        await pool.query(ddl);
      }
    }
    return {
      dialect: 'postgres',
      async query<T = Record<string, unknown>>(sql: string, params: SqlParam[] = []) {
        const res = await pool.query(sql, params);
        return res.rows as T[];
      },
      async execute(sql: string, params: SqlParam[] = []) {
        await pool.query(sql, params);
      },
      async close() {
        await pool.end();
      },
    };
  }

  if (config.sqlitePath !== ':memory:') {
    fs.mkdirSync(path.dirname(config.sqlitePath), { recursive: true });
  }
  const db = new DatabaseSync(config.sqlitePath);
  db.exec('PRAGMA foreign_keys = ON;');
  db.exec(SQLITE_SCHEMA);

  // Safe idempotent upgrades for pre-existing SQLite database files
  const ensureSqliteColumn = (table: string, column: string, definition: string) => {
    const cols = db.prepare(`PRAGMA table_info(${table})`).all() as Array<{ name: string }>;
    if (!cols.some((c) => c.name === column)) {
      db.exec(`ALTER TABLE ${table} ADD COLUMN ${column} ${definition};`);
    }
  };
  ensureSqliteColumn('users', 'mobile_number', `TEXT NOT NULL DEFAULT ''`);
  ensureSqliteColumn('approval_requests', 'mobile_number', `TEXT NOT NULL DEFAULT ''`);
  ensureSqliteColumn('approval_requests', 'assigned_approver_label', `TEXT NOT NULL DEFAULT ''`);
  ensureSqliteColumn('approval_requests', 'assigned_approver_emails_json', `TEXT NOT NULL DEFAULT '[]'`);
  ensureSqliteColumn('approval_action_tokens', 'intended_action', `TEXT NOT NULL DEFAULT 'both'`);
  ensureSqliteColumn('approval_action_tokens', 'recipient_email', `TEXT NOT NULL DEFAULT ''`);

  return {
    dialect: 'sqlite',
    async query<T = Record<string, unknown>>(sql: string, params: SqlParam[] = []) {
      const { sql: converted, params: bound } = toSqliteQuery(sql, params);
      const stmt = db.prepare(converted);
      return stmt.all(...bound) as T[];
    },
    async execute(sql: string, params: SqlParam[] = []) {
      const { sql: converted, params: bound } = toSqliteQuery(sql, params);
      const stmt = db.prepare(converted);
      stmt.run(...bound);
    },
    async close() {
      db.close();
    },
  };
}
