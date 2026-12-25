# WTMG Workspace

WTMG is a Flutter workspace app for research teams. It organizes people, projects, lists, tasks, schedules, notifications, reports, and backups. This repository also contains a React/Vite web client, a Fastify API server, and a Google Apps Script signup-approval service.

## Start here

- **Current Flutter app, setup, features, and known limits:** [Docs/FLUTTER-APP-GUIDE.md](Docs/FLUTTER-APP-GUIDE.md)
- **Repository architecture:** [Docs/ARCHITECTURE.md](Docs/ARCHITECTURE.md)
- **Google sign-in and Apps Script approval setup:** [Docs/SETUP-APPS-SCRIPT.md](Docs/SETUP-APPS-SCRIPT.md)
- **How members use WTMG:** [Docs/USER-GUIDE.md](Docs/USER-GUIDE.md)
- **Backup and restore:** [Docs/BACKUP-RESTORE.md](Docs/BACKUP-RESTORE.md)
- **Google Drive OAuth setup:** [Docs/SETUP-GOOGLE-DRIVE.md](Docs/SETUP-GOOGLE-DRIVE.md)
- **Fastify server email setup:** [Docs/SETUP-EMAIL.md](Docs/SETUP-EMAIL.md)
- **Server admin tasks:** [Docs/ADMIN-GUIDE.md](Docs/ADMIN-GUIDE.md)
- **Fastify/NAS server deployment and releases:** [Docs/DEPLOYMENT.md](Docs/DEPLOYMENT.md), [Docs/RELEASING.md](Docs/RELEASING.md)

## Flutter quick start

Requirements: Flutter (Dart SDK constraint is in `pubspec.yaml`), Android SDK for Android builds, and a connected device or emulator.

```powershell
flutter pub get
flutter run
```

To run Android with the configured Apps Script approval service, the repository includes its endpoint in `config/android-release.json`. Supply the Web OAuth client ID as the Android server client ID:

```powershell
flutter run --release --dart-define-from-file=config/android-release.json --dart-define=WTMG_GOOGLE_SERVER_CLIENT_ID=705264781863-rtmb2l4l7eoto2q73t58s7pkm9ss03pr.apps.googleusercontent.com
```

See the Flutter guide for debug, release APK, device, OAuth, and troubleshooting instructions.

## Repository map

| Path | Purpose |
| --- | --- |
| `lib/` | Flutter application, UI, state, models, repositories, and services |
| `apps-script/` | Google Apps Script web app and manifest for Google signup approvals |
| `server/` | Fastify API, PostgreSQL access, account approval and workspace routes |
| `src/`, `web/` | React/Vite web application and web assets |
| `config/` | Build-time configuration files; do not put OAuth client secrets here |
| `Docs/` | Setup, user, admin, backup, deployment, and release documentation |

## Data and sign-in modes

WTMG has more than one service path. Google Apps Script handles Google identity checks and pending signup approvals. The Fastify server provides email/password accounts and workspace API/sync routes. Local/demo state is available for preview. These modes are not interchangeable: Apps Script approval by itself does not synchronize team tasks, projects, or lists between users.

Read [the Flutter app guide](Docs/FLUTTER-APP-GUIDE.md) before choosing a deployment path. Do not publish a production app until the intended data backend, Google OAuth settings, and public privacy/terms pages are configured.
