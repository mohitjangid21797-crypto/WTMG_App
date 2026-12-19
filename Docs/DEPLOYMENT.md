# Running WTMG on the NAS

WTMG runs as two containers on the group's NAS: the app and its PostgreSQL database. Tailscale makes it reachable from outside the institute network. Everything stays on the NAS; nothing is hosted elsewhere.

## What you need

- A NAS (or any Linux machine) that runs Docker with Docker Compose: Synology Container Manager, QNAP Container Station, TrueNAS apps, Unraid, or plain Docker.
- About 1 GB of free memory and 2 GB of disk for the app, plus room for uploaded files and backups.
- Tailscale running on the NAS (already the case for the group's NAS).
- This project folder.

## 1. Copy the project to the NAS

Put the whole `WTMG App` folder somewhere Docker can read, for example `/volume1/docker/wtmg` on Synology. The rest of this guide runs commands from that folder (over SSH, or the NAS's terminal).

If uploading a folder is awkward, upload the single file `WTMG-source-1.0.0.tar.gz` instead. It holds the same project without the Android signing key and the APK, which the server doesn't need. Unpack it on the NAS:

```bash
mkdir -p /volume1/docker/wtmg
tar -xzf WTMG-source-1.0.0.tar.gz -C /volume1/docker/wtmg
cd /volume1/docker/wtmg
```

## 2. Fill in the settings

```bash
cp .env.example .env
```

Open `.env` and set at least:

| Setting | What to put |
|---|---|
| `PUBLIC_URL` | The address people will open, for example `https://wtmg-nas.tail1234.ts.net` (step 5 tells you the exact one). Use `http://<nas-ip>:8080` for a first test on the LAN. |
| `SECRET_KEY` | A long random string. Run `openssl rand -base64 48` and paste the result. |
| `DB_PASSWORD` | Another random string, for the database. |
| `BACKUP_PASSPHRASE` | A passphrase that encrypts the nightly backups. **Write it down somewhere safe**: an encrypted backup can't be restored without it. |
| Email (`SMTP_*`) | See [SETUP-EMAIL.md](SETUP-EMAIL.md). Until then, `EMAIL_MODE=log` keeps the app usable (sign-up links appear in Admin › System). |

`BOOTSTRAP_OWNERS` and `BOOTSTRAP_DEVELOPERS` are already set to Dr. Anshul Yadav and ReAquaFlow (owners) and Yaswanth Aragonda (developer). Those addresses get their admin role as soon as they sign up and confirm their email.

## 3. Start it

```bash
docker compose up -d --build
docker compose logs -f wtmg
```

The first build takes a few minutes. When the log shows `WTMG server … listening`, open `http://<nas-ip>:8080` from a computer on the same network. The start-up lines also say whether email, phone notifications and backup encryption are set up.

## 4. First sign-ins

1. Dr. Anshul Yadav creates his account with `anshulyadav.iitr@gmail.com` (choose *Professor / Group Head*), confirms the email, and is an owner straight away.
2. Yaswanth signs up with `yashwanthreddy1212@gmail.com` and becomes the developer. He opens **Admin › Categories** and either adds the 15 suggested categories with one click or creates the group's own.
3. ReAquaFlow signs up with `reaquaflow@gmail.com` as *Other member* and is an owner. Owner rights manage the app (approvals, roles, backups, settings); they never reveal anyone's lists. Only rank in the group does that, and *Other member* is the lowest.
4. Members sign up themselves. The 26 IIT Roorkee addresses listed on the group website are pre-approved at their listed role, so they are in as soon as they confirm their email. Nobody is emailed or invited automatically. Anyone else (personal Gmail, new students) waits for an owner's approval in **Admin › Approvals**.

## 5. Reach it from anywhere with Tailscale Funnel

Tailscale Funnel gives the NAS a public HTTPS address such as `https://wtmg-nas.tail1234.ts.net`, with a real certificate, without opening ports on the institute's network. Phones then work on mobile data without installing Tailscale.

1. In the Tailscale admin console:
   - **DNS** › enable **MagicDNS** and **HTTPS Certificates**.
   - **Access controls**: allow Funnel for the NAS. Add this to the policy file (or use the *Funnel* toggle the console offers):
     ```json
     "nodeAttrs": [{ "target": ["autogroup:member"], "attr": ["funnel"] }]
     ```
2. On the NAS:
   ```bash
   sudo tailscale funnel --bg 8080
   sudo tailscale funnel status
   ```
   The status shows the public address. (Synology: run it over SSH with the Tailscale package's CLI.)
3. Put that address in `PUBLIC_URL` in `.env`, then `docker compose up -d` to apply it.

Funnel only serves HTTPS on ports 443, 8443 and 10000; the command above publishes the app on 443.

**More private alternative:** `sudo tailscale serve --bg 8080` instead of `funnel` keeps WTMG reachable only from devices signed in to the group's tailnet. Every phone and laptop then needs the Tailscale app. With Funnel, the WTMG sign-in is what protects the data, and files are only ever served through short-lived signed links.

## 6. Install the Android app

1. In **Admin › App releases** (developer), publish `WTMG-1.0.0.apk` from this folder with version name `1.0.0` and version code `1`.
2. Share `https://<your-address>/download/android` with the group (or a QR code of it).
3. On the phone: open the link, allow the browser to install apps when Android asks, install, open WTMG, enter the server address, sign in.

Phone notifications need Firebase: see [SETUP-PUSH.md](SETUP-PUSH.md). No new APK is needed for that.

## 7. Keep it healthy

- **Backups** run every night at `BACKUP_TIME` into `./backups`. Copy that folder off the NAS too (Synology Hyper Backup, an external disk, or Google Drive, see [BACKUP-RESTORE.md](BACKUP-RESTORE.md)).
- **Status**: Admin › System shows email, notification and backup status, and the last backup.
- **Updates**: replace the code with the new version, then `docker compose up -d --build`. See [RELEASING.md](RELEASING.md).
- **Logs**: `docker compose logs --since 1h wtmg`.

## Admin commands

Run them inside the app container as the app user:

```bash
docker compose exec -u wtmg wtmg node cli.js help
docker compose exec -u wtmg wtmg node cli.js user:list
docker compose exec -u wtmg wtmg node cli.js user:verify someone@iitr.ac.in      # confirm an email by hand
docker compose exec -u wtmg wtmg node cli.js user:reset-link someone@iitr.ac.in  # one-hour password reset link
docker compose exec -u wtmg wtmg node cli.js backup:run
docker compose exec -u wtmg wtmg node cli.js status
```

## Troubleshooting

| Problem | What to check |
|---|---|
| The page doesn't open | `docker compose ps` (both containers `healthy`?), then `docker compose logs wtmg`. |
| Confirmation emails don't arrive | Admin › System › *Send me a test email*. Check `SMTP_PASS` is a Gmail App Password. Meanwhile owners can confirm people in Admin › Approvals. |
| Phones get no notifications | Admin › System must show *Android notifications: Ready*. Then on the phone: Settings › Notifications › *Turn on notifications*, and *Send a test*. |
| “Can't reach WTMG” in the app | The phone needs internet, and `PUBLIC_URL` must be the Funnel address the app was set up with. |
| Links in emails point to the wrong place | `PUBLIC_URL` in `.env` must be the address people use. |
