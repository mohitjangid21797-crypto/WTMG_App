# Releasing updates

WTMG has two kinds of update. Most changes are the first kind.

| Change | What to do | What people see |
|---|---|---|
| **Web code only** (screens, wording, features in `apps/web/src`, anything in `apps/server`) | Rebuild and restart the server on the NAS. | Browsers get it on the next reload. The Android app downloads it in the background and uses it from the next start (or *Restart now* on the banner). No reinstall. |
| **Native code** (anything in `apps/web/android`, new or upgraded Capacitor plugins) | Also build a new APK and publish it. | A notification and an *Install* banner on every phone. |

## Updating the server (every release)

On the NAS, in the project folder:

```bash
# replace the code with the new version (git pull, or copy the folder over, keeping .env, data/, backups/ and secrets/)
docker compose up -d --build
```

The web app is rebuilt inside the image, the server applies any database changes at start-up (a group backup is a good idea first: *Back up now*), and the new web build becomes the live update offered to phones.

Set the version people see by bumping `version` in `apps/web/package.json` and passing it to the build: `docker compose build --build-arg APP_VERSION=1.1.0`.

## When the web code needs a new APK

The web build declares the oldest APK it works with (`MIN_NATIVE_LEVEL` in `packages/shared/src/constants.ts`, compared with the APK's version code). When new web code relies on new native code:

1. Raise `wtmgVersionCode` (and `wtmgVersionName`) in `apps/web/android/gradle.properties`, e.g. code 2, name 1.1.0.
2. Set `MIN_NATIVE_LEVEL` to that same version code.
3. Build and publish the APK (below), then update the server.

Phones with the old APK keep the old web build until they install the new APK, so nothing breaks in between.

## Building the APK

Needs Node.js 22 + pnpm, JDK 21 and the Android SDK (platform 35, build-tools 35); Android Studio installs the last two.

```bash
pnpm install
pnpm --filter @wtmg/web build          # web build
cd apps/web && npx cap sync android    # copy it into the Android project
cd android && ./gradlew assembleRelease   # Windows: gradlew.bat assembleRelease
# → app/build/outputs/apk/release/app-release.apk
```

If `./gradlew` answers *permission denied* on Linux or macOS, the file lost its executable flag while the folder was copied through a Windows share: run `chmod +x gradlew` once.

The release build is signed with `apps/web/android/keystore/wtmg-release.jks` using `keystore.properties`.

> **Keep `keystore/wtmg-release.jks` and `keystore.properties` safe, private and backed up.** Android only installs an update over the existing app if it is signed with the same key. If the key is lost, every phone has to uninstall WTMG and install the new one from scratch (data is safe on the server, but everyone has to sign in again).

## Publishing the APK

Admin › App releases (developer): version name, version code (must match `wtmgVersionCode`), what's new, optionally *Required update*, and the APK file. Or on the NAS, copy the APK into `data/app/` (which the container sees as `/data`) and run:

```bash
docker compose exec -u wtmg wtmg node cli.js release:publish /data/WTMG-1.1.0.apk --name=1.1.0 --code=2 --notes="Faster sync"
```

`https://<address>/download/android` always serves the newest published version.

## Android developer verification (2027)

From 2027 Android requires apps installed outside the Play Store to come from a verified developer on certified phones. Before then, ReAquaFlow should register in the Android Developer Console and register the package `com.reaquaflow.wtmg` with the signing key above. Nothing in the app needs to change.
