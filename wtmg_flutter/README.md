# WTMG Flutter Frontend (`wtmg_flutter`)

Frontend-first Material 3 Flutter application for **WTMG**, a work and task management app designed for an academic water-resources research group.

## Scope & Demo Boundaries

- **Frontend-only demo**: All users, roles, lists, projects, tasks, comments, attachments, and notifications run on local in-memory demo data.
- **No backend / network calls**: Authentication screens, server address settings, backups, CSV export preview, push notifications, and role-based Admin views are visual demonstrations only.
- **Simulated permissions**: Academic rank (Professor / Group Head through Intern) and Admin roles (Owner, Developer, Category admin) are modeled separately and enforced client-side only for previewing visibility rules. Real authorization must be enforced on the server.
- **Future integration boundaries**: See `lib/data/repositories/` for repository interfaces and `TODO` markers prepared for future REST/WebSocket/SQLite/FCM integration.

## Opening and Running in VS Code

1. Open the `wtmg_flutter/` folder in VS Code (with the Flutter & Dart extensions installed).
2. Run `flutter pub get` in the integrated terminal.
3. Select an Android emulator, connected Android device, or desktop/Chrome target.
4. Run `flutter run` (or press **F5**).
5. Note: If platform folders (`android/`, `ios/`) are needed inside `wtmg_flutter/`, run `flutter create .` inside `wtmg_flutter/` without overwriting `lib/` or `pubspec.yaml`.
