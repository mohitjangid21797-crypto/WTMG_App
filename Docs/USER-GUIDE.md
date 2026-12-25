# Using WTMG

This guide describes the Flutter app. Available data and actions depend on whether the app is connected to the Fastify workspace server, using local/demo state, or using Apps Script only for Google signup approval. See [the full Flutter app guide](FLUTTER-APP-GUIDE.md) for setup and those differences.

## Sign in or request access

1. Open WTMG and choose **Login** or **Sign Up**.
2. For a Google signup, choose your academic role before tapping **Continue with Google**.
3. A new request stays **Pending Approval** until an authorized approver confirms it. Google sign-in verifies identity; it does not approve a workspace account.
4. Use **Check Approval Status** on the pending screen after the approver decides. A rejected request remains blocked.

Email/password login and signup require a configured WTMG server. Google sign-in through Apps Script requires the Apps Script endpoint and the platform OAuth client values at build time.

## Navigate the workspace

The app provides Dashboard, Teams, All Projects, Schedule, My Tasks, Lists, and Reports navigation. On narrower screens, some destinations may be placed in compact navigation or menus.

- Use **Dashboard** for current workload and activity summaries.
- Use **Teams** and **All Projects** to view people and project work.
- Use **Schedule** for calendar items and timeline views.
- Use **My Tasks** to review work by assignment/status and open task details.
- Use **Lists** to organize work and personal tasks.
- Use **Reports** and search for broader workspace views.

The available records are determined by the connected data backend. An Apps Script-approved account by itself does not populate shared task/project/list data.

## Back up or restore workspace JSON

Open **Settings → Backup and restore**. You can download a JSON backup, upload one to Google Drive, or choose an available WTMG backup in Drive to restore. Inspect the confirmation screen before restoring because the selected backup replaces the current in-memory workspace state.

For contents, Drive scope, version compatibility, and data-mode limits, see [BACKUP-RESTORE.md](BACKUP-RESTORE.md) and [FLUTTER-APP-GUIDE.md](FLUTTER-APP-GUIDE.md).

## Demo mode

Demo mode is for local preview. It does not authenticate an account, prove email ownership, or grant administrator privileges. Do not use demo data as the only copy of real workspace data.
