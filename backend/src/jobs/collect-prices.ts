import { connectDatabase, disconnectDatabase } from '../config/database.js';
import { logger } from '../config/logger.js';
import { marketService } from '../services/market-service.js';

try {
  const connected = await connectDatabase();
  if (!connected) throw new Error('MONGODB_URI is required to persist collected prices.');
  const result = await marketService.collect();
  logger.info(result, 'Price collection completed.');
} catch (error) {
  logger.error({ errorName: error instanceof Error ? error.name : 'UnknownError' }, 'Price collection did not complete.');
  process.exitCode = 1;
} finally {
  await disconnectDatabase();
}
