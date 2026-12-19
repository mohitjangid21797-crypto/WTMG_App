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
  reason?: string;
}

export class MailService {
  private readonly config: ServerConfig;
  private readonly transporter: Transporter | null;
  public readonly sentLog: OutboundEmail[] = [];

  constructor(config: ServerConfig) {
    this.config = config;
    if (this.isConfigured) {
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

  get isConfigured(): boolean {
    return Boolean(this.config.smtp.host && this.config.smtp.from);
  }

  async send(email: OutboundEmail): Promise<MailDispatchResult> {
    if (email.to.length === 0) {
      return { delivered: false, configured: this.isConfigured, reason: 'No recipients' };
    }
    this.sentLog.push(email);
    if (!this.transporter) {
      return {
        delivered: false,
        configured: false,
        reason: 'SMTP_HOST or MAIL_FROM not configured',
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
      return { delivered: true, configured: true };
    } catch (err) {
      return {
        delivered: false,
        configured: true,
        reason: err instanceof Error ? err.message : 'SMTP delivery failed',
      };
    }
  }
}
