import 'dotenv/config';
import { z } from 'zod';

const bool = z.enum(['true', 'false']).default('false').transform((v) => v === 'true');
const schema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().int().min(1).max(65535).default(3000),
  LOG_LEVEL: z.enum(['fatal', 'error', 'warn', 'info', 'debug', 'trace', 'silent']).default('info'),
  MONGODB_URI: z.string().default(''),
  MONGODB_DB_NAME: z.string().default('vang_viet'),
  INTERNAL_JOB_SECRET: z.string().default(''),
  INSTALLATION_TOKEN_PEPPER: z.string().default(''),
  CACHE_TTL_SECONDS: z.coerce.number().int().min(5).max(3600).default(120),
  PRICE_STALE_AFTER_MINUTES: z.coerce.number().int().min(1).max(10080).default(360),
  ENABLE_SCHEDULED_JOBS: bool,
  ENABLE_DEMO_DATA: bool,
  WORLD_GOLD_PROVIDER_ENABLED: bool,
  WORLD_GOLD_API_KEY: z.string().default(''),
  WORLD_GOLD_REFRESH_MINUTES: z.coerce.number().int().min(60).max(1440).default(300),
  NIPHSO_GOLD_PROVIDER_ENABLED: bool,
  NIPHSO_GOLD_API_KEY: z.string().default(''),
  NIPHSO_GOLD_REFRESH_MINUTES: z.coerce.number().int().min(30).max(1440).default(60),
  CORS_ALLOWED_ORIGINS: z.string().default(''),
  PRIVACY_POLICY_URL: z.string().default(''),
  SUPPORT_EMAIL: z.string().default(''),
});

const parsed = schema.safeParse(process.env);
if (!parsed.success) {
  throw new Error(`Invalid environment configuration: ${parsed.error.issues.map((i) => i.path.join('.') + ' ' + i.message).join('; ')}`);
}

export const env = parsed.data;
if (env.NODE_ENV === 'production' && !env.MONGODB_URI) throw new Error('MONGODB_URI is required in production.');
if (env.NODE_ENV === 'production' && env.ENABLE_DEMO_DATA) throw new Error('ENABLE_DEMO_DATA must be false in production.');
