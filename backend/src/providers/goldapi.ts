import { env } from '../config/env.js';
import { logger } from '../config/logger.js';

export type NormalizedQuote = {
  productId: string;
  name: string;
  brand: string;
  category: string;
  region: string;
  currency: string;
  unit: string;
  spotPrice: number;
  buyPriceVndPerLuong?: number;
  sellPriceVndPerLuong?: number;
  sourceId: string;
  sourceUrl: string;
  providerTimestamp?: Date;
  collectedAt: Date;
  changeVnd?: number;
};

type GoldApiResponse = { metal?: unknown; currency?: unknown; price?: unknown; timestamp?: unknown; datetime?: unknown; unit?: unknown };

export function normalizeGoldApiResponse(rawValue: unknown, collectedAt = new Date()): NormalizedQuote {
  const raw = rawValue && typeof rawValue === 'object' ? rawValue as GoldApiResponse : {};
  if (raw.metal !== 'XAU' || raw.currency !== 'VND' || typeof raw.price !== 'number' || !Number.isFinite(raw.price) || raw.price <= 0) {
    throw new Error('PROVIDER_INVALID_RESPONSE');
  }
  const timestamp = typeof raw.timestamp === 'number' && Number.isFinite(raw.timestamp)
    ? new Date(raw.timestamp * 1000)
    : typeof raw.datetime === 'string'
    ? new Date(raw.datetime)
    : undefined;
  return {
    productId: 'world-xau-vnd',
    name: 'Vàng thế giới XAU/VND',
    brand: 'GoldAPI.io',
    category: 'Vàng thế giới',
    region: 'international',
    currency: 'VND',
    unit: typeof raw.unit === 'string' ? raw.unit : 'troy_ounce',
    spotPrice: Math.round(raw.price),
    sourceId: 'goldapi-xau-vnd',
    sourceUrl: 'https://www.goldapi.io/api/XAU/VND',
    collectedAt,
    ...(timestamp && !Number.isNaN(timestamp.getTime()) ? { providerTimestamp: timestamp } : {}),
  };
}

export class GoldApiProvider {
  readonly providerId = 'goldapi-xau-vnd';
  readonly sourceUrl = 'https://www.goldapi.io/api/XAU/VND';

  get enabled(): boolean { return env.WORLD_GOLD_PROVIDER_ENABLED && env.WORLD_GOLD_API_KEY.length > 0; }

  async fetchLatestPrices(): Promise<NormalizedQuote[]> {
    if (!this.enabled) return [];
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), 10_000);
    const started = Date.now();
    try {
      const response = await fetch(this.sourceUrl, { headers: { 'x-access-token': env.WORLD_GOLD_API_KEY, accept: 'application/json' }, signal: controller.signal });
      if (!response.ok) throw new Error(`PROVIDER_HTTP_${response.status}`);
      const quote = normalizeGoldApiResponse(await response.json());
      await this.recordHealth('healthy', Date.now() - started);
      return [quote];
    } catch (error) {
      const code = error instanceof Error && error.message.startsWith('PROVIDER_') ? error.message : error instanceof Error && error.name === 'AbortError' ? 'PROVIDER_TIMEOUT' : 'PROVIDER_REQUEST_FAILED';
      await this.recordHealth('failed', Date.now() - started, code);
      logger.warn({ providerId: this.providerId, errorCode: code }, 'GoldAPI provider request failed.');
      throw new Error(code);
    } finally {
      clearTimeout(timeout);
    }
  }

  async healthCheck(): Promise<{ providerId: string; enabled: boolean; status: string }> {
    return { providerId: this.providerId, enabled: this.enabled, status: this.enabled ? 'configured' : 'disabled' };
  }

  private async recordHealth(status: 'healthy' | 'failed', duration: number, code?: string): Promise<void> {
    const { ProviderStatusModel } = await import('../models/index.js');
    await ProviderStatusModel.updateOne({ providerId: this.providerId }, {
      $set: { enabled: this.enabled, status, lastDurationMs: duration, ...(status === 'healthy' ? { lastSuccessAt: new Date() } : { lastFailureAt: new Date(), lastErrorCode: code }) },
    }, { upsert: true });
  }
}

export const goldApiProvider = new GoldApiProvider();
