# Google Drive backups (optional)

With this set up:

- each member can connect their own Google Drive and have their personal backup file saved there daily or weekly, and
- owners can connect one Google account that receives a copy of every nightly group backup.

WTMG asks Google only for the `drive.file` permission: it can see and change **only the files it creates itself** (in a folder called *WTMG Backups* or *WTMG Group Backups*), never anything else in anyone's Drive.

## 1. Create the Google sign-in client (once)

Use the same Google Cloud project as Firebase (it already exists if you set up phone notifications), or create one at <https://console.cloud.google.com>.

1. **APIs & Services › Library**: enable **Google Drive API**.
2. **APIs & Services › OAuth consent screen**:
   - User type: **External**.
   - App name `WTMG`, support email `reaquaflow@gmail.com`, developer contact `reaquaflow@gmail.com`.
   - Scopes: add `.../auth/drive.file` (plus `openid` and `email`).
   - **Publish** the app (Production). The `drive.file` scope doesn't need Google's full verification; people may see a short “Google hasn't verified this app” notice until it's reviewed, which they can continue past.
3. **APIs & Services › Credentials › Create credentials › OAuth client ID**:
   - Application type: **Web application**, name `WTMG NAS`.
   - Authorized redirect URI: `https://<your PUBLIC_URL>/api/integrations/google/callback`, for example `https://wtmg-nas.tail1234.ts.net/api/integrations/google/callback`.
4. Copy the client ID and client secret.

## 2. Put them in `.env`

```
GOOGLE_CLIENT_ID=1234567890-abc.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=GOCSPX-...
```

`docker compose up -d` to apply.

## 3. Connect

- **Members:** Settings › Backup and restore › **Connect Google Drive**, then choose *Every day* or *Every week* and tick *Google Drive*.
- **Group backups:** Admin › Group backups › **Connect a Google Drive account** (an owner or the developer, ideally with the group's shared Google account).

Personal backups keep the 10 newest files in Drive; group backups keep as many days as `BACKUP_KEEP_DAYS`. Disconnecting removes WTMG's access in Google too.
