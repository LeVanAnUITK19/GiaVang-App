import { createServer } from 'node:http';
import { createApp } from './app.js';
import { connectDatabase, disconnectDatabase } from './config/database.js';
import { env } from './config/env.js';
import { logger } from './config/logger.js';
import { marketService } from './services/market-service.js';

const connected = await connectDatabase();
(globalThis as Record<string, unknown>).__vangVietDbConnected = connected;
const app = createApp();
const server = createServer(app);
server.requestTimeout = 15_000;
server.headersTimeout = 17_000;
server.listen(env.PORT, '0.0.0.0', () => logger.info({ port: env.PORT }, 'Vàng Việt API listening.'));

if (connected && env.ENABLE_SCHEDULED_JOBS && env.WORLD_GOLD_PROVIDER_ENABLED) {
  void marketService.collect().catch((error: unknown) => logger.error({ errorName: error instanceof Error ? error.name : 'UnknownError' }, 'Initial price collection failed.'));
  const interval = setInterval(() => {
    void marketService.collect().catch((error: unknown) => logger.error({ errorName: error instanceof Error ? error.name : 'UnknownError' }, 'Scheduled collection failed.'));
  }, env.WORLD_GOLD_REFRESH_MINUTES * 60_000);
  interval.unref();
}

let closing = false;
async function shutdown(signal: string): Promise<void> {
  if (closing) return;
  closing = true;
  logger.info({ signal }, 'Graceful shutdown started.');
  server.close(async () => {
    try { await disconnectDatabase(); } catch (error) { logger.error({ errorName: error instanceof Error ? error.name : 'UnknownError' }, 'Database shutdown failed.'); }
    process.exit(0);
  });
  setTimeout(() => process.exit(1), 10_000).unref();
}
process.on('SIGTERM', () => void shutdown('SIGTERM'));
process.on('SIGINT', () => void shutdown('SIGINT'));
