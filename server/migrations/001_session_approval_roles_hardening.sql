-- WTMG Session Persistence, Approval Workflow, and Server-Side Role Hardening Migration
-- Target: PostgreSQL 14+ (Non-destructive; preserves existing users, ranks, tasks, lists, and projects)
-- Rollout instructions:
--   1. Back up database (`pg_dump`) before running.
--   2. Set WTMG_OWNER_ALLOWLIST, WTMG_DEVELOPER_ALLOWLIST, WTMG_CATEGORY_ADMIN_RANKS in server env.
--   3. Apply this DDL migration inside a transaction.
--   4. Run `npm run server:migrate` (runs reconciliation with lockout protection and logs every change to audit_logs).

BEGIN;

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
  email_verified BOOLEAN NOT NULL DEFAULT FALSE,
  email_verified_at TIMESTAMPTZ,
  is_owner BOOLEAN NOT NULL DEFAULT FALSE,
  is_developer BOOLEAN NOT NULL DEFAULT FALSE,
  research_focus TEXT NOT NULL DEFAULT '',
  supervisor_ids_json TEXT NOT NULL DEFAULT '[]',
  co_supervisor_ids_json TEXT NOT NULL DEFAULT '[]',
  mentor_ids_json TEXT NOT NULL DEFAULT '[]',
  avatar_color BIGINT NOT NULL DEFAULT 4280110808,
  approved_by TEXT,
  approved_at TIMESTAMPTZ,
  rejected_by TEXT,
  rejected_at TIMESTAMPTZ,
  deactivated_by TEXT,
  deactivated_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Safe idempotent column additions if upgrading an existing older users table
ALTER TABLE users ADD COLUMN IF NOT EXISTS normalized_email TEXT;
ALTER TABLE users ADD COLUMN IF NOT EXISTS requested_academic_rank TEXT NOT NULL DEFAULT 'other';
ALTER TABLE users ADD COLUMN IF NOT EXISTS approved_academic_rank TEXT NOT NULL DEFAULT 'other';
ALTER TABLE users ADD COLUMN IF NOT EXISTS account_status TEXT NOT NULL DEFAULT 'pending_verification';
ALTER TABLE users ADD COLUMN IF NOT EXISTS approval_status TEXT NOT NULL DEFAULT 'pending';
ALTER TABLE users ADD COLUMN IF NOT EXISTS email_verified BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE users ADD COLUMN IF NOT EXISTS email_verified_at TIMESTAMPTZ;
ALTER TABLE users ADD COLUMN IF NOT EXISTS is_owner BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE users ADD COLUMN IF NOT EXISTS is_developer BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE users ADD COLUMN IF NOT EXISTS approved_by TEXT;
ALTER TABLE users ADD COLUMN IF NOT EXISTS approved_at TIMESTAMPTZ;
ALTER TABLE users ADD COLUMN IF NOT EXISTS rejected_by TEXT;
ALTER TABLE users ADD COLUMN IF NOT EXISTS rejected_at TIMESTAMPTZ;
ALTER TABLE users ADD COLUMN IF NOT EXISTS deactivated_by TEXT;
ALTER TABLE users ADD COLUMN IF NOT EXISTS deactivated_at TIMESTAMPTZ;

UPDATE users
SET normalized_email = LOWER(TRIM(email))
WHERE normalized_email IS NULL OR normalized_email <> LOWER(TRIM(email));

CREATE UNIQUE INDEX IF NOT EXISTS idx_users_normalized_email ON users (normalized_email);

CREATE TABLE IF NOT EXISTS sessions (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash TEXT NOT NULL UNIQUE,
  expires_at TIMESTAMPTZ NOT NULL,
  revoked_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_seen_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_sessions_user_id ON sessions (user_id);

CREATE TABLE IF NOT EXISTS verification_tokens (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  purpose TEXT NOT NULL,
  target_email TEXT NOT NULL,
  token_hash TEXT NOT NULL UNIQUE,
  expires_at TIMESTAMPTZ NOT NULL,
  used_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS approval_requests (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  display_name TEXT NOT NULL,
  normalized_email TEXT NOT NULL,
  requested_academic_rank TEXT NOT NULL,
  approved_academic_rank TEXT,
  requested_supervisor_id TEXT NOT NULL DEFAULT '',
  note TEXT NOT NULL DEFAULT '',
  status TEXT NOT NULL DEFAULT 'pending',
  decided_by TEXT,
  decided_at TIMESTAMPTZ,
  expires_at TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS approval_action_tokens (
  id TEXT PRIMARY KEY,
  approval_request_id TEXT NOT NULL REFERENCES approval_requests(id) ON DELETE CASCADE,
  token_hash TEXT NOT NULL UNIQUE,
  expires_at TIMESTAMPTZ NOT NULL,
  used_at TIMESTAMPTZ,
  used_by TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS audit_logs (
  id TEXT PRIMARY KEY,
  actor_user_id TEXT,
  target_user_id TEXT,
  event_type TEXT NOT NULL,
  details_json TEXT NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_audit_logs_created_at ON audit_logs (created_at DESC);

CREATE TABLE IF NOT EXISTS group_details (
  id TEXT PRIMARY KEY,
  group_name TEXT NOT NULL,
  institution TEXT NOT NULL DEFAULT '',
  department TEXT NOT NULL DEFAULT '',
  policy_summary TEXT NOT NULL DEFAULT '',
  senior_visibility_default BOOLEAN NOT NULL DEFAULT TRUE,
  require_approval_for_new_members BOOLEAN NOT NULL DEFAULT TRUE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS categories (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  icon_label TEXT NOT NULL DEFAULT 'modeling',
  display_color BIGINT NOT NULL DEFAULT 4278871664,
  description TEXT NOT NULL DEFAULT '',
  created_by TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS projects (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  owner_id TEXT NOT NULL REFERENCES users(id),
  start_date TIMESTAMPTZ NOT NULL,
  due_date TIMESTAMPTZ NOT NULL,
  progress INTEGER NOT NULL DEFAULT 0,
  visible_to_whole_group BOOLEAN NOT NULL DEFAULT TRUE,
  visibility_label TEXT NOT NULL DEFAULT 'Visible to whole group',
  members_json TEXT NOT NULL DEFAULT '[]',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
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
  senior_visibility_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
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
  start_date TIMESTAMPTZ NOT NULL,
  due_date TIMESTAMPTZ NOT NULL,
  due_time_label TEXT NOT NULL DEFAULT '17:00',
  assignee_ids_json TEXT NOT NULL DEFAULT '[]',
  collaborator_ids_json TEXT NOT NULL DEFAULT '[]',
  reviewer_ids_json TEXT NOT NULL DEFAULT '[]',
  watcher_ids_json TEXT NOT NULL DEFAULT '[]',
  dependency_ids_json TEXT NOT NULL DEFAULT '[]',
  restricted BOOLEAN NOT NULL DEFAULT FALSE,
  progress INTEGER NOT NULL DEFAULT 0,
  review_decision TEXT NOT NULL DEFAULT 'pending',
  review_notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS task_comments (
  id TEXT PRIMARY KEY,
  task_id TEXT NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
  author_id TEXT NOT NULL REFERENCES users(id),
  text TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS app_releases (
  id TEXT PRIMARY KEY,
  version TEXT NOT NULL,
  released_at TEXT NOT NULL,
  channel TEXT NOT NULL,
  notes_json TEXT NOT NULL DEFAULT '[]',
  created_by TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMIT;
