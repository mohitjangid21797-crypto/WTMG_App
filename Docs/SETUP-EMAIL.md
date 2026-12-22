# Email Delivery & Role-Based Approval Setup

WTMG sends all verification, approval request, decision, and password-reset emails **strictly from the backend server** (`server/`). Never embed Google credentials, OAuth secrets, SMTP passwords, or API keys in the Flutter app.

> **Important:** Google Developer Portal / Gmail API setup and SMTP App Passwords are **not** pre-configured. Until you configure one of the providers below on the server, the app will save sign-up requests in a pending state and honestly report that no email was sent.

## Option A: Gmail SMTP with App Password (simplest)

1. Enable **2-Step Verification** on the sender Google Account.
2. Go to **Security > App passwords**, create an App Password (e.g., `WTMG Server`), and copy the 16-character value.
3. Add these variables to your server `.env` file (never commit `.env`):

```env
PUBLIC_BASE_URL=https://your-wtmg-server.example.com
EMAIL_PROVIDER=smtp
SMTP_HOST=smtp.gmail.com
SMTP_PORT=465
SMTP_SECURE=true
SMTP_USER=your-sender@gmail.com
SMTP_PASS=your-16-char-app-password
MAIL_FROM=WTMG <your-sender@gmail.com>
```

*(The server accepts either `MAIL_FROM` or `EMAIL_FROM`, and either `EMAIL_PROVIDER` or `EMAIL_MODE`.)*

## Option B: Google Gmail API (OAuth2, server-side only)

If you prefer the Gmail API with a personal `@gmail.com` or single Google Workspace mailbox, complete these steps manually in Google Cloud Console:

1. Create or select a Google Cloud project and enable the **Gmail API**.
2. Configure the **OAuth consent screen** (Internal or External, adding your sender account as a test user if not published).
3. Create an **OAuth 2.0 Client ID** (Web application) and obtain a **Refresh Token** authorized for scope `https://www.googleapis.com/auth/gmail.send` using the sender account.
4. Add these variables to your server `.env` file:

```env
PUBLIC_BASE_URL=https://your-wtmg-server.example.com
EMAIL_PROVIDER=gmail_api
GMAIL_CLIENT_ID=your-oauth-client-id.apps.googleusercontent.com
GMAIL_CLIENT_SECRET=your-oauth-client-secret
GMAIL_REFRESH_TOKEN=your-oauth-refresh-token
GMAIL_SENDER_EMAIL=your-sender@gmail.com
MAIL_FROM=WTMG <your-sender@gmail.com>
```

## Option C: Google Workspace Gmail API via Service Account (Domain-Wide Delegation)

Use this option **only** if your organization uses **Google Workspace** (custom domain managed by a Google Workspace administrator). Personal `@gmail.com` accounts do **not** support Domain-Wide Delegation; use Option A or Option B instead.

> **Service Account Identity Note:**  
> `wtmg-app@wtmgapp-518516.iam.gserviceaccount.com` is a Google Cloud **service identity only**. It is **not** a Gmail mailbox, cannot receive email, and its email address alone does **not** authorize sending mail. None of the Google Cloud or Workspace Admin steps below are pre-configured by this repository.

### Required Google Cloud & Google Workspace Administrator Steps

1. **Enable Gmail API** in Google Cloud project `wtmgapp-518516` (`APIs & Services > Library > Gmail API > Enable`).
2. **Locate the Service Account Unique ID (Client ID):**
   - Go to **IAM & Admin > Service Accounts > `wtmg-app@wtmgapp-518516.iam.gserviceaccount.com`**.
   - Copy its numeric **Unique ID** (OAuth Client ID).
3. **Create a Backend-Only Credential (or mount via secret manager):**
   - Generate a JSON key under the service account's **Keys** tab (or provision it through your host's secret manager).
   - **Never** commit the JSON key to Git, paste it into client/Flutter/web code, place it in public assets, or log it.
4. **Authorize Domain-Wide Delegation in Google Workspace Admin Console** *(must be performed by a Google Workspace Super Admin)*:
   - Go to **Admin Console > Security > Access and data control > API controls > Domain-wide Delegation**.
   - Click **Add new**.
   - **Client ID:** paste the numeric Unique ID from Step 2.
   - **OAuth scopes:** `https://www.googleapis.com/auth/gmail.send` (minimal send-only scope).
   - Click **Authorize**.
5. **Choose a Real Google Workspace Sender Mailbox:**
   - Pick an active mailbox in the Workspace domain (e.g., `noreply@your-workspace-domain.edu` or a lab coordinator mailbox).
   - Do **not** set `GMAIL_DELEGATED_USER` or `MAIL_FROM` to `wtmg-app@wtmgapp-518516.iam.gserviceaccount.com` — the server explicitly rejects `.iam.gserviceaccount.com` sender addresses.
6. **Configure Backend Environment Variables** (via server secret storage or `.env`):

```env
PUBLIC_BASE_URL=https://your-wtmg-server.example.com
EMAIL_PROVIDER=gmail_service_account
GMAIL_DELEGATED_USER=noreply@your-workspace-domain.edu
MAIL_FROM=WTMG <noreply@your-workspace-domain.edu>

# Provide ONE of the following credential sources strictly on the backend:
# 1) Raw JSON string (recommended for secret managers):
GMAIL_SERVICE_ACCOUNT_JSON=
# 2) Base64-encoded JSON string:
GMAIL_SERVICE_ACCOUNT_JSON_BASE64=
# 3) Server-only mounted key file path:
GMAIL_SERVICE_ACCOUNT_KEY_PATH=
# 4) Explicit email + PEM private key:
GMAIL_SERVICE_ACCOUNT_EMAIL=wtmg-app@wtmgapp-518516.iam.gserviceaccount.com
GMAIL_SERVICE_ACCOUNT_PRIVATE_KEY=
```

*(Note: Keep `GMAIL_SERVICE_ACCOUNT_PRIVATE_KEY` properly formatted with `\n` line breaks if stored on a single line in `.env`.)*

## Role-to-Approver Mapping (Backend Only)

Approver addresses are resolved strictly on the server. Any client-supplied approver email or role-mapping fields are rejected with HTTP `400`.

### Option 1: Per-role environment variables (recommended)

Example routing PhD Scholar requests to Anshul Sir:

```env
APPROVER_NAME_PHD=Anshul Sir
APPROVER_EMAIL_PHD=anshul.yadav@wr.iitr.ac.in

# Optional overrides for other academic ranks:
APPROVER_NAME_MTECH=
APPROVER_EMAIL_MTECH=
APPROVER_NAME_POSTDOC=
APPROVER_EMAIL_POSTDOC=
APPROVER_NAME_PROFESSOR=
APPROVER_EMAIL_PROFESSOR=
APPROVER_NAME_PROJECT_STUDENT=
APPROVER_EMAIL_PROJECT_STUDENT=
APPROVER_NAME_INTERN=
APPROVER_EMAIL_INTERN=
APPROVER_NAME_OTHER=
APPROVER_EMAIL_OTHER=

# Fallback if a specific role is not mapped above:
DEFAULT_APPROVER_NAME=Workspace Owner
DEFAULT_APPROVER_EMAIL=

# Optional: also notify all Owner/Developer allowlist addresses (true/false)
APPROVAL_CC_OWNERS=false
APPROVAL_CC_DEVELOPERS=false
```

### Option 2: Single JSON map

```env
ROLE_APPROVER_MAP_JSON={"phd":{"label":"Anshul Sir","emails":["anshul.yadav@wr.iitr.ac.in"]},"mtech":{"label":"M.Tech Coordinator","emails":["coordinator@example.edu"]}}
```

If neither `ROLE_APPROVER_MAP_JSON`, `APPROVER_EMAIL_<RANK>`, nor `DEFAULT_APPROVER_EMAIL` is set for a role, the server falls back to `WTMG_OWNER_ALLOWLIST`.

## Security Properties of Approval Emails

1. **Email verification first:** Approval emails are dispatched to the mapped approver after the applicant verifies their email address, preventing unverified spam.
2. **Separate single-use Approve & Reject links:** Each request creates two cryptographically random, SHA-256-hashed, expiring action tokens (`intended_action = 'approve'` and `'reject'`).
3. **No auto-action on GET:** Opening an email link only displays applicant details and a confirmation form—email scanners and link prefetchers cannot trigger approval or rejection.
4. **Authenticated confirmation & self-approval protection:** Approvers must confirm with their authorized account credentials (on the web form or via `Authorization: Bearer` on `/api/admin/approval-links/:token/confirm`). Applicants cannot approve or reject their own requests.
5. **Honest delivery reporting:** The backend returns `mailConfigured`, `verificationEmailSent`, `approverConfigured`, `approverLabel`, `approvalEmailSent`, and `approvalEmailStatus` so the app never claims an email was sent unless the provider confirmed delivery.
6. **Public URL required for email links:** Set `PUBLIC_BASE_URL` to the HTTPS origin reachable by your approvers (not `localhost` in production).
