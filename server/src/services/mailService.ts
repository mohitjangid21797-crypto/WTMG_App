import crypto from 'node:crypto';
import nodemailer, { type Transporter } from 'nodemailer';
import type { EmailProvider, ServerConfig } from '../config.ts';

const GMAIL_SEND_SCOPE = 'https://www.googleapis.com/auth/gmail.send';
const GOOGLE_TOKEN_URL = 'https://oauth2.googleapis.com/token';
const GMAIL_SEND_URL = 'https://gmail.googleapis.com/gmail/v1/users/me/messages/send';

export interface OutboundEmail {
  to: string[];
  subject: string;
  text: string;
  html?: string;
}

export interface MailDispatchResult {
  delivered: boolean;
  configured: boolean;
  provider: EmailProvider;
  reason?: string;
}

function encodeBase64Url(input: string | Buffer): string {
  const buf = typeof input === 'string' ? Buffer.from(input, 'utf8') : input;
  return buf
    .toString('base64')
    .replaceAll('+', '-')
    .replaceAll('/', '_')
    .replace(/=+$/, '');
}

function extractEmailAddress(headerOrEmail: string): string {
  const trimmed = String(headerOrEmail || '').trim();
  const angleMatch = trimmed.match(/<([^<>]+)>/);
  return (angleMatch ? angleMatch[1] : trimmed).trim().toLowerCase();
}

export function isServiceAccountEmail(emailOrHeader: string): boolean {
  const addr = extractEmailAddress(emailOrHeader);
  return addr.endsWith('.iam.gserviceaccount.com');
}

function buildMimeMessage(params: {
  from: string;
  to: string[];
  subject: string;
  text: string;
  html?: string;
}): string {
  const safeSubject = `=?UTF-8?B?${Buffer.from(params.subject, 'utf8').toString('base64')}?=`;
  const headers = [
    `From: ${params.from}`,
    `To: ${params.to.join(', ')}`,
    `Subject: ${safeSubject}`,
    'MIME-Version: 1.0',
  ];

  if (params.html) {
    const boundary = `wtmg_${Date.now().toString(36)}_${Math.random().toString(36).slice(2, 10)}`;
    headers.push(`Content-Type: multipart/alternative; boundary="${boundary}"`);
    return [
      ...headers,
      '',
      `--${boundary}`,
      'Content-Type: text/plain; charset="UTF-8"',
      'Content-Transfer-Encoding: 8bit',
      '',
      params.text,
      '',
      `--${boundary}`,
      'Content-Type: text/html; charset="UTF-8"',
      'Content-Transfer-Encoding: 8bit',
      '',
      params.html,
      '',
      `--${boundary}--`,
      '',
    ].join('\r\n');
  }

  headers.push('Content-Type: text/plain; charset="UTF-8"');
  headers.push('Content-Transfer-Encoding: 8bit');
  return [...headers, '', params.text, ''].join('\r\n');
}

function createSignedJwtAssertion(params: {
  clientEmail: string;
  privateKey: string;
  delegatedUser: string;
  scope: string;
  audience: string;
}): string {
  const nowSec = Math.floor(Date.now() / 1000);
  const headerB64 = encodeBase64Url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const payloadB64 = encodeBase64Url(
    JSON.stringify({
      iss: params.clientEmail,
      sub: params.delegatedUser,
      scope: params.scope,
      aud: params.audience,
      iat: nowSec,
      exp: nowSec + 3600,
    }),
  );
  const unsigned = `${headerB64}.${payloadB64}`;
  const signer = crypto.createSign('RSA-SHA256');
  signer.update(unsigned);
  signer.end();
  const signature = signer.sign(params.privateKey);
  return `${unsigned}.${encodeBase64Url(signature)}`;
}

export class MailService {
  private readonly config: ServerConfig;
  private readonly transporter: Transporter | null;
  public readonly sentLog: OutboundEmail[] = [];

  constructor(config: ServerConfig) {
    this.config = config;
    if (this.provider === 'smtp' && this.isConfigured) {
      this.transporter = nodemailer.createTransport({
        host: config.smtp.host,
        port: config.smtp.port,
        secure: config.smtp.secure,
        auth: config.smtp.user
          ? { user: config.smtp.user, pass: config.smtp.pass }
          : undefined,
      });
    } else {
      this.transporter = null;
    }
  }

  get provider(): EmailProvider {
    return this.config.emailProvider;
  }

  get isConfigured(): boolean {
    if (this.provider === 'gmail_service_account') {
      const sa = this.config.gmailServiceAccount;
      if (!sa.clientEmail || !sa.privateKey || !sa.delegatedUser) return false;
      if (!sa.privateKey.includes('PRIVATE KEY')) return false;
      if (!sa.delegatedUser.includes('@') || isServiceAccountEmail(sa.delegatedUser)) {
        return false;
      }
      if (sa.from && isServiceAccountEmail(sa.from)) {
        return false;
      }
      return true;
    }
    if (this.provider === 'gmail_api') {
      const g = this.config.gmailApi;
      return Boolean(g.clientId && g.clientSecret && g.refreshToken && (g.senderEmail || g.from));
    }
    return Boolean(this.config.smtp.host && this.config.smtp.from);
  }

  async send(email: OutboundEmail): Promise<MailDispatchResult> {
    if (email.to.length === 0) {
      return {
        delivered: false,
        configured: this.isConfigured,
        provider: this.provider,
        reason: 'No recipients',
      };
    }

    // Recorded only in server memory for test inspection; never sent to clients.
    this.sentLog.push(email);

    if (this.provider === 'gmail_service_account') {
      return this.sendViaGmailServiceAccount(email);
    }

    if (this.provider === 'gmail_api') {
      return this.sendViaGmailApi(email);
    }

    if (!this.transporter) {
      return {
        delivered: false,
        configured: false,
        provider: 'smtp',
        reason: 'SMTP_HOST or MAIL_FROM/EMAIL_FROM is not configured on the server.',
      };
    }

    try {
      await this.transporter.sendMail({
        from: this.config.smtp.from,
        to: email.to.join(', '),
        subject: email.subject,
        text: email.text,
        html: email.html,
      });
      return { delivered: true, configured: true, provider: 'smtp' };
    } catch (err) {
      return {
        delivered: false,
        configured: true,
        provider: 'smtp',
        reason: err instanceof Error ? err.message : 'SMTP delivery failed',
      };
    }
  }

  private async sendViaGmailServiceAccount(
    email: OutboundEmail,
  ): Promise<MailDispatchResult> {
    const sa = this.config.gmailServiceAccount;
    if (sa.delegatedUser && isServiceAccountEmail(sa.delegatedUser)) {
      return {
        delivered: false,
        configured: false,
        provider: 'gmail_service_account',
        reason:
          'GMAIL_DELEGATED_USER must be a real Google Workspace mailbox, not a service account address (.iam.gserviceaccount.com).',
      };
    }
    if (sa.from && isServiceAccountEmail(sa.from)) {
      return {
        delivered: false,
        configured: false,
        provider: 'gmail_service_account',
        reason:
          'MAIL_FROM must be a real Google Workspace mailbox, not a service account address (.iam.gserviceaccount.com).',
      };
    }
    if (!this.isConfigured) {
      return {
        delivered: false,
        configured: false,
        provider: 'gmail_service_account',
        reason:
          'Gmail service account credentials (GMAIL_SERVICE_ACCOUNT_JSON or GMAIL_SERVICE_ACCOUNT_EMAIL + GMAIL_SERVICE_ACCOUNT_PRIVATE_KEY) and GMAIL_DELEGATED_USER are not configured on the server.',
      };
    }

    let assertion: string;
    try {
      assertion = createSignedJwtAssertion({
        clientEmail: sa.clientEmail,
        privateKey: sa.privateKey,
        delegatedUser: sa.delegatedUser,
        scope: GMAIL_SEND_SCOPE,
        audience: GOOGLE_TOKEN_URL,
      });
    } catch {
      return {
        delivered: false,
        configured: true,
        provider: 'gmail_service_account',
        reason:
          'Unable to sign the Google service account JWT assertion. Check that GMAIL_SERVICE_ACCOUNT_PRIVATE_KEY is a valid PEM RSA private key.',
      };
    }

    try {
      const tokenRes = await fetch(GOOGLE_TOKEN_URL, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams({
          grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
          assertion,
        }),
      });
      if (!tokenRes.ok) {
        let errorCode = '';
        try {
          const errBody = (await tokenRes.json()) as { error?: unknown };
          if (typeof errBody?.error === 'string') {
            errorCode = errBody.error;
          }
        } catch {
          // Ignore non-JSON error responses to avoid exposing unexpected payloads.
        }
        if (errorCode === 'unauthorized_client') {
          return {
            delivered: false,
            configured: true,
            provider: 'gmail_service_account',
            reason:
              'Google OAuth rejected Domain-wide Delegation (unauthorized_client). Authorize the service account Client ID with scope https://www.googleapis.com/auth/gmail.send in Google Workspace Admin Console.',
          };
        }
        if (errorCode === 'invalid_grant') {
          return {
            delivered: false,
            configured: true,
            provider: 'gmail_service_account',
            reason:
              'Google OAuth rejected the JWT assertion (invalid_grant). Verify GMAIL_DELEGATED_USER is an active Google Workspace mailbox, the server clock is synced, and the key is active.',
          };
        }
        return {
          delivered: false,
          configured: true,
          provider: 'gmail_service_account',
          reason: `Gmail service account token exchange failed (HTTP ${tokenRes.status}).`,
        };
      }

      const tokenJson = (await tokenRes.json()) as { access_token?: string };
      if (!tokenJson.access_token) {
        return {
          delivered: false,
          configured: true,
          provider: 'gmail_service_account',
          reason: 'Google OAuth token response did not include an access token.',
        };
      }

      const fromHeader = sa.from || sa.delegatedUser;
      const mime = buildMimeMessage({
        from: fromHeader,
        to: email.to,
        subject: email.subject,
        text: email.text,
        html: email.html,
      });

      const sendRes = await fetch(GMAIL_SEND_URL, {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${tokenJson.access_token}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ raw: encodeBase64Url(mime) }),
      });
      if (!sendRes.ok) {
        if (sendRes.status === 403) {
          return {
            delivered: false,
            configured: true,
            provider: 'gmail_service_account',
            reason:
              'Gmail API send denied (HTTP 403). Confirm Gmail API is enabled in the Google Cloud project and Domain-wide Delegation allows https://www.googleapis.com/auth/gmail.send.',
          };
        }
        return {
          delivered: false,
          configured: true,
          provider: 'gmail_service_account',
          reason: `Gmail API send failed (HTTP ${sendRes.status}).`,
        };
      }

      const sendJson = (await sendRes.json().catch(() => null)) as { id?: unknown } | null;
      if (!sendJson || typeof sendJson.id !== 'string' || !sendJson.id.trim()) {
        return {
          delivered: false,
          configured: true,
          provider: 'gmail_service_account',
          reason: 'Gmail API did not confirm delivery with a message ID.',
        };
      }

      return { delivered: true, configured: true, provider: 'gmail_service_account' };
    } catch (err) {
      return {
        delivered: false,
        configured: true,
        provider: 'gmail_service_account',
        reason: err instanceof Error ? err.message : 'Gmail service account delivery failed',
      };
    }
  }

  private async sendViaGmailApi(email: OutboundEmail): Promise<MailDispatchResult> {
    const g = this.config.gmailApi;
    if (!this.isConfigured) {
      return {
        delivered: false,
        configured: false,
        provider: 'gmail_api',
        reason:
          'Gmail API credentials (GMAIL_CLIENT_ID, GMAIL_CLIENT_SECRET, GMAIL_REFRESH_TOKEN, GMAIL_SENDER_EMAIL) are not configured on the server.',
      };
    }

    try {
      const tokenRes = await fetch(GOOGLE_TOKEN_URL, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams({
          client_id: g.clientId,
          client_secret: g.clientSecret,
          refresh_token: g.refreshToken,
          grant_type: 'refresh_token',
        }),
      });
      if (!tokenRes.ok) {
        return {
          delivered: false,
          configured: true,
          provider: 'gmail_api',
          reason: `Gmail OAuth token refresh failed (HTTP ${tokenRes.status}).`,
        };
      }
      const tokenJson = (await tokenRes.json()) as { access_token?: string };
      if (!tokenJson.access_token) {
        return {
          delivered: false,
          configured: true,
          provider: 'gmail_api',
          reason: 'Gmail OAuth token response did not include an access token.',
        };
      }

      const fromHeader = g.from || g.senderEmail;
      const mime = buildMimeMessage({
        from: fromHeader,
        to: email.to,
        subject: email.subject,
        text: email.text,
        html: email.html,
      });
      const sendRes = await fetch(GMAIL_SEND_URL, {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${tokenJson.access_token}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ raw: encodeBase64Url(mime) }),
      });
      if (!sendRes.ok) {
        return {
          delivered: false,
          configured: true,
          provider: 'gmail_api',
          reason: `Gmail API send failed (HTTP ${sendRes.status}).`,
        };
      }
      const sendJson = (await sendRes.json().catch(() => null)) as { id?: unknown } | null;
      if (!sendJson || typeof sendJson.id !== 'string' || !sendJson.id.trim()) {
        return {
          delivered: false,
          configured: true,
          provider: 'gmail_api',
          reason: 'Gmail API did not confirm delivery with a message ID.',
        };
      }
      return { delivered: true, configured: true, provider: 'gmail_api' };
    } catch (err) {
      return {
        delivered: false,
        configured: true,
        provider: 'gmail_api',
        reason: err instanceof Error ? err.message : 'Gmail API delivery failed',
      };
    }
  }
}
