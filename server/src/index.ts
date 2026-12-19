import { buildServer } from './app.ts';

async function main() {
  const { app, config, db, mailService } = await buildServer();
  await app.listen({ port: config.port, host: '0.0.0.0' });
  console.log(
    `WTMG server listening on http://0.0.0.0:${config.port} (db=${db.dialect}, mailConfigured=${mailService.isConfigured})`,
  );
}

main().catch((err) => {
  console.error('Failed to start WTMG server:', err);
  process.exit(1);
});
