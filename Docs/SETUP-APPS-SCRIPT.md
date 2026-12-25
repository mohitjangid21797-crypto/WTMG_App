# Free-Tier Admin-Approved Signup Setup (Google OAuth + Apps Script + Google Sheets)

This guide covers configuring and testing WTMG's zero-cost, admin-approved Google Sign-In flow without Firebase, paid email providers, or a dedicated backend server.

- **Flutter app** — obtains a Google OAuth ID token via `google_sign_in` (`^6.2.2`) and submits it to Apps Script (`lib/data/services/apps_script_auth_service.dart`).
- **Google Apps Script** — HTTPS `/exec` web app (`apps-script/Code.gs`) that verifies the ID token with Google, manages single-use hashed approval tokens, and sends email via `MailApp`.
- **Google Sheets** — stores `SignupRequests`, hashed `ApprovalTokens`, and `AuditLogs`.

> **Important:** Google Sign-In verifies identity only. Every new account starts as `PENDING` until an authorized approver confirms the decision via an explicit `POST` action. Never put OAuth client secrets, private keys, admin tokens, or your private Apps Script URL in Flutter source code, public assets, logs, or the Sheet.

---

## 1. Google Cloud OAuth Client IDs (By Platform)

In [Google Cloud Console](https://console.cloud.google.com/) > **APIs & Services > Credentials > Create Credentials > OAuth client ID**, create the client IDs for each platform you support and add **all** of them (comma-separated) to Apps Script Script Property `ALLOWED_GOOGLE_CLIENT_IDS`.

| Platform | OAuth Client Type in Google Cloud | Extra Native File Setup | `--dart-define` Flag(s) |
| --- | --- | --- | --- |
| **Android** | **Android** (`applicationId`: `com.wtmgapp` + release/debug SHA-1 as applicable) **AND** **Web application** | `android/app/src/main/AndroidManifest.xml` already includes `android.permission.INTERNET` | `WTMG_APPS_SCRIPT_URL` + `WTMG_GOOGLE_SERVER_CLIENT_ID` (**Web Client ID**) |
| **iOS** | **iOS** (Bundle ID matching `PRODUCT_BUNDLE_IDENTIFIER`) | Add reversed client ID URL scheme (`CFBundleURLTypes`) + optional `GIDClientID` in `ios/Runner/Info.plist` | `WTMG_APPS_SCRIPT_URL` + `WTMG_GOOGLE_CLIENT_ID` (**iOS Client ID**) *(optional: `WTMG_GOOGLE_SERVER_CLIENT_ID`)* |
| **macOS** | **iOS** / macOS-compatible OAuth Client ID per `google_sign_in` docs | Add reversed client ID URL scheme (`CFBundleURLTypes`) in `macos/Runner/Info.plist` | `WTMG_APPS_SCRIPT_URL` + `WTMG_GOOGLE_CLIENT_ID` (**macOS Client ID**) *(optional: `WTMG_GOOGLE_SERVER_CLIENT_ID`)* |
| **Web** | **Web application** (add Authorized JavaScript origins, e.g. `http://localhost:3000`, `https://your-domain.edu`) | No hardcoded client ID required in `web/index.html` when passing `--dart-define=WTMG_GOOGLE_CLIENT_ID=...` | `WTMG_APPS_SCRIPT_URL` + `WTMG_GOOGLE_CLIENT_ID` (**Web Client ID**) |
| **Windows / Linux** | **Not supported** by `google_sign_in ^6.2.2` | None — app returns an explicit unsupported-platform message | Use Android, iOS, macOS, or Web (or email/password login) |

### Android SHA-1 Command (for debug builds)
```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```
Copy the **SHA1** value into your Android OAuth client in Google Cloud Console. Use your release / Play App Signing SHA-1 when publishing.

### iOS / macOS `Info.plist` URL Scheme Snippet
Replace `<REVERSED_CLIENT_ID>` with the reversed form of your iOS/macOS Client ID (for example, `com.googleusercontent.apps.123456-abc` for `123456-abc.apps.googleusercontent.com`):

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleTypeRole</key>
    <string>Editor</string>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>com.googleusercontent.apps.YOUR_REVERSED_CLIENT_ID</string>
    </array>
  </dict>
</array>
```

> **Production OAuth Notice:** Moving an External OAuth consent screen to **In production** may require app branding (name, logo, privacy policy URL, terms URL), authorized domain ownership verification in Google Search Console, and/or Google verification. While in **Testing**, add all test Google accounts under **OAuth consent screen > Test users**.

---

## 2. Apps Script Backend Contract (Matched by Flutter)

Flutter (`lib/data/services/apps_script_auth_service.dart`) communicates with your deployed HTTPS `/exec` endpoint using `POST` with `Content-Type: text/plain; charset=utf-8` (avoids CORS OPTIONS preflight on Web) and follows 301/302/303 echo redirects only on `script.google.com` / `script.googleusercontent.com`.

- **Health check (`GET <WEB_APP_URL>`)**: returns `{ ok: true, service: "wtmg-apps-script-auth", configured: true, ... }`.
- **Submit Google sign-in / signup (`POST` `{ action: "googleAuth", idToken, requestedRole?, mobileNumber?, note? }`)**:
  - Valid `requestedRole` values: `professor`, `postdoc`, `phd`, `mtech`, `projectStudent`, `intern`, `other`.
  - Forbidden client fields (`status`, `approverEmail`, `isAdmin`, etc.) are never sent by Flutter and rejected server-side.
- **Refresh status (`POST` `{ action: "checkStatus", idToken }`)**: checks existing Sheet row without creating a new request.
- **Possible backend responses handled by Flutter**:
  - `ok: true, status: "APPROVED"` — unlocks the dashboard with server-confirmed role (`approvedRole || requestedRole`) and zero client-granted admin roles.
  - `ok: true, status: "PENDING"` — blocks dashboard and opens **Pending Approval** showing `requestId`, role, assigned approver label, and honest email delivery status (`sent`, `not_configured`, `quota_exceeded`, `failed`).
  - `ok: true, status: "REJECTED"` — blocks dashboard and displays the rejection reason (`decisionNote`).
  - `ok: true, status: "UNREGISTERED"` (or `ok: false, code: "ROLE_REQUIRED"`) — prompts the user to select their academic role on the Sign Up tab and submit their first request.
  - Error codes (`CONFIG_ERROR`, `INVALID_ID_TOKEN`, `INVALID_TOKEN_AUDIENCE`, `TOKEN_EXPIRED`, `EMAIL_NOT_VERIFIED`, `IDENTITY_MISMATCH`, `INVALID_MOBILE_NUMBER`, `BUSY`, `SERVER_ERROR`) — shown clearly without unlocking the dashboard.

---

## 3. Exact Script Properties Required in Apps Script

Confirm these are set in **Apps Script > Project Settings > Script Properties**:

| Property | Required | Notes |
| --- | --- | --- |
| `ALLOWED_GOOGLE_CLIENT_IDS` | **Yes** | Comma-separated OAuth Client IDs (Web Client ID, plus iOS/macOS/Android IDs as applicable). |
| `WEB_APP_URL` | **Yes** | Your deployed `https://script.google.com/macros/s/<DEPLOYMENT_ID>/exec` URL. |
| `SPREADSHEET_ID` | Only if standalone | Leave blank if bound to the Google Sheet. |
| `ROLE_APPROVER_MAP_JSON` | Recommended | Role-to-approver email mapping JSON for all 7 roles (see example below). |
| `DEFAULT_APPROVER_NAME` / `DEFAULT_APPROVER_EMAIL` | Recommended | Fallback approver if a role is missing from the map. |
| `OWNER_EMAILS` | **Required for resend** | Comma-separated owner emails allowed to decide any role and resend pending approval requests. |
| `ADMIN_EMAILS` | Optional | Additional comma-separated administrator emails allowed to trigger `resendApprovalRequest`. |
| `APPROVAL_TOKEN_TTL_HOURS` | Optional | Default `72` (clamped `1–168`). |

Example `ROLE_APPROVER_MAP_JSON` (multiple recipients supported per role):
```json
{
  "professor": { "label": "Department Head", "emails": ["head@your-domain.edu"] },
  "postdoc": { "label": "PI Lead", "emails": ["pi@your-domain.edu"] },
  "phd": { "label": "PhD Approvers", "emails": ["anshulyadav.iitr@gmail.com", "reaquaflow@gmail.com"] },
  "mtech": { "label": "M.Tech Coordinator", "emails": ["mtech.coord@your-domain.edu"] },
  "projectStudent": { "label": "Project Supervisor", "emails": ["supervisor@your-domain.edu"] },
  "intern": { "label": "Lab Coordinator", "emails": ["coord@your-domain.edu"] },
  "other": { "label": "Workspace Owner", "emails": ["owner@your-domain.edu"] }
}
```

> Make sure the Web App is deployed with **Execute as: Me** and **Who has access: Anyone**, and verify `GET <WEB_APP_URL>` returns `"configured": true` and `"version": "1.1.0"`.

### 3.1 Admin Procedure: Resend a Pending Approval Request

Use this procedure whenever you update `ROLE_APPROVER_MAP_JSON` or `DEFAULT_APPROVER_EMAIL` (for example, adding `reaquaflow@gmail.com`) and want to resend an existing `PENDING` request without creating a duplicate row.

**Option A — Authenticated HTTPS `POST` (recommended for admin tools):**
1. Ensure your admin email is listed in Script Properties `OWNER_EMAILS` or `ADMIN_EMAILS`.
2. Obtain a valid Google OAuth ID token for that admin account (`aud` must match `ALLOWED_GOOGLE_CLIENT_IDS`).
3. Send a `POST` request to your deployed `/exec` URL (`GET` is read-only and never resends):
   ```bash
   curl -L -X POST "https://script.google.com/macros/s/<DEPLOYMENT_ID>/exec" \
     -H "Content-Type: text/plain; charset=utf-8" \
     -d '{"action":"resendApprovalRequest","requestId":"req_xxxxxxxxxxxxxxxx","idToken":"<ADMIN_GOOGLE_ID_TOKEN>"}'
   ```
   - Never pass recipient or approver emails in the JSON body; the server rejects client-supplied recipient/status fields with `FORBIDDEN_FIELDS`.

**Option B — Directly inside the Apps Script Editor (owner/admin convenience):**
1. Open the Google Sheet > **Extensions > Apps Script**.
2. Confirm your signed-in Google account email is listed in **Project Settings > Script Properties > `OWNER_EMAILS`** (or `ADMIN_EMAILS`).
3. Copy the target `request_id` (e.g., `req_...`) from the `SignupRequests` tab (row must still be `PENDING`).
4. Add a temporary function in the Apps Script editor (replace `<REQUEST_ID>` with the real ID):
   ```javascript
   function resendOnePendingRequest() {
     var result = resendPendingRequestAsOwner('<REQUEST_ID>');
     Logger.log(JSON.stringify(result, null, 2));
   }
   ```
5. Select `resendOnePendingRequest` in the toolbar dropdown and click **Run**. Check the **Execution Log** for `"ok": true`, `"code": "RESENT"`, and the full `assignedApproverEmails` list.
6. Remove the temporary `resendOnePendingRequest` wrapper if desired after running.

**What resend guarantees:**
- Only works for an existing row with `status = PENDING` (`REQUEST_NOT_FOUND` / `NOT_PENDING` otherwise).
- Checks `MailApp` daily quota **before** invalidating older tokens so live links stay valid if quota is exhausted.
- Invalidates all previous unused Approve/Reject tokens (`used_by = superseded_by_resend:<admin>`) before issuing fresh CSPRNG tokens (only SHA-256 hashes are stored).
- Sends one email to **all** currently configured recipients for that role and updates `assigned_approver_emails`, `assigned_approver_label`, `approval_email_status`, `approval_email_error`, and `updated_at` in the existing row.
- If `MailApp.sendEmail` fails, invalidates the newly issued unsent tokens and logs `approval_request_resend_failed` in `AuditLogs`.
- Never writes raw tokens or ID tokens to Sheets or logs.

---

## 4. Exact Flutter Run & Build Commands

The project's deployed Android Apps Script HTTPS `/exec` URL is stored in `config/android-release.json` (`WTMG_APPS_SCRIPT_URL`) so Android release builds receive it consistently via `--dart-define-from-file`. Never commit OAuth client secrets, private keys, or admin tokens to source control.

> **Why not `android/app/build.gradle.kts`?** `lib/data/services/apps_script_auth_service.dart` reads `WTMG_APPS_SCRIPT_URL` at Dart compile time via `String.fromEnvironment('WTMG_APPS_SCRIPT_URL')`, which is evaluated by the Dart compiler (`--dart-define` / `--dart-define-from-file`) rather than Gradle `defaultConfig` / `BuildConfig`. Validation remains strict: if a build omits `WTMG_APPS_SCRIPT_URL` or supplies a non-HTTPS/non-`/exec` URL, the app continues to show the configuration error.

### Android (Recommended — full native `idToken` support)
No `WTMG_SERVER_URL` is needed to test Google Apps Script signup/login. Supply your **Web application** OAuth Client ID via `WTMG_GOOGLE_SERVER_CLIENT_ID` (required on Android for Google Sign-In to issue an ID token):

**PowerShell (build & install release APK):**
```powershell
flutter build apk --release --dart-define-from-file=config/android-release.json --dart-define=WTMG_GOOGLE_SERVER_CLIENT_ID=705264781863-rtmb2l4l7eoto2q73t58s7pkm9ss03pr.apps.googleusercontent.com
```
The APK is written to `build\app\outputs\flutter-apk\app-release.apk`. Install it by opening the file on the phone, or use `adb install -r build\app\outputs\flutter-apk\app-release.apk` if Android SDK Platform Tools are installed and `adb` is on `PATH`.

To run directly on a connected Android device:
```powershell
flutter run --release --dart-define-from-file=config/android-release.json --dart-define=WTMG_GOOGLE_SERVER_CLIENT_ID=705264781863-rtmb2l4l7eoto2q73t58s7pkm9ss03pr.apps.googleusercontent.com
```

**Bash (run / release APK):**
```bash
flutter run --release \
  --dart-define-from-file=config/android-release.json \
  --dart-define=WTMG_GOOGLE_SERVER_CLIENT_ID=<WEB_CLIENT_ID>.apps.googleusercontent.com
```
```bash
flutter build apk --release \
  --dart-define-from-file=config/android-release.json \
  --dart-define=WTMG_GOOGLE_SERVER_CLIENT_ID=<WEB_CLIENT_ID>.apps.googleusercontent.com
```

### iOS / macOS
```bash
flutter run -d ios \
  --dart-define=WTMG_APPS_SCRIPT_URL=https://script.google.com/macros/s/AKfycbyiR4qc6Di_YP7uz2RSPFsAjcwEMHTIjRb0TAiv1N0VktKltnOxw_WrqMsMPov0-O_ycw/exec \
  --dart-define=WTMG_GOOGLE_CLIENT_ID=<IOS_CLIENT_ID>.apps.googleusercontent.com \
  --dart-define=WTMG_GOOGLE_SERVER_CLIENT_ID=<WEB_CLIENT_ID>.apps.googleusercontent.com
```
*(Swap `-d ios` for `-d macos` and `<IOS_CLIENT_ID>` for your macOS client ID when running on macOS.)*

### Flutter Web
```bash
flutter run -d chrome --web-port=3000 \
  --dart-define=WTMG_APPS_SCRIPT_URL=https://script.google.com/macros/s/AKfycbyiR4qc6Di_YP7uz2RSPFsAjcwEMHTIjRb0TAiv1N0VktKltnOxw_WrqMsMPov0-O_ycw/exec \
  --dart-define=WTMG_GOOGLE_CLIENT_ID=<WEB_CLIENT_ID>.apps.googleusercontent.com
```
> **Web `google_sign_in ^6.2.2` caveat:** On some browsers/configurations, `google_sign_in_web` 6.x `signIn()` returns an `accessToken` without an `idToken`. WTMG intentionally **refuses** to skip ID token validation; if you see `ID_TOKEN_MISSING` on Web, test on Android/iOS or upgrade Web sign-in to render Google Identity Services' `renderButton()` / One Tap button that emits a signed `idToken`.

### Where to insert your values
- **Never** edit `lib/data/services/apps_script_auth_service.dart` to hardcode URLs or IDs.
- Always pass them at build/run time via `--dart-define-from-file` / `--dart-define`:
  - `WTMG_APPS_SCRIPT_URL`: already set in `config/android-release.json` to your deployed HTTPS `/exec` URL (`https://script.google.com/macros/s/AKfycbyiR4qc6Di_YP7uz2RSPFsAjcwEMHTIjRb0TAiv1N0VktKltnOxw_WrqMsMPov0-O_ycw/exec`).
  - `WTMG_GOOGLE_SERVER_CLIENT_ID`: your **Web application** OAuth Client ID (required on Android; optional on iOS/macOS).
  - `WTMG_GOOGLE_CLIENT_ID`: your **iOS**, **macOS**, or **Web** OAuth Client ID (required on those platforms; **do not** pass an iOS/Web client ID as Android `clientId` — the app already omits `clientId` on Android).

---

## 5. How to Test Pending, Approved, Rejected & Unregistered Accounts

1. **Confirm backend health**
   - Open your deployed `/exec` URL in a browser (or run `curl -L "<WEB_APP_URL>"`).
   - Confirm `"ok": true` and `"configured": true`.
2. **Test unregistered account (missing role)**
   - Launch the app with your `--dart-define` values and stay on the **Login** tab with **no role selected**.
   - Tap **Continue with Google** using a fresh test Google account.
   - Expected: Apps Script verifies the ID token and returns `ROLE_REQUIRED`; the app switches to the **Sign Up** tab, pre-fills your verified name/email, and does **not** open the dashboard.
3. **Test `PENDING` flow**
   - On the **Sign Up** tab, select an academic role (e.g. `PhD Scholar`), optionally add mobile number/note, and tap **Continue with Google**.
   - Expected:
     - A `PENDING` row appears in `SignupRequests`.
     - `ApprovalTokens` contains only SHA-256 hashes (no raw tokens).
     - The mapped approver receives an email with **Review & Approve** / **Review & Reject** links.
     - Flutter opens **Pending Approval** and blocks dashboard entry.
   - Close and relaunch the app, then tap **Continue with Google** again with the same account:
     - Expected: No duplicate Sheet row is created; app stays on **Pending Approval**.
   - Open the **Review & Approve** email link (GET only):
     - Expected: Confirmation page loads and Sheet status remains `PENDING` (safe against link scanners).
   - Submit the applicant's own email on that confirmation page:
     - Expected: Rejected with self-approval error.
4. **Test `APPROVED` flow**
   - On the **Review & Approve** confirmation page, enter the authorized approver email from `ROLE_APPROVER_MAP_JSON` (or `OWNER_EMAILS`) and click **Confirm Approve Request**.
   - Expected: Sheet row becomes `APPROVED`, both Approve and Reject tokens receive `used_at`, and the applicant receives an approval email (unless daily `MailApp` quota is exceeded).
   - Re-open the same email link -> expected **Link Already Used**.
   - In Flutter, tap **Check Approval Status** (on **Pending Approval**) or **Continue with Google** (on **Login**):
     - Expected: Apps Script confirms `APPROVED` and the app unlocks the dashboard. Local cache is never written for Google Apps Script mode, so re-opening the app still requires Apps Script verification.
5. **Test `REJECTED` flow**
   - Repeat Step 3 with a **second** test Google account.
   - Open its **Review & Reject** email link, enter the authorized approver email (and an optional rejection note), and click **Confirm Reject Request**.
   - In Flutter, tap **Check Approval Status** or **Continue with Google**:
     - Expected: Dashboard stays blocked; the app displays the rejection message/note and offers **Use Another Account** (which signs out of Google Sign-In so you can switch accounts cleanly).

---

## 6. Free-Tier Quotas & Limitations

- **Daily email recipients (`MailApp`):** ~100/day on personal `@gmail.com`, ~1,500/day on Google Workspace (dynamic Google limits). If exhausted, requests are still saved as `PENDING` with `approval_email_status = quota_exceeded` and the app reports honestly that no email was sent.
- **Concurrency:** `LockService` serializes Sheet writes (15s wait timeout). Heavy simultaneous signups may return `BUSY`.
- **Scale:** Google Sheets works best for small-to-medium research groups (hundreds to low thousands of members).
- **Email link trust model:** Confirmation requires a single-use expiring token + explicit `POST` + authorized approver email with self-approval blocked (no state change on `GET`).
- **Workspace data sync:** Google Apps Script + Sheets gates authentication and approval; full collaborative task/project syncing uses either `WTMG_SERVER_URL` (existing Node backend) or a separate data layer.
