# Phone notifications (Firebase)

Android phones receive WTMG notifications through Firebase Cloud Messaging, Google's free push service. They arrive as ordinary notifications in the notification panel on a channel called **Task updates**, with no sound, no vibration and no pop-up. Browsers (Chrome, Edge, Firefox on computers) use Web Push and need no set-up.

The group's own Firebase project is configured on the NAS. The Android app picks up the settings from the server, so **no new APK is needed**.

## 1. Create the Firebase project (once, about 10 minutes)

1. Go to <https://console.firebase.google.com> signed in as `reaquaflow@gmail.com` (or the group's Google account) and **Add project**. Name it `WTMG`. Google Analytics isn't needed.
2. In the project, **Add app › Android**:
   - Android package name: `com.reaquaflow.wtmg` (exactly this)
   - App nickname: `WTMG`
   - Skip the SHA-1 and the SDK steps.
3. Download **google-services.json** when offered (also available later under Project settings › General › Your apps).
4. **Project settings › Service accounts › Generate new private key**. This downloads a JSON key file. Rename it `firebase-service-account.json`. Treat it like a password.

## 2. Put both files on the NAS

```
WTMG App/
  secrets/
    google-services.json
    firebase-service-account.json
```

In `.env`:

```
FIREBASE_SERVICE_ACCOUNT_FILE=/secrets/firebase-service-account.json
FIREBASE_CLIENT_CONFIG_FILE=/secrets/google-services.json
```

Apply with `docker compose up -d`. The start-up log and Admin › System should say **Android notifications: Ready**.

## 3. Turn notifications on, on each phone

In the app: **Settings › Notifications › Turn on notifications**, allow notifications when Android asks, then **Send a test**. A silent notification should appear in the panel within a few seconds.

## What people can adjust

In WTMG (Settings › Notifications): quiet hours (default 10 pm to 7 am; notifications wait until the morning), a daily summary time, hiding task names on the lock screen, and which kinds of events notify them by phone or email. The Group Head gets routine updates (comments, progress, new files, deadline changes) in the daily summary instead of the phone by default; he can change that.

In Android (long-press a WTMG notification): the **Task updates** channel can be made silent-and-minimised, or turned off.

## Notes

- `google-services.json` holds public identifiers (project, app id, API key restricted to Firebase). The service-account file is secret: never share it or put it in the app.
- Firebase has no cost at this scale.
- If someone uninstalls the app, the server notices the next time it sends and stops using that phone.
