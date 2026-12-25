# Google Drive backup setup for Flutter

The Flutter backup screen uses `GoogleDriveBackupService` to access Google Drive API v3. It requests the `drive.file` scope and works with WTMG backup files created by the app. This is different from a server-side Drive integration that uploads scheduled group backups.

## 1. Enable Drive API

In the Google Cloud project used by the app, open **APIs & Services → Library**, find **Google Drive API**, and enable it.

## 2. Configure OAuth for the platform

The user must be able to sign in with Google on the platform where WTMG runs. Configure the corresponding OAuth client and package/bundle/origin details as described in [SETUP-APPS-SCRIPT.md](SETUP-APPS-SCRIPT.md). Add the `drive.file` scope to the OAuth consent configuration if the project requires scopes to be declared there.

The Drive backup service requests:

```text
https://www.googleapis.com/auth/drive.file
```

This scope is intended for files created or opened by the app. The Apps Script endpoint URL does not configure Drive OAuth. The Android `WTMG_GOOGLE_SERVER_CLIENT_ID` define configures the Apps Script Google ID-token audience; confirm Drive sign-in separately on the target platform.

## 3. Use backup and restore

In WTMG, open **Settings → Backup and restore**:

1. Tap **Backup to Google Drive** and complete Google sign-in/consent if prompted.
2. For recovery, tap **Restore from Google Drive**.
3. Select a listed WTMG backup and review the file details/confirmation prompt.
4. Confirm restore only when you intend to replace the current in-memory workspace state.

You can also use **Download Backup as JSON** for a local copy. Keep a copy outside the app and confirm that it is readable before relying on it.

## Troubleshooting

- **Google sign-in cancelled:** retry and complete the account chooser/consent flow.
- **Drive upload/list/download error:** confirm Drive API is enabled, the selected account has access, the platform OAuth setup is correct, and the device is online.
- **No files listed:** the service lists WTMG-tagged backup files created through this integration for the selected Drive account; it does not browse all Drive files.
- **Unsupported/corrupt backup:** use a valid WTMG JSON export. Current code accepts versions 1 and 2.

The client backup feature is not the same as scheduled full-server backups. See [BACKUP-RESTORE.md](BACKUP-RESTORE.md) for the scope and data limitations.
