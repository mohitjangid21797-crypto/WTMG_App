# Email from reaquaflow@gmail.com

WTMG sends email for sign-up confirmation, approvals, password resets, email-address changes, the optional daily summary, and any notifications people choose to receive by email. It uses an ordinary Gmail account over SMTP.

## 1. Create an App Password

Gmail doesn't accept the account's normal password from apps. Create a dedicated one:

1. Sign in to the Google Account `reaquaflow@gmail.com`.
2. **Security** › turn on **2-Step Verification** if it isn't on.
3. **Security** › **App passwords** (search for “App passwords” if you don't see it). Name it `WTMG NAS` and create it.
4. Copy the 16-letter password. Google shows it only once.

## 2. Put it in `.env`

```
EMAIL_MODE=smtp
SMTP_HOST=smtp.gmail.com
SMTP_PORT=465
SMTP_SECURE=true
SMTP_USER=reaquaflow@gmail.com
SMTP_PASS=abcdefghijklmnop
EMAIL_FROM=WTMG <reaquaflow@gmail.com>
```

Then apply it: `docker compose up -d`.

## 3. Test

- Admin › System › **Send me a test email**, or
- `docker compose exec -u wtmg wtmg node cli.js email:test you@example.com`

The start-up log also says `SMTP connection works.` when the settings are right.

## Notes

- Gmail allows roughly 500 emails a day from one account, far more than a research group needs.
- If emails land in spam, ask people to mark the first one as “Not spam”.
- Failed emails are retried for two days. Admin › System shows how many are waiting.
- While email isn't working, owners can confirm sign-ups by hand in Admin › Approvals, and the developer can read sign-up links in Admin › System › *Recent emails*.
