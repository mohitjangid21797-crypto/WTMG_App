# WTMG Flutter App Guide

This is the main reference for the Flutter application in `lib/`. It covers what the app contains, its service modes, Google approval setup, Android builds, backup and restore, and current limitations.

## 1. Product overview

WTMG is a research-workspace and task-management app. Its UI is built with Flutter and adapts between phone and wider layouts.

### Workspace areas

- **Dashboard:** workspace overview, progress and workload indicators, schedule preview, time tracker, overdue work, review queue, and recent activity.
- **Teams:** people, profiles, academic rank, and team relationships.
- **Projects:** project details, membership, dates, and progress.
- **Lists:** work and personal lists, categories, and list details.
- **Tasks:** task status and priority, dates, assignments, comments, and review details.
- **Calendar and timeline:** calendar view and project/task time overview.
- **Notifications:** notification inbox and preferences.
- **Reports and search:** workspace reporting and search screens.
- **Settings:** profile/account preferences, backup and restore, and app configuration.
- **Admin:** approvals, roles, categories, audit logs, group details, system status, releases, and group backup screens, subject to the active backend and account permissions.

### Account screens

The sign-in screen offers email/password login and signup when a WTMG server is configured, Google sign-in through Apps Script, password reset, and email verification. New Google signups choose an academic role and remain pending until an approver decides. Pending and rejected accounts do not get dashboard access.

The local demo dashboard is a preview mode only. It is not an authenticated account and does not establish server approval.

## 2. Repository layout

| Folder | Contents |
| --- | --- |
| `lib/app/` | App root, navigation shell, routes, and theme |
| `lib/features/` | Screens grouped by feature (auth, home, tasks, lists, projects, calendar, admin, settings, and more) |
| `lib/data/models/` | User, task, project, list, category, notification, and account models |
| `lib/data/repositories/` | Data access abstractions and demo repositories |
| `lib/data/services/` | Apps Script auth, WTMG API, local backup files, and Google Drive backup services |
| `lib/state/` | App, task, list, user, and notification state |
| `apps-script/` | Apps Script signup approval backend (`Code.gs`) and manifest |
| `server/` | Fastify backend, database access, routes, migrations, and server tests |
| `src/`, `web/` | React/Vite web surface and web resources |
| `config/` | Build-time define files such as the Android release config |

## 3. Runtime and data modes

WTMG has multiple runtime paths. Choose one intentionally; configuring Google approval does not automatically configure shared task/project storage.

### Google Apps Script approval mode

Flutter gets a Google ID token and posts it to the Apps Script `/exec` endpoint. Apps Script validates the token, looks up or creates the signup request, and reports `PENDING`, `APPROVED`, or `REJECTED`. The app only unlocks the dashboard after an approved response.

This path provides identity and signup approval. It is **not** the workspace sync API. In the current Flutter state code, an Apps Script-approved session starts with empty tasks, lists, projects, and notifications. Do not describe this mode as live multi-user task synchronization.

### Fastify server mode

The Flutter `WtmgApiClient` supports a WTMG server URL and authenticated API requests. The repository's Fastify server lives in `server/`; it has auth, admin, and workspace routes and database migrations. Email/password sign-in and server-backed workspace operations require the server to be deployed and configured. See `.env.example` and the server/deployment docs before enabling this path.

### Local and demo modes

Local/demo state can be used to preview the UI or work with locally stored/imported workspace state. Demo mode does not authenticate a real user or grant server permissions. Local state should not be treated as a substitute for a shared server database.

## 4. Google Apps Script approval setup

The complete setup, OAuth client types, Sheet schema, Script Properties, role mapping, approval tests, and resend procedure are documented in [SETUP-APPS-SCRIPT.md](SETUP-APPS-SCRIPT.md). The source project is in `apps-script/`.

### Expected Sheets

- `SignupRequests`: one row per Google identity/signup request, with role, status, assigned approvers, email result, and decision fields.
- `ApprovalTokens`: hashed, expiring, single-use approval/rejection token records.
- `AuditLogs`: backend audit events.

### Approver routing

The Apps Script backend reads `ROLE_APPROVER_MAP_JSON` first for a matching role, then `DEFAULT_APPROVER_EMAIL`, then `OWNER_EMAILS` as a fallback. Therefore, a matching role entry overrides the default list.

To route all roles to both approvers using the default, set:

```text
DEFAULT_APPROVER_EMAIL=anshulyadav.iitr@gmail.com,reaquaflow@gmail.com
DEFAULT_APPROVER_NAME=Anshul Sir and RequaFlow
```

Remove `ROLE_APPROVER_MAP_JSON`, or update every role entry to contain both addresses. Also set `OWNER_EMAILS` or `ADMIN_EMAILS` to include the Google account running an editor resend helper. A helper must pass a real `request_id`, for example:

```javascript
function resendOnePendingRequest() {
  var result = resendPendingRequestAsOwner('req_replace_with_real_request_id');
  Logger.log(JSON.stringify(result, null, 2));
}
```

Selecting `resendPendingRequestAsOwner` directly and clicking Run passes no request ID and will not resend a row.

## 5. Android setup and commands

The Android application ID in Gradle is `com.wtmgapp`. Android Google sign-in needs:

1. An Android OAuth client configured with this application ID and the SHA-1 fingerprint for the signing certificate.
2. A Web application OAuth client ID supplied as `WTMG_GOOGLE_SERVER_CLIENT_ID` so Google Sign-In can return an ID token for Apps Script.
3. The OAuth client IDs allowed by the Apps Script `ALLOWED_GOOGLE_CLIENT_IDS` property.

The current `config/android-release.json` stores the Apps Script URL. The Web client ID is passed separately below. The OAuth client ID is not a client secret; never put OAuth client secrets or private keys in Flutter or this JSON file.

### Install dependencies and run Android release

From the repository root in PowerShell:

```powershell
flutter pub get
flutter run --release --dart-define-from-file=config/android-release.json --dart-define=WTMG_GOOGLE_SERVER_CLIENT_ID=705264781863-rtmb2l4l7eoto2q73t58s7pkm9ss03pr.apps.googleusercontent.com
```

If more than one device is connected, run `flutter devices`, then add `-d <device-id>` after `flutter run` using the ID shown by Flutter. Do not type the literal placeholder `<device-id>`.

### Build an APK

```powershell
flutter build apk --release --dart-define-from-file=config/android-release.json --dart-define=WTMG_GOOGLE_SERVER_CLIENT_ID=705264781863-rtmb2l4l7eoto2q73t58s7pkm9ss03pr.apps.googleusercontent.com
```

Output:

```text
build\app\outputs\flutter-apk\app-release.apk
```

To install from a terminal, Android SDK Platform Tools must be installed and `adb` must be on `PATH`. Otherwise copy the APK to the phone and open it there. `adb` missing from PowerShell does not mean APK compilation failed; check whether the APK exists at the path above.

### Other platforms

- **Web:** requires `WTMG_GOOGLE_CLIENT_ID` set to the Web OAuth client ID and authorized JavaScript origins in Google Cloud.
- **iOS/macOS:** requires the platform OAuth client ID and native URL scheme configuration.
- **Windows/Linux:** current `google_sign_in` integration reports native Google sign-in as unsupported on these desktop platforms. Use a supported platform or a separately configured email/password server flow.

## 6. Google Drive backup and restore

The Flutter app contains a backup screen with:

- JSON backup download to device/browser storage.
- Google Drive upload of a workspace JSON file.
- Listing and restoring a WTMG backup from the signed-in Google Drive account.

Drive access uses the `drive.file` scope and app properties to identify WTMG backup files. Enable the Google Drive API in the OAuth project and ensure the OAuth consent configuration permits the required scope. The Drive account may need to be selected separately from the Google account used for workspace sign-in.

The backup format is JSON version 2 (restore accepts versions 1 and 2). It contains workspace identity/settings, users, categories, projects, lists, tasks, calendar-event summary data, and comments. Restore validates the file and asks for confirmation before replacing the in-memory AppState data from the selected backup. Keep a separate copy of important backup files.

Important scope limits:

- The Flutter screen performs user-side backups; it is not the scheduled encrypted server/group backup described in the NAS deployment docs.
- An Apps Script-approved session currently has empty workspace task/list/project state, so a backup made in that mode will not contain shared workspace records.
- The repository also has server/group-backup documentation; verify that the corresponding server capability is deployed before relying on it.

See [BACKUP-RESTORE.md](BACKUP-RESTORE.md) and [SETUP-GOOGLE-DRIVE.md](SETUP-GOOGLE-DRIVE.md) for the separate server/NAS backup path and its OAuth setup.

## 7. Privacy and production checklist

Before releasing to real users:

- Publish public HTTPS homepage, privacy policy, and terms pages and enter those URLs in Google OAuth branding. Local file paths are not valid public URLs.
- Configure OAuth client IDs and Android signing SHA-1 for the actual build signing key.
- Confirm Apps Script Web App access is intentional and its `GET` health response reports `configured: true`.
- Keep approval decisions server-side; do not let client-supplied role/status/admin fields grant access.
- Configure the intended workspace data backend. Apps Script approval alone does not provide collaborative workspace sync.
- Verify both approver addresses are saved on the request row and check Apps Script execution logs and both mailboxes (including spam) when troubleshooting delivery.
- Keep signing keys, OAuth client secrets, service-account keys, and admin tokens out of Git and app assets.

## 8. Troubleshooting

| Symptom | Check |
| --- | --- |
| “Apps Script endpoint is not configured” | Confirm the exact `/exec` URL is in `config/android-release.json`, then rebuild with `--dart-define-from-file=config/android-release.json`. |
| Android Google client ID missing | Pass `WTMG_GOOGLE_SERVER_CLIENT_ID` with the Web application OAuth client ID. |
| Google audience/client not authorized | Add the same OAuth client ID to Apps Script `ALLOWED_GOOGLE_CLIENT_IDS`; rebuild with it as Android `WTMG_GOOGLE_SERVER_CLIENT_ID`. |
| Approval email sent to only one person | Check the request row's `assigned_approver_emails`; an existing role map entry overrides the default. Update routing and resend that pending row with its request ID. |
| Apps Script resend says completed but row does not change | Check execution logs. The editor helper needs a real request ID and the executing account must be in `OWNER_EMAILS` or `ADMIN_EMAILS`. |
| `adb` not recognized | Build the APK first. Install via phone file manager or add Android SDK `platform-tools` to `PATH`. |
| Apps Script login works but dashboard data is empty | Approval and task synchronization are separate. Configure/use the WTMG API backend for shared workspace records. |
| Google Drive backup fails | Confirm Drive API, `drive.file` authorization, network connectivity, and that Google sign-in completed for the intended Drive account. |

## 9. Related documentation

- [Apps Script setup](SETUP-APPS-SCRIPT.md)
- [User guide](USER-GUIDE.md)
- [Admin guide](ADMIN-GUIDE.md)
- [Backup and restore](BACKUP-RESTORE.md)
- [Google Drive setup](SETUP-GOOGLE-DRIVE.md)
- [Email setup](SETUP-EMAIL.md)
- [Deployment](DEPLOYMENT.md)
- [Releasing](RELEASING.md)
- [Push notifications](SETUP-PUSH.md)
