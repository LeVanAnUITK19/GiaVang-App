import { env } from '../config/env.js';
import { logger } from '../config/logger.js';
import { ProviderStatusModel } from '../models/index.js';
import type { NormalizedQuote } from './goldapi.js';

type JsonRecord = Record<string, unknown>;
type GoldType = {
  id: string;
  name: string;
  unitLabel: string;
  sourceCode: string;
  sourceName: string;
  sourceUrl: string;
};

const apiBase = 'https://api.nhipso.vn/v1';
const maxWatchlistItems = 6;
const catalogCacheMs = 6 * 60 * 60_000;
let cachedTypes: { expiresAt: number; types: GoldType[] } | undefined;

function record(value: unknown): JsonRecord | undefined {
  return value !== null && typeof value === 'object' && !Array.isArray(value)
    ? value as JsonRecord
    : undefined;
}

function nonEmptyString(value: unknown): string | undefined {
  return typeof value === 'string' && value.trim() ? value.trim() : undefined;
}

function normalizedText(value: string): string {
  return value.toLocaleLowerCase('vi-VN').normalize('NFD').replace(/[\u0300-\u036f]/g, '');
}

function dataRows(value: unknown): unknown[] {
  const root = record(value);
  const data = root?.data;
  if (Array.isArray(data)) return data;
  const dataRecord = record(data);
  for (const key of ['items', 'types', 'results']) {
    const rows = dataRecord?.[key];
    if (Array.isArray(rows)) return rows;
  }
  for (const key of ['items', 'types', 'results']) {
    const rows = root?.[key];
    if (Array.isArray(rows)) return rows;
  }
  return [];
}

function sourceName(row: JsonRecord): { code: string; name: string; url: string } {
  const source = record(row.source) ?? {};
  return {
    code: nonEmptyString(source.code)?.toUpperCase() ?? nonEmptyString(source.slug)?.toUpperCase() ?? 'GOLD',
    name: nonEmptyString(source.name) ?? nonEmptyString(source.code) ?? 'Vàng Việt Nam',
    url: nonEmptyString(source.url) ?? 'https://nhipso.vn/tien-ich/gia-vang',
  };
}

function parseCatalog(value: unknown): GoldType[] {
  const rows = dataRows(value);
  const types: GoldType[] = [];
  for (const valueRow of rows) {
    const row = record(valueRow);
    if (!row) continue;
    const id = row.id === undefined || row.id === null ? undefined : String(row.id);
    const name = nonEmptyString(row.name);
    if (!id || !name) continue;
    const source = sourceName(row);
    const nestedType = record(row.type);
    types.push({
      id,
      name,
      unitLabel: nonEmptyString(row.unitLabel) ?? nonEmptyString(nestedType?.unitLabel) ?? nonEmptyString(record(row.source)?.unitLabel) ?? 'VNĐ/lượng',
      sourceCode: source.code,
      sourceName: source.name,
      sourceUrl: source.url,
    });
  }
  if (!types.length) throw new Error('NIPHSO_EMPTY_GOLD_TYPES');
  return types;
}

function rowsFromWatchlist(value: unknown): Array<{ id: string; quote: JsonRecord }> {
  const rows = dataRows(value);
  return rows.flatMap((valueRow) => {
    const row = record(valueRow);
    const quote = record(row?.data);
    const domain = nonEmptyString(row?.domain);
    const itemKey = row?.itemKey;
    const id = itemKey === undefined || itemKey === null
      ? quote?.id === undefined || quote.id === null ? undefined : String(quote.id)
      : String(itemKey);
    return quote && id && (!domain || domain === 'gold') ? [{ id, quote }] : [];
  });
}

function toVndPerLuong(value: unknown, unitLabel: string): number | undefined {
  if (typeof value !== 'number' || !Number.isFinite(value) || value <= 0) return undefined;
  const unit = normalizedText(unitLabel);
  const multiplier = /(?:\/|per\s*)chi\b/.test(unit) ? 10
    : /(?:\/|per\s*)gram\b|(?:\/|per\s*)g\b/.test(unit) ? 37.5
    : 1;
  return Math.round(value * multiplier);
}

function parseProviderTimestamp(value: unknown): Date | undefined {
  if (typeof value !== 'string' && typeof value !== 'number') return undefined;
  const date = new Date(value);
  return Number.isNaN(date.getTime()) ? undefined : date;
}

function normalizedBrand(code: string, name: string): string {
  const value = `${code} ${name}`.toLocaleLowerCase('vi-VN');
  if (value.includes('sjc')) return 'SJC';
  if (value.includes('doji')) return 'DOJI';
  if (value.includes('pnj')) return 'PNJ';
  if (value.includes('btmc') || value.includes('bảo tín minh châu')) return 'BTMC';
  if (value.includes('btmh') || value.includes('bảo tín mạnh hải')) return 'Bảo Tín Mạnh Hải';
  if (value.includes('phuquy') || value.includes('phú quý')) return 'Phú Quý';
  if (value.includes('mihong') || value.includes('mi hồng')) return 'Mi Hồng';
  if (value.includes('ngoctham') || value.includes('ngọc thẩm')) return 'Ngọc Thẩm';
  if (value.includes('kitco')) return 'Kitco';
  return name;
}

function productCategory(name: string): string {
  const normalized = normalizedText(name);
  return normalized.includes('nhan') || normalized.includes('ring')
    ? 'Vàng nhẫn 9999'
    : normalized.includes('mieng') || normalized.includes('bar') || (normalized.includes('sjc') && !normalized.includes('nu trang'))
      ? 'Vàng miếng'
      : 'Vàng';
}

function productId(type: GoldType, name: string, brand: string): string {
  const text = normalizedText(name);
  const isOneLuong = /(?:^|[^a-z0-9])1\s*(?:luong|l|tael|oz)(?:$|[^a-z0-9])/.test(text);
  const isOneChi = /(?:^|[^a-z0-9])1\s*chi(?:$|[^a-z0-9])/.test(text);
  const category = productCategory(name);
  if (brand === 'SJC' && isOneLuong && category === 'Vàng miếng') return 'sjc-bar';
  if (brand === 'SJC' && (isOneLuong || isOneChi) && category === 'Vàng nhẫn 9999') return 'sjc-ring';
  if (brand === 'DOJI' && isOneLuong && category === 'Vàng miếng') return 'doji-bar';
  if (brand === 'PNJ' && isOneLuong && category === 'Vàng miếng') return 'pnj-bar';
  if (brand === 'BTMC' && (isOneLuong || text.includes('vrtl')) && category === 'Vàng miếng') return 'btmc-bar';
  if (brand === 'Phú Quý' && category === 'Vàng nhẫn 9999') return 'phuquy-ring';
  const safeId = type.id.replace(/[^a-zA-Z0-9_-]/g, '-');
  return `nhipso-gold-${safeId}`;
}

function normalizeQuote(type: GoldType, raw: JsonRecord, collectedAt: Date): NormalizedQuote | undefined {
  const name = nonEmptyString(raw.name) ?? type.name;
  const brand = normalizedBrand(type.sourceCode, type.sourceName);
  const unitLabel = nonEmptyString(raw.unitLabel) ?? type.unitLabel;
  const buy = toVndPerLuong(raw.buy, unitLabel);
  const sell = toVndPerLuong(raw.sell, unitLabel);
  if (!buy || !sell) return undefined;
  const timestamp = parseProviderTimestamp(raw.updatedAt);
  const changeValue = typeof raw.sellChangeSinceUpdate === 'number'
    ? raw.sellChangeSinceUpdate
    : typeof raw.sellChange === 'number' ? raw.sellChange : undefined;
  const changeVnd = changeValue === undefined ? undefined : toVndPerLuong(changeValue, unitLabel);
  return {
    productId: productId(type, name, brand),
    name,
    brand,
    category: productCategory(name),
    region: 'national',
    currency: 'VND',
    unit: 'lượng',
    spotPrice: sell,
    buyPriceVndPerLuong: buy,
    sellPriceVndPerLuong: sell,
    sourceId: `Nhịp Số · ${brand}`,
    sourceUrl: type.sourceUrl,
    collectedAt,
    ...(timestamp ? { providerTimestamp: timestamp } : {}),
    ...(changeVnd === undefined ? {} : { changeVnd }),
  };
}

export class NhipSoGoldProvider {
  readonly providerId = 'nhipso-gold';

  get enabled(): boolean { return env.NIPHSO_GOLD_PROVIDER_ENABLED && env.NIPHSO_GOLD_API_KEY.length > 0; }

  async fetchLatestPrices(): Promise<NormalizedQuote[]> {
    if (!this.enabled) return [];
    const started = Date.now();
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), 12_000);
    try {
      const types = (await this.fetchTypes(controller.signal))
        .filter((type) => normalizedBrand(type.sourceCode, type.sourceName) !== 'Kitco');
      const typeById = new Map(types.map((type) => [type.id, type]));
      const quotes: NormalizedQuote[] = [];
      for (let index = 0; index < types.length; index += maxWatchlistItems) {
        const batch = types.slice(index, index + maxWatchlistItems);
        const items = batch.map((type) => `gold:${type.id}`).join(',');
        const url = new URL(`${apiBase}/watchlist`);
        url.searchParams.set('items', items);
        const response = await this.request(url, controller.signal);
        for (const entry of rowsFromWatchlist(response)) {
          const id = entry.id.replace(/^gold:/, '');
          const type = typeById.get(id);
          if (!type) continue;
          const quote = normalizeQuote(type, entry.quote, new Date());
          if (quote) quotes.push(quote);
        }
      }
      if (!quotes.length) throw new Error('NIPHSO_NO_VALID_QUOTES');
      await this.recordHealth('healthy', Date.now() - started);
      return quotes;
    } catch (error) {
      const code = error instanceof Error && error.message.startsWith('NIPHSO_')
        ? error.message
        : error instanceof Error && error.name === 'AbortError'
          ? 'NIPHSO_TIMEOUT'
          : 'NIPHSO_REQUEST_FAILED';
      await this.recordHealth('failed', Date.now() - started, code);
      logger.warn({ providerId: this.providerId, errorCode: code }, 'Nhịp Số price collection failed.');
      throw new Error(code);
    } finally {
      clearTimeout(timeout);
    }
  }

  async healthCheck(): Promise<{ providerId: string; enabled: boolean; status: string }> {
    return { providerId: this.providerId, enabled: this.enabled, status: this.enabled ? 'configured' : 'disabled' };
  }

  private async fetchTypes(signal: AbortSignal): Promise<GoldType[]> {
    if (cachedTypes && cachedTypes.expiresAt > Date.now()) return cachedTypes.types;
    const response = await this.request(new URL(`${apiBase}/gold/types`), signal);
    const types = parseCatalog(response);
    cachedTypes = { types, expiresAt: Date.now() + catalogCacheMs };
    return types;
  }

  private async request(url: URL, signal: AbortSignal): Promise<unknown> {
    const response = await fetch(url, { headers: { 'x-api-key': env.NIPHSO_GOLD_API_KEY, accept: 'application/json' }, signal });
    if (!response.ok) {
      if (response.status === 401) throw new Error('NIPHSO_UNAUTHORIZED');
      if (response.status === 403) throw new Error('NIPHSO_PLAN_NOT_ALLOWED');
      if (response.status === 429) throw new Error('NIPHSO_QUOTA_OR_RATE_LIMIT');
      throw new Error(`NIPHSO_HTTP_${response.status}`);
    }
    try { return await response.json() as unknown; }
    catch { throw new Error('NIPHSO_INVALID_JSON'); }
  }

  private async recordHealth(status: 'healthy' | 'failed', duration: number, code?: string): Promise<void> {
    await ProviderStatusModel.updateOne({ providerId: this.providerId }, {
      $set: { enabled: this.enabled, status, lastDurationMs: duration, ...(status === 'healthy' ? { lastSuccessAt: new Date() } : { lastFailureAt: new Date(), lastErrorCode: code }) },
    }, { upsert: true });
  }
}

export const nhipSoGoldProvider = new NhipSoGoldProvider();
