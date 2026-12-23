# WTMG Google Apps Script Backend

This folder contains the free-tier Google Apps Script HTTPS backend for WTMG's Google Sign-In admin-approved signup flow:

- `Code.gs` — Web App handlers (`doGet`, `doPost`), Google ID token validation, Google Sheets persistence (`SignupRequests`, `ApprovalTokens`, `AuditLogs`), `LockService` concurrency guards, single-use SHA-256-hashed expiring approval tokens, self-approval protection, and `MailApp` email delivery.
- `appsscript.json` — Apps Script V8 manifest with minimal OAuth scopes (`spreadsheets`, `script.send_mail`, `script.external_request`).

See `Docs/SETUP-APPS-SCRIPT.md` for complete step-by-step setup, Script Properties, OAuth configuration, quotas, platform limitations, and manual verification steps.
