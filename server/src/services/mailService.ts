import nodemailer, { type Transporter } from 'nodemailer';
import type { ServerConfig } from '../config.ts';

export interface OutboundEmail {
  to: string[];
  subject: string;
  text: string;
  html?: string;
}

export interface MailDispatchResult {
  delivered: boolean;
  configured: boolean;
  provider: 'smtp' | 'gmail_api';
  reason?: string;
}

function encodeBase64Url(input: string): string {
  return Buffer.from(input, 'utf8')
    .toString('base64')
    .replaceAll('+', '-')
    .replaceAll('/', '_')
    .replace(/=+$/, '');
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

  get provider(): 'smtp' | 'gmail_api' {
    return this.config.emailProvider;
  }

  get isConfigured(): boolean {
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
      const tokenRes = await fetch('https://oauth2.googleapis.com/token', {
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
      const sendRes = await fetch(
        'https://gmail.googleapis.com/gmail/v1/users/me/messages/send',
        {
          method: 'POST',
          headers: {
            Authorization: `Bearer ${tokenJson.access_token}`,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({ raw: encodeBase64Url(mime) }),
        },
      );
      if (!sendRes.ok) {
        return {
          delivered: false,
          configured: true,
          provider: 'gmail_api',
          reason: `Gmail API send failed (HTTP ${sendRes.status}).`,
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
