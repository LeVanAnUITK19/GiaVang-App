import type { Response } from 'express';

export function success<T>(res: Response, data: T, meta: Record<string, unknown> = {}, status = 200): void {
  res.status(status).json({ success: true, data, meta: { updatedAt: new Date().toISOString(), isStale: false, ...meta } });
}

export function failure(res: Response, status: number, code: string, message: string): void {
  res.status(status).json({ success: false, error: { code, message } });
}
