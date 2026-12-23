# Free-Tier Admin-Approved Signup Setup (Google OAuth + Apps Script + Google Sheets)

This guide sets up WTMG's zero-cost, admin-approved Google Sign-In flow without Firebase, paid email providers, or a dedicated server.

- **Flutter app** — obtains a Google OAuth ID token using `google_sign_in` (`^6.2.2`).
- **Google Apps Script** — HTTPS web app that validates the ID token with Google, manages approval tokens, and sends email via `MailApp`.
- **Google Sheets** — stores signup requests (`SignupRequests`), hashed approval tokens (`ApprovalTokens`), and audit events (`AuditLogs`).

> **Important:** Do **not** assume Google Sign-In automatically approves a WTMG account. Every new Google account starts as `PENDING` until an authorized approver confirms the decision via an explicit `POST` action. Never put OAuth client secrets, private keys, or admin tokens in Flutter source code, public assets, logs, or the Sheet.

---

## 1. Google Cloud OAuth Setup

1. Open [Google Cloud Console](https://console.cloud.google.com/) and create or select your project.
2. Go to **APIs & Services > OAuth consent screen**:
   - Choose **External** (or **Internal** if all users belong to your Google Workspace domain).
   - Fill in App Name (`WTMG`), User Support Email, and Developer Contact Email.
   - Add scopes: `openid`, `email`, `profile`.
   - While in **Testing**, add your test users under **Test users** (up to 100 accounts).
3. Go to **APIs & Services > Credentials > Create Credentials > OAuth client ID** and create clients for each platform you ship:
   - **Web application** *(required even for Android!)*:
     - Name: `WTMG Web / Server Audience`
     - Copy its **Client ID** (e.g. `123456-abc.apps.googleusercontent.com`).
     - Use this value for `--dart-define=WTMG_GOOGLE_SERVER_CLIENT_ID=...` on Android and add it to Apps Script's `ALLOWED_GOOGLE_CLIENT_IDS`.
     - If deploying Flutter Web, add your web origin(s) under **Authorized JavaScript origins** (e.g. `http://localhost:3000`, `https://your-domain.example.edu`).
   - **Android**:
     - Package name: `com.example.wtmg_app` (or your updated `applicationId` in `android/app/build.gradle.kts`).
     - SHA-1 signing certificate fingerprint (debug key for testing, release/Play App Signing key for production):
       ```bash
       keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
       ```
     - Add this Android Client ID to `ALLOWED_GOOGLE_CLIENT_IDS` too (just in case).
   - **iOS**:
     - Bundle ID: match `PRODUCT_BUNDLE_IDENTIFIER` in Xcode.
     - Add the **reversed client ID** as a URL scheme (`CFBundleURLTypes`) in `ios/Runner/Info.plist`.
     - Pass `--dart-define=WTMG_GOOGLE_CLIENT_ID=<ios-client-id>` (or add `GIDClientID` to `Info.plist`) and add it to `ALLOWED_GOOGLE_CLIENT_IDS`.
   - **macOS** *(optional)*: create an iOS/Desktop-compatible OAuth client per `google_sign_in` documentation and add it to `ALLOWED_GOOGLE_CLIENT_IDS`.

> **Production OAuth Notice:** Moving an External OAuth consent screen to **In production** may require **public app branding (name, logo, privacy policy URL, terms URL)**, **authorized domain ownership verification** in Google Search Console, and/or **Google OAuth verification** if you expand beyond basic scopes or remove unverified-app warnings. A free `script.google.com/macros/s/.../exec` URL does **not** automatically satisfy Google's domain ownership or branding verification requirements.

---

## 2. Create the Google Sheet & Apps Script Project

1. Create a new Google Sheet (e.g., `WTMG Signup Requests`).
2. Copy its **Spreadsheet ID** from the URL: `https://docs.google.com/spreadsheets/d/<SPREADSHEET_ID>/edit`.
3. In the Sheet, open **Extensions > Apps Script** (container-bound is recommended so it automatically binds to the Sheet).
4. In the Apps Script editor:
   - Replace the contents of `Code.gs` with `/apps-script/Code.gs` from this repository.
   - Click **Project Settings** and enable **"Show 'appsscript.json' manifest file in editor"**.
   - Replace `appsscript.json` with `/apps-script/appsscript.json`.
5. Save, select `setupSpreadsheet` in the function dropdown, and click **Run** (authorize the Sheets/Mail/External Request permissions when prompted).
   - Verify these three tabs appear with frozen bold headers:
     - `SignupRequests`
     - `ApprovalTokens`
     - `AuditLogs`

### Sheet Schema

**`SignupRequests`**
| Column | Description |
| --- | --- |
| `request_id` | Unique server-generated ID (`req_...`) |
| `google_sub` | Verified Google subject ID (immutable identity key) |
| `email` | Verified lowercase Google email |
| `display_name` | Name from verified Google ID token |
| `requested_role` | One of `professor`, `postdoc`, `phd`, `mtech`, `projectStudent`, `intern`, `other` |
| `approved_role` | Role assigned on approval (empty until approved) |
| `mobile_number` | Optional validated mobile number (stored as text) |
| `note` | Optional applicant note (max 500 chars, formula-neutralized) |
| `status` | `PENDING`, `APPROVED`, or `REJECTED` |
| `assigned_approver_label` | Display label resolved from Script Properties |
| `assigned_approver_emails` | Authorized approver emails resolved from Script Properties |
| `approval_email_status` | `sent`, `not_configured`, `quota_exceeded`, or `failed` |
| `approval_email_error` | Safe failure reason if email was not sent |
| `decision_email_status` | Delivery status of applicant decision email |
| `decided_by` | Authorized approver email |
| `decided_at` | UTC ISO timestamp |
| `decision_note` | Optional approver note sent to applicant |
| `created_at` / `updated_at` | UTC ISO timestamps |

**`ApprovalTokens`**
- Stores `token_id`, `request_id`, `action` (`APPROVE` or `REJECT`), `token_hash` (**SHA-256 hex only — raw tokens are never stored**), `recipient_email`, `expires_at`, `used_at`, `used_by`, `created_at`.

**`AuditLogs`**
- Stores `event_id`, `timestamp`, `event_type`, `request_id`, `actor_email`, `details_json` (never stores ID tokens, raw approval tokens, or secrets).

---

## 3. Configure Script Properties (Server-Side Only)

In Apps Script, open **Project Settings > Script Properties** and add:

| Property | Required | Example / Notes |
| --- | --- | --- |
| `ALLOWED_GOOGLE_CLIENT_IDS` | **Yes** | Comma-separated OAuth Client IDs allowed as `aud` (e.g., Web Client ID, Android Client ID, iOS Client ID). Requests fail closed if empty. |
| `WEB_APP_URL` | **Yes** | Your deployed HTTPS Apps Script `/exec` URL (set after Step 4, e.g., `https://script.google.com/macros/s/AKfycb.../exec`). |
| `SPREADSHEET_ID` | Only if standalone | Leave blank if script is container-bound to the Sheet. |
| `ROLE_APPROVER_MAP_JSON` | Recommended | JSON mapping each academic rank to approver label and emails (see example below). |
| `DEFAULT_APPROVER_NAME` | Recommended | e.g., `Workspace Approver` |
| `DEFAULT_APPROVER_EMAIL` | Recommended | Fallback email if a role is omitted from `ROLE_APPROVER_MAP_JSON`. |
| `OWNER_EMAILS` | Optional | Comma-separated super-approver emails allowed to approve/reject any role. |
| `APPROVAL_TOKEN_TTL_HOURS` | Optional | Default `72` (clamped between `1` and `168`). |
| `REQUIRE_APPROVER_GOOGLE_OAUTH` | Optional | Default `false`. Set to `true` only if you add an authenticated approver UI that supplies `approverIdToken` (note: email links rely on the single-use bearer token + authorized email confirmation form). |

Example `ROLE_APPROVER_MAP_JSON` covering all 7 WTMG roles:

```json
{
  "professor": { "label": "Department Head", "emails": ["head@your-domain.edu"] },
  "postdoc": { "label": "PI Lead", "emails": ["pi@your-domain.edu"] },
  "phd": { "label": "Anshul Sir", "emails": ["anshul.yadav@wr.iitr.ac.in"] },
  "mtech": { "label": "M.Tech Coordinator", "emails": ["mtech.coord@your-domain.edu"] },
  "projectStudent": { "label": "Project Supervisor", "emails": ["supervisor@your-domain.edu"] },
  "intern": { "label": "Lab Coordinator", "emails": ["coord@your-domain.edu"] },
  "other": { "label": "Workspace Owner", "emails": ["owner@your-domain.edu"] }
}
```

---

## 4. Deploy the Apps Script Web App

1. Click **Deploy > New deployment**.
2. Select type: **Web app**.
3. Set:
   - **Execute as:** `Me` *(so Apps Script can access your Sheet and send mail via your account without exposing your Sheet publicly)*.
   - **Who has access:** `Anyone` *(required so Flutter clients and email link approvers can reach the HTTPS endpoint; authentication is enforced inside `Code.gs` via Google ID tokens and single-use hashed approval tokens)*.
4. Click **Deploy** and copy the resulting `https://script.google.com/macros/s/.../exec` URL.
5. Paste that exact URL into **Script Properties > `WEB_APP_URL`**.
6. Quick health check in a browser or `curl`:
   ```bash
   curl -L "https://script.google.com/macros/s/<DEPLOYMENT_ID>/exec"
   ```
   You should see `{"ok":true,"service":"wtmg-apps-script-auth","version":"1.0.0","configured":true,...}`.

> **Tip:** Whenever you edit `Code.gs`, deploy a **New version** under **Deploy > Manage deployments** so the `/exec` URL runs the updated code.

---

## 5. Run / Build the Flutter App

Pass the public Apps Script URL and OAuth client IDs at build time via `--dart-define` (do **not** hardcode private URLs):

```bash
flutter run \
  --dart-define=WTMG_APPS_SCRIPT_URL=https://script.google.com/macros/s/<DEPLOYMENT_ID>/exec \
  --dart-define=WTMG_GOOGLE_SERVER_CLIENT_ID=<WEB_CLIENT_ID>.apps.googleusercontent.com
```

For **Web** or **iOS**, also pass `--dart-define=WTMG_GOOGLE_CLIENT_ID=<PLATFORM_CLIENT_ID>.apps.googleusercontent.com` if you did not specify it in `web/index.html` or `ios/Runner/Info.plist`.

---

## 6. Free-Tier Quotas & Limitations (Not Unlimited)

Google Apps Script is free-tier, **not unlimited**:
- **Daily email recipients (`MailApp`):** ~**100 recipients/day** on personal `@gmail.com` accounts; ~**1,500 recipients/day** on Google Workspace accounts (subject to Google's dynamic account quotas). If quota is exhausted, `Code.gs` saves the request as `PENDING` with `approval_email_status = quota_exceeded` and tells the user honestly that no email was sent.
- **Execution runtime:** 6 minutes per execution, max 30 simultaneous executions per user.
- **Concurrency:** `LockService.getScriptLock()` serializes Sheet writes (15s wait timeout). Under heavy simultaneous signups, callers may receive `BUSY` and retry.
- **Google Sheets limits:** Best for small-to-medium research groups (hundreds to low thousands of members), not high-throughput public apps.
- **Approval link trust model:** Opening an email link (`GET`) never mutates state. Confirming requires a `POST` form with the single-use expiring token **and** entering an authorized approver email while blocking self-approval. This protects against email link scanners and casual forwarding; however, it is slightly weaker than requiring the approver to sign in with Google on the confirmation page (if you add a custom web admin page later, set `REQUIRE_APPROVER_GOOGLE_OAUTH=true`).
- **Platform limitations in Flutter (`google_sign_in ^6.2.2`):**
  - **Android:** Fully supported with `serverClientId` set to your Web OAuth Client ID.
  - **iOS / macOS:** Requires platform OAuth client ID and reversed URL scheme in `Info.plist`.
  - **Web:** `google_sign_in` 6.x supports web OAuth, but some browsers/configurations do not return an `idToken` from `signIn()` (if `idToken` is missing, WTMG rejects sign-in cleanly with a configuration error instead of weakening token validation).
  - **Windows / Linux:** `google_sign_in` 6.x does not provide a native desktop implementation; the app shows an explicit unsupported-platform message without bypassing validation.
- **Workspace data:** This flow authenticates and gates WTMG dashboard access using Google OAuth + Sheets. Full collaborative task syncing still requires either your Node backend (`WTMG_SERVER_URL`) or a separate data layer.

---

## 7. Manual Verification Checklist

After completing Sections 1–5, verify each step end-to-end:

1. **Health check:** Open the `/exec` URL and confirm `"configured": true`.
2. **First-time Google Sign-In (missing role):** On Login, tap **Continue with Google** without selecting a role -> verify the app prompts you to select a role and does **not** open the dashboard.
3. **New signup request:** Select **Sign Up** tab, pick `PhD Scholar`, tap **Continue with Google** -> verify:
   - A `PENDING` row appears in `SignupRequests` with `google_sub`, verified email, display name, role, timestamps.
   - `ApprovalTokens` contains **only** SHA-256 hashes (no raw tokens).
   - Approver receives the email with **Review & Approve** / **Review & Reject** links.
   - App displays **Pending Approval** and blocks dashboard entry.
4. **Duplicate prevention:** Tap **Continue with Google** again with the same Google account -> verify no duplicate row is created and status remains `PENDING`.
5. **Scanner safety (GET):** Open the **Review & Approve** URL in a browser -> verify the Sheet row stays `PENDING`.
6. **Self-approval block:** On the confirmation page, submit the applicant's own email -> verify HTTP/page error `Applicants cannot approve or reject their own signup requests.`
7. **Unauthorized approver block:** Submit a random email not in `ROLE_APPROVER_MAP_JSON` or `OWNER_EMAILS` -> verify it is rejected.
8. **Approve action:** Submit the mapped approver's email and click **Confirm Approve Request** -> verify Sheet status becomes `APPROVED`, both Approve & Reject tokens gain `used_at`, and the applicant receives an approval email.
9. **Token replay block:** Re-open the same Approve or Reject link -> verify **Link Already Used**.
10. **Approved sign-in:** Back in Flutter, tap **Check Approval Status** (or **Continue with Google**) -> verify Apps Script confirms `APPROVED` and the app unlocks the dashboard. Repeat for a second test account with **Reject** to confirm rejected users stay blocked.
