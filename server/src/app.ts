import Fastify, { type FastifyInstance } from 'fastify';
import { loadServerConfig, type ServerConfig } from './config.ts';
import { createDatabase, type SqlClient } from './db/database.ts';
import { reconcileExistingAccounts } from './db/reconcileAccounts.ts';
import { registerAdminRoutes } from './routes/adminRoutes.ts';
import { registerAuthRoutes } from './routes/authRoutes.ts';
import { registerWorkspaceRoutes } from './routes/workspaceRoutes.ts';
import { MailService } from './services/mailService.ts';

export interface BuiltServer {
  app: FastifyInstance;
  db: SqlClient;
  config: ServerConfig;
  mailService: MailService;
}

export async function buildServer(options: {
  configOverrides?: Partial<ServerConfig>;
  runStartupReconcile?: boolean;
} = {}): Promise<BuiltServer> {
  const config = loadServerConfig(options.configOverrides);
  const db = await createDatabase(config);
  const mailService = new MailService(config);

  if (options.runStartupReconcile !== false) {
    const report = await reconcileExistingAccounts(db, config);
    if (report.status === 'LOCKOUT_PREVENTED') {
      console.warn(`[WTMG startup reconciliation] ${report.message}`);
    }
  }

  const app = Fastify({ logger: false });

  // Strict origin handling — never wildcard '*' on authenticated APIs
  app.addHook('onRequest', async (request, reply) => {
    const origin = request.headers.origin;
    if (origin) {
      const allowed =
        config.allowedCorsOrigins.length === 0 || config.allowedCorsOrigins.includes(origin);
      if (allowed) {
        reply.header('Access-Control-Allow-Origin', origin);
        reply.header('Vary', 'Origin');
        reply.header('Access-Control-Allow-Headers', 'Authorization, Content-Type');
        reply.header('Access-Control-Allow-Methods', 'GET, POST, PATCH, DELETE, OPTIONS');
      }
    }
    if (request.method === 'OPTIONS') {
      return reply.code(204).send();
    }
  });

  // Support HTML form POST on /api/auth/verify-email and /api/admin/approval-links/:token/confirm
  app.addContentTypeParser('application/x-www-form-urlencoded', { parseAs: 'string' }, (_req, body, done) => {
    try {
      const params = new URLSearchParams(body as string);
      done(null, Object.fromEntries(params.entries()));
    } catch (err) {
      done(err as Error, undefined);
    }
  });

  app.get('/api/health', async () => ({
    ok: true,
    dialect: db.dialect,
    mailConfigured: mailService.isConfigured,
    emailProvider: mailService.provider,
  }));

  registerAuthRoutes(app, db, config, mailService);
  registerAdminRoutes(app, db, config, mailService);
  registerWorkspaceRoutes(app, db, config);

  app.addHook('onClose', async () => {
    await db.close();
  });

  return { app, db, config, mailService };
}
