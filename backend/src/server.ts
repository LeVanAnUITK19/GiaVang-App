import { createServer } from 'node:http';
import { createApp } from './app.js';
import { connectDatabase, disconnectDatabase } from './config/database.js';
import { env } from './config/env.js';
import { logger } from './config/logger.js';
import { goldApiProvider } from './providers/goldapi.js';
import { nhipSoGoldProvider } from './providers/nhipso.js';
import { marketService } from './services/market-service.js';

const connected = await connectDatabase();
(globalThis as Record<string, unknown>).__vangVietDbConnected = connected;
const app = createApp();
const server = createServer(app);
server.requestTimeout = 15_000;
server.headersTimeout = 17_000;
server.listen(env.PORT, '0.0.0.0', () => logger.info({ port: env.PORT }, 'Vàng Việt API listening.'));

if (connected && env.ENABLE_SCHEDULED_JOBS) {
  const schedules = [
    { providerId: goldApiProvider.providerId, enabled: goldApiProvider.enabled, minutes: env.WORLD_GOLD_REFRESH_MINUTES },
    { providerId: nhipSoGoldProvider.providerId, enabled: nhipSoGoldProvider.enabled, minutes: env.NIPHSO_GOLD_REFRESH_MINUTES },
  ].filter((schedule) => schedule.enabled);
  if (schedules.length) {
    void marketService.collect(schedules.map((schedule) => schedule.providerId)).catch((error: unknown) => logger.error({ errorName: error instanceof Error ? error.name : 'UnknownError' }, 'Initial price collection failed.'));
    for (const schedule of schedules) {
      const interval = setInterval(() => {
        void marketService.collect([schedule.providerId]).catch((error: unknown) => logger.error({ errorName: error instanceof Error ? error.name : 'UnknownError' }, 'Scheduled price collection failed.'));
      }, schedule.minutes * 60_000);
      interval.unref();
    }
  }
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
