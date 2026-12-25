# WTMG repository architecture

This document describes the repository currently checked out. The Flutter guide is the detailed reference for the app a user runs on Android, iOS, web, and supported desktop targets.

## Main components

```text
Flutter client (`lib/`)
  ├─ AppState and feature state
  ├─ repositories and local/demo data
  ├─ WtmgApiClient ───────────────► Fastify API (`server/`) ─► PostgreSQL
  ├─ AppsScriptAuthService ───────► Apps Script `/exec` ─────► Google Sheets + MailApp
  └─ Backup services ─────────────► device JSON / Google Drive API

React/Vite web source (`src/`, `web/`) is also present in the repository.
```

## Flutter client

- `lib/app/` creates the app, routes, navigation shell, and theme.
- `lib/features/` contains user-facing screens.
- `lib/data/models/` defines workspace data shapes.
- `lib/data/repositories/` and `lib/state/` manage the current in-app workspace state.
- `lib/data/services/` contains HTTP, Apps Script auth, and backup integrations.

## Sign-in and workspace data are separate concerns

The Apps Script integration verifies Google ID tokens and gates signup access through `PENDING`, `APPROVED`, or `REJECTED` status. Its Sheet is an approval registry; it is not the workspace task-sync database.

The Fastify service provides server-backed authentication and workspace API routes. The Flutter client also has local/demo state and JSON import/export. Which records are available depends on the selected mode and connected backend. Apps Script approval alone does not synchronize tasks, projects, or lists across users.

## Approval service

`apps-script/Code.gs` accepts Google auth/status requests, verifies ID tokens against configured OAuth audiences, records requests in Google Sheets, and emails approvers with single-use approval/rejection links. Script Properties hold the spreadsheet, web app URL, OAuth allowlist, and approver rules. See [SETUP-APPS-SCRIPT.md](SETUP-APPS-SCRIPT.md).

## Fastify server

`server/src/` contains the API entry point, configuration, database access, auth/admin/workspace routes, security helpers, and mail integration. `server/migrations/` contains SQL migrations. Server setup and deployment use `.env.example` and the relevant deployment docs; server credentials must stay server-side.

## Backup services

The Flutter client exports and imports versioned workspace JSON and can upload/list/download its own backup files through the Google Drive API with the `drive.file` scope. This client-side feature is distinct from any scheduled or group-level backup provided by a server deployment. See [FLUTTER-APP-GUIDE.md](FLUTTER-APP-GUIDE.md).

## Security boundaries

- Apps Script validates Google identity and makes approval decisions server-side; client-supplied status or approver fields must not grant access.
- OAuth client IDs are public identifiers. OAuth client secrets, signing keys, service-account private keys, and admin tokens are secrets and must not be committed or embedded in Flutter assets.
- A demo session is not an authenticated or approved server session.
- Backup JSON may contain names, email addresses, and workspace data. Store and share it accordingly.
