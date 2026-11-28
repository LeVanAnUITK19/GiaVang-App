import { createHmac, timingSafeEqual } from 'node:crypto';
import type { NextFunction, Request, Response } from 'express';
import { env } from '../config/env.js';
import { InstallationModel } from '../models/index.js';
import { failure } from '../utils/responses.js';

declare global { namespace Express { interface Request { installationId?: string } } }

export function tokenHash(token: string): string {
  return createHmac('sha256', env.INSTALLATION_TOKEN_PEPPER).update(token).digest('hex');
}

export async function requireInstallation(req: Request, res: Response, next: NextFunction): Promise<void> {
  if (!env.INSTALLATION_TOKEN_PEPPER) { failure(res, 503, 'AUTH_NOT_CONFIGURED', 'Tính năng này chưa được cấu hình.'); return; }
  const bearer = req.header('authorization')?.match(/^Bearer\s+([A-Za-z0-9_-]{32,})$/i)?.[1];
  if (!bearer) { failure(res, 401, 'UNAUTHORIZED', 'Thiếu thông tin cài đặt ứng dụng.'); return; }
  const installation = await InstallationModel.findOne({ tokenHash: tokenHash(bearer), deletedAt: { $exists: false } }).select('+tokenHash').lean().exec() as ({ _id: unknown } & Record<string, unknown>) | null;
  if (!installation) { failure(res, 401, 'UNAUTHORIZED', 'Thông tin cài đặt không hợp lệ.'); return; }
  req.installationId = String(installation._id);
  await InstallationModel.updateOne({ _id: installation._id }, { $set: { lastSeenAt: new Date() } });
  next();
}

export function requireInternalSecret(req: Request, res: Response, next: NextFunction): void {
  if (!env.INTERNAL_JOB_SECRET) { failure(res, 503, 'JOBS_NOT_CONFIGURED', 'Tác vụ nội bộ chưa được cấu hình.'); return; }
  const provided = Buffer.from(req.header('x-internal-job-secret') ?? '');
  const expected = Buffer.from(env.INTERNAL_JOB_SECRET);
  if (provided.length !== expected.length || !timingSafeEqual(provided, expected)) { failure(res, 401, 'UNAUTHORIZED', 'Không được phép thực hiện tác vụ này.'); return; }
  next();
}
