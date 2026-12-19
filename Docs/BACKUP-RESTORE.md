# Backup and restore

WTMG keeps three layers of copies:

1. **Every device** holds a copy of the work its user may see, so a phone or laptop keeps working when the NAS is unreachable.
2. **Group backups**: every night the NAS saves the whole database and all uploaded files into one file, optionally copied to Google Drive.
3. **Personal backups**: each member can keep their own backup file on their phone, computer or Google Drive.

## Group backups

- **When:** daily at `BACKUP_TIME` (default 02:30 India time). If the NAS was off at that time, the backup runs when it starts. Owners can also press *Back up now* in Admin › Group backups, or run `node cli.js backup:run`.
- **Where:** `./backups` next to `docker-compose.yml`, named `WTMG-backup-YYYYMMDD-HHMM.wtmgbak`. Files older than `BACKUP_KEEP_DAYS` (default 30) are deleted.
- **Encrypted** with `BACKUP_PASSPHRASE` (AES-256). Keep the passphrase somewhere safe outside the NAS; a backup can't be opened without it.
- **Off the NAS:** connect a Google Drive account in Admin › Group backups, and/or include the `backups` folder in the NAS's own backup (Synology Hyper Backup, USB disk, etc.). A copy that lives only on the NAS doesn't protect against the NAS failing.

### Restoring a group backup

Restoring replaces **everything** (accounts, lists, tasks, files) with the contents of the backup. A safety backup of the current state is made first, so a restore can itself be undone.

From the app: Admin › Group backups › *Restore* next to a file, enter your password and type RESTORE. To restore a file from elsewhere (Drive, another disk), first *Upload a backup file*.

From the command line (for example on a new NAS):

```bash
docker compose exec -u wtmg wtmg node cli.js backup:list
docker compose exec -u wtmg wtmg node cli.js backup:restore WTMG-backup-20270115-0230.wtmgbak --yes
```

Add `--passphrase=...` if the file was encrypted with a different passphrase from the current `BACKUP_PASSPHRASE`.

After a restore every phone and computer notices that the data changed and reloads its copy. People may need to sign in again if their session is newer than the backup.

### Newer versions of WTMG

A backup made by an older version restores into a newer one: after loading the backup, the server applies every database change made since, automatically. A backup made by a *newer* version is refused by an older server with a clear message (update the server first).

### Moving to a new NAS

1. Install WTMG on the new NAS ([DEPLOYMENT.md](DEPLOYMENT.md)) with the same `BACKUP_PASSPHRASE` (or pass it with `--passphrase`).
2. Copy the newest `.wtmgbak` into its `backups` folder.
3. `node cli.js backup:restore <file> --yes`.
4. Point `PUBLIC_URL` and Tailscale Funnel at the new NAS. Phones keep working if the address stays the same; otherwise each person changes the server address on the sign-in screen.

## Personal backups

Settings › Backup and restore, for each member:

- **Back up now:** downloads (computer) or saves in the app and opens the share sheet (phone) so the file can go to Files, Drive, email, etc.
- **Automatic:** daily or weekly, to *this device* (the phone keeps the last 8 inside the app; browsers show a reminder to download) and/or *Google Drive* (the last 10 in a *WTMG Backups* folder).
- **Restore from a file:** brings back lists, tasks, subtasks, comments you wrote, files, links and settings that are missing. Anything that changed since the backup stays as it is now. A personal backup only restores into the account that made it; parts that point at other people's work are ignored.

The file (`WTMG-personal-<name>-<date>.wtmg`) is a ZIP with a format version. Every future change to the format comes with an upgrade step, so old personal backups keep restoring in new versions.
