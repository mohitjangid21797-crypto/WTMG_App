# How WTMG works

```
 Android app (Capacitor)      Browser (PWA)
        │  local copy (IndexedDB) + queue of changes
        │  HTTPS: /api/sync/push, /api/sync/pull      WebSocket /api/ws ("poke")
        ▼
 Tailscale Funnel (HTTPS) ──► WTMG server (Node.js, Fastify) ──► PostgreSQL 16
                                   │  files: /data/files       backups: /backups
                                   ├─ Firebase (Android push), Web Push, SMTP (Gmail)
                                   └─ Google Drive (optional backup copies)
```

## Code

- `packages/shared`: permission rules (`policy.ts`), constants, recurrence rules. The server uses the rules to decide; the app uses the same rules only to hide buttons.
- `apps/server`: Fastify API. `sync/` (pull, push, per-entity handlers), `auth/`, `notify/` (in-app, push, email), `jobs.ts` (reminders, overdue scan, digest, backups), `backup/`, `updates.ts`, `admin.ts`, `cli.ts`. Database schema in `src/db/schema.ts`, migrations in `drizzle/`.
- `apps/web`: React app. `lib/db.ts` (device copy, Dexie), `lib/sync.ts` (sync engine), `lib/mutate.ts` (local-first changes), `lib/world.tsx` (live view of the data), `pages/`, `components/`. `android/` is the Capacitor project with a small native plugin (`WtmgPlugin.java`) and the silent notification channel (`WtmgApplication.java`).

## Sync

Every change is made on the device first and queued. The queue is sent to `/api/sync/push`, where each change is checked against the permission rules and applied in order. The server answers each one with its own copy of the record:

- **Applied**: the device keeps the server's copy.
- **Conflict**: someone else changed the same field since this device last saw it. Changes to different fields are merged; for the same field the first change stays and the person is shown both versions to choose.
- **Rejected**: not allowed (or no longer exists). The device drops its change and, if the person may see the record, takes the server's copy.

Retries are safe: each change has an id and is applied once.

`/api/sync/pull?since=<cursor>` returns everything the person may see that changed after the cursor, plus ids deleted since. Every write takes the next number from one sequence, under a single writer lock, so a pull never misses a change. When what someone may see changes (they're added to a task, a list switches between work and personal, a role changes), their *epoch* changes and the device fetches a fresh full copy. After any change the server sends a tiny “poke” over the WebSocket and devices pull within a second; no data travels over the socket.

## Permissions

Levels: none < view < comment < edit < manage. A person's level on a list is the highest of: owner (manage), explicit share, project role, and *read and comment* on work lists of people ranked below them (or group-visible lists). A task inherits its list's level, raised by the person's role on the task (assignee and collaborator: edit; reviewer and watcher: comment), and people on a parent task get up to edit on its subtasks. Restricted tasks drop to none for everyone except managers, people on the task and seniors of a work list's owner. Every pull and every change is filtered by these rules on the server; the device only ever receives what its user may see.

## Notifications

Server events create in-app notifications (which sync like everything else). Each is marked for push and/or email according to the person's settings; quiet hours delay the push. A dispatcher sends pushes through Firebase on the silent Android channel `wtmg_updates` and through Web Push with `silent: true`, and queues emails in an outbox that retries for two days. A scheduler checks every minute for deadlines (day before, morning of, an hour before timed deadlines), personal reminders, overdue work (every 15 minutes; also warns people whose tasks wait on it), daily summaries and the nightly backup.

## Security

- Passwords hashed with scrypt; sessions are random tokens stored hashed. Browser sessions are HTTP-only cookies that also require a custom header on every change (stops cross-site requests); the Android app uses a bearer token.
- Rate limits on sign-in, sign-up, password reset and backup restore.
- Files are never public: the app asks for a link that expires in 10 minutes, after checking access. Downloads are sent with strict content-security and no-sniff headers.
- Group backups are AES-256-GCM encrypted. Stored Google tokens are encrypted with `SECRET_KEY`.
- Admin roles grant no extra visibility into anyone's lists.

## Backups and updates

Group backup: `pg_dump` + uploaded files + a manifest, in one tar.gz, encrypted. Restore: safety backup, maintenance mode (API answers 503), `pg_restore`, then the migrations of the running version bring an older backup up to date; the sync sequence moves forward and every device refreshes.

Updates: the server zips its web build and offers it in `/api/app/manifest`. The Android app downloads it, checks its SHA-256, unpacks it into app storage and switches the WebView to it; a build that needs a newer APK waits for that APK, which the app downloads from `/updates/android/` and hands to Android's installer.
