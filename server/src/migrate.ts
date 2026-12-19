import { loadServerConfig } from './config.ts';
import { createDatabase } from './db/database.ts';
import { reconcileExistingAccounts } from './db/reconcileAccounts.ts';

async function main() {
  const dryRun = process.argv.includes('--dry-run');
  const config = loadServerConfig();
  const db = await createDatabase(config);
  try {
    const report = await reconcileExistingAccounts(db, config, { dryRun });
    console.log(JSON.stringify(report, null, 2));
    if (report.status === 'LOCKOUT_PREVENTED') {
      process.exitCode = 2;
    }
  } finally {
    await db.close();
  }
}

main().catch((err) => {
  console.error('Migration failed:', err);
  process.exit(1);
});
