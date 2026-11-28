import mongoose from 'mongoose';
import { env } from './env.js';
import { logger } from './logger.js';

export async function connectDatabase(): Promise<boolean> {
  if (!env.MONGODB_URI) {
    logger.warn('MongoDB is not configured; the API will start in read-only unavailable mode.');
    return false;
  }
  await mongoose.connect(env.MONGODB_URI, { dbName: env.MONGODB_DB_NAME, serverSelectionTimeoutMS: 8000, maxPoolSize: 10, autoIndex: env.NODE_ENV !== 'production' });
  logger.info('MongoDB connection established.');
  return true;
}

export async function disconnectDatabase(): Promise<void> {
  await mongoose.disconnect();
}
