-- WTMG Sign-Up Mobile Number, Role-to-Approver Routing, and Scoped Action Tokens Migration
-- Target: PostgreSQL 14+ (Idempotent & non-destructive)

BEGIN;

ALTER TABLE users ADD COLUMN IF NOT EXISTS mobile_number TEXT NOT NULL DEFAULT '';

ALTER TABLE approval_requests ADD COLUMN IF NOT EXISTS mobile_number TEXT NOT NULL DEFAULT '';
ALTER TABLE approval_requests ADD COLUMN IF NOT EXISTS assigned_approver_label TEXT NOT NULL DEFAULT '';
ALTER TABLE approval_requests ADD COLUMN IF NOT EXISTS assigned_approver_emails_json TEXT NOT NULL DEFAULT '[]';

ALTER TABLE approval_action_tokens ADD COLUMN IF NOT EXISTS intended_action TEXT NOT NULL DEFAULT 'both';
ALTER TABLE approval_action_tokens ADD COLUMN IF NOT EXISTS recipient_email TEXT NOT NULL DEFAULT '';

COMMIT;
