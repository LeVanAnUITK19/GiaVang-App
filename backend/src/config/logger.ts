import pino from 'pino';
import { env } from './env.js';

export const logger = pino({
  level: env.LOG_LEVEL,
  redact: { paths: ['req.headers.authorization', 'req.headers.cookie', 'apiKey', 'token', 'password', 'MONGODB_URI'], censor: '[REDACTED]' },
  base: { service: 'vang-viet-api', environment: env.NODE_ENV },
});
