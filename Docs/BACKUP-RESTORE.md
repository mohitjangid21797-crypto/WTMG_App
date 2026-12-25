# Backup and restore

This file distinguishes the Flutter user's JSON backup feature from server-level group backups. For the current Flutter implementation, see [FLUTTER-APP-GUIDE.md](FLUTTER-APP-GUIDE.md).

## Flutter user backup

Open **Settings → Backup and restore**. The screen offers:

- **Backup to Google Drive:** exports the current AppState as JSON and uploads a WTMG-tagged backup file to the signed-in user's Drive.
- **Restore from Google Drive:** lists WTMG backup files, downloads the selected file, validates it, asks for confirmation, then imports its records into AppState.
- **Download Backup as JSON:** saves the exported JSON to device/browser storage.

The export includes a format version, timestamp, workspace email, theme/group details, users, categories, projects, lists, tasks, calendar summary data, and task comments. Current code exports version 2; validation accepts versions 1 and 2. A backup file contains private workspace information, so keep it in a controlled location.

Restore replaces the current in-memory AppState collections with validated records from the backup. It is not a merge operation. Make a fresh backup first if you may need to return to the current state.

## What a backup contains in each mode

- **Fastify-backed workspace:** backs up the records currently loaded in the Flutter AppState. Confirm the backend and client have synced before exporting.
- **Apps Script approval-only session:** Apps Script handles Google identity and approval, not task/project/list sync. The current Flutter implementation initializes those collections empty in this mode, so this backup will not contain the shared workspace records.
- **Local/demo mode:** exports the local state currently loaded in the app. Demo content is not a server copy.

The Flutter UI/service shown in this repository performs user-side backups. Do not assume it schedules automatic backups or creates an encrypted full-server snapshot.

## Google Drive requirements

The Drive service uses Google Drive API v3 and the `drive.file` OAuth scope. Enable the Drive API in the Google Cloud project and configure OAuth for the target platform. The Drive integration is separate from the Apps Script `/exec` URL. See [SETUP-GOOGLE-DRIVE.md](SETUP-GOOGLE-DRIVE.md).

## Server/group backups

Some server deployment documentation describes scheduled encrypted database/file backups. That is a separate backend capability and does not run through the Flutter Drive backup screen. Follow those instructions only if the matching server features and deployment are present and configured. For new-NAS or production recovery procedures, use the server operator documentation and verify the actual server version before restoring.
