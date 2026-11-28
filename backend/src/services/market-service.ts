import { env } from '../config/env.js';
import { logger } from '../config/logger.js';
import { GoldProductModel, LatestPriceModel, PriceHistoryModel, ProviderStatusModel, JobRunModel, DailyAggregateModel, type ProductDocument, type QuoteDocument } from '../models/index.js';
import { goldApiProvider, type NormalizedQuote } from '../providers/goldapi.js';
import { nhipSoGoldProvider } from '../providers/nhipso.js';
import { cache } from '../utils/cache.js';

function isStale(date?: Date | null): boolean {
  return !date || Date.now() - new Date(date).getTime() > env.PRICE_STALE_AFTER_MINUTES * 60_000;
}

export function quoteDto(quote: QuoteDocument) {
  return {
    productId: quote.productId,
    buyPriceVndPerLuong: quote.buyPriceVndPerLuong ?? null,
    sellPriceVndPerLuong: quote.sellPriceVndPerLuong ?? null,
    spotPrice: quote.spotPrice ?? null,
    currency: quote.currency,
    unit: quote.unit,
    changeVnd: quote.changeVnd ?? null,
    sourceId: quote.sourceId,
    sourceUrl: quote.sourceUrl,
    providerTimestamp: quote.providerTimestamp?.toISOString() ?? null,
    collectedAt: quote.collectedAt.toISOString(),
    region: quote.region,
  };
}

export const marketService = {
  async collect(providerIds: string[] = []): Promise<{ collected: number; providers: string[] }> {
    const startedAt = new Date();
    const job = await JobRunModel.create({ jobName: 'collect-prices', status: 'running', startedAt });
    let collected = 0;
    const providers: string[] = [];
    const errors: string[] = [];
    for (const provider of [goldApiProvider, nhipSoGoldProvider]) {
      if (!provider.enabled || (providerIds.length > 0 && !providerIds.includes(provider.providerId))) continue;
      providers.push(provider.providerId);
      try {
        const quotes = await provider.fetchLatestPrices();
        for (const quote of quotes) {
          await this.persistQuote(quote);
          collected++;
        }
      } catch (error) {
        errors.push(error instanceof Error ? error.message : 'PROVIDER_FAILED');
      }
    }
    await job.updateOne({ status: errors.length ? collected ? 'partial' : 'failed' : providers.length ? 'succeeded' : 'skipped', finishedAt: new Date(), resultCount: collected, ...(errors.length ? { safeErrorCode: errors[0] } : {}) });
    return { collected, providers };
  },

  async persistQuote(quote: NormalizedQuote): Promise<void> {
    if (!Number.isFinite(quote.spotPrice) || quote.spotPrice <= 0) throw new Error('INVALID_PRICE');
    await GoldProductModel.updateOne({ productId: quote.productId }, { $set: { productId: quote.productId, name: quote.name, brand: quote.brand, category: quote.category, region: quote.region, currency: quote.currency, unit: quote.unit, enabled: true } }, { upsert: true, runValidators: true });
    const old = await LatestPriceModel.findOne({ productId: quote.productId }).sort({ collectedAt: -1 }).lean().exec() as (QuoteDocument & { _id: unknown }) | null;
    const changeVnd = old?.spotPrice ? quote.spotPrice - old.spotPrice : undefined;
    const doc = await LatestPriceModel.create({
      productId: quote.productId,
      ...(quote.buyPriceVndPerLuong === undefined ? {} : { buyPriceVndPerLuong: quote.buyPriceVndPerLuong }),
      ...(quote.sellPriceVndPerLuong === undefined ? {} : { sellPriceVndPerLuong: quote.sellPriceVndPerLuong }),
      spotPrice: quote.spotPrice,
      currency: quote.currency,
      unit: quote.unit,
      sourceId: quote.sourceId,
      sourceUrl: quote.sourceUrl,
      providerTimestamp: quote.providerTimestamp,
      collectedAt: quote.collectedAt,
      region: quote.region,
      ...(changeVnd === undefined ? {} : { changeVnd }),
    });
    await PriceHistoryModel.create({
      productId: quote.productId,
      ...(quote.buyPriceVndPerLuong === undefined ? {} : { buyPriceVndPerLuong: quote.buyPriceVndPerLuong }),
      ...(quote.sellPriceVndPerLuong === undefined ? {} : { sellPriceVndPerLuong: quote.sellPriceVndPerLuong }),
      price: quote.spotPrice,
      currency: quote.currency,
      unit: quote.unit,
      sourceId: quote.sourceId,
      observedAt: quote.providerTimestamp ?? quote.collectedAt,
      granularity: 'raw',
    });
    cache.clear('prices');
    logger.info({ productId: quote.productId, sourceId: quote.sourceId, quoteId: doc.id }, 'Market price stored.');
  },

  async latestPrices(filter: Record<string, unknown> = {}) {
    const cached = cache.get<{ items: unknown[]; stale: boolean; updatedAt: string | null }>('prices');
    if (cached && Object.keys(filter).length === 0) return cached;
    const [products, quotes] = await Promise.all([
      GoldProductModel.find({ enabled: true, ...filter }).sort({ brand: 1, name: 1 }).lean().exec() as unknown as Promise<ProductDocument[]>,
      LatestPriceModel.aggregate([{ $sort: { collectedAt: -1 } }, { $group: { _id: '$productId', quote: { $first: '$$ROOT' } } }]).exec() as Promise<Array<{ _id: string; quote: QuoteDocument }>>,
    ]);
    const quoteByProduct = new Map<string, QuoteDocument>(quotes.map((item) => [String(item._id), item.quote]));
    const items = products.map((product: ProductDocument) => {
      const quote = quoteByProduct.get(product.productId);
      return { product: { productId: product.productId, name: product.name, brand: product.brand, category: product.category, region: product.region, currency: product.currency, unit: product.unit }, price: quote ? quoteDto(quote) : null };
    });
    const dates = quotes.map((item) => new Date(item.quote.collectedAt).getTime()).filter(Number.isFinite);
    const latest = dates.length ? new Date(Math.max(...dates)) : null;
    const result = { items, stale: isStale(latest), updatedAt: latest?.toISOString() ?? null };
    if (Object.keys(filter).length === 0) cache.set('prices', result, env.CACHE_TTL_SECONDS);
    return result;
  },

  async products(query: Record<string, unknown> = {}) { return GoldProductModel.find({ enabled: true, ...query }).sort({ brand: 1, name: 1 }).lean().exec() as unknown as Promise<ProductDocument[]>; },
  async product(productId: string) { return GoldProductModel.findOne({ productId, enabled: true }).lean().exec() as Promise<ProductDocument | null>; },
  async history(productId: string, from: Date, to: Date, limit: number) {
    return PriceHistoryModel.find({ productId, observedAt: { $gte: from, $lte: to } }).sort({ observedAt: -1 }).limit(limit).lean();
  },
  async quote(productId: string) { return LatestPriceModel.findOne({ productId }).sort({ collectedAt: -1 }).lean().exec() as Promise<QuoteDocument | null>; },
  async statistics(productId: string, from: Date, to: Date) {
    const history = await PriceHistoryModel.aggregate([{ $match: { productId, observedAt: { $gte: from, $lte: to }, price: { $gt: 0 } } }, { $group: { _id: null, high: { $max: '$price' }, low: { $min: '$price' }, average: { $avg: '$price' }, count: { $sum: 1 }, first: { $min: '$observedAt' }, last: { $max: '$observedAt' } } }]);
    return history[0] ?? null;
  },
  async aggregateDailyHistory(daysBack = 90) {
    const days = await PriceHistoryModel.aggregate([
      { $match: { granularity: 'raw', observedAt: { $gte: new Date(Date.now() - daysBack * 86400_000) }, price: { $gt: 0 } } },
      { $sort: { observedAt: 1 } },
      { $group: { _id: { productId: '$productId', day: { $dateTrunc: { date: '$observedAt', unit: 'day', timezone: 'UTC' } } }, open: { $first: '$price' }, high: { $max: '$price' }, low: { $min: '$price' }, close: { $last: '$price' }, sampleCount: { $sum: 1 }, sourceId: { $last: '$sourceId' } } },
    ]);
    if (days.length) {
      await DailyAggregateModel.bulkWrite(days.map((day) => ({
        updateOne: {
          filter: { productId: day._id.productId, day: day._id.day },
          update: { $set: { productId: day._id.productId, day: day._id.day, open: day.open, high: day.high, low: day.low, close: day.close, sampleCount: day.sampleCount, sourceId: day.sourceId } },
          upsert: true,
        },
      })), { ordered: false });
    }
    return { aggregated: days.length, lookbackDays: daysBack };
  },
  async providerStatuses() { return ProviderStatusModel.find().select('-_id providerId enabled status lastSuccessAt lastFailureAt lastErrorCode lastDurationMs updatedAt').lean(); },
};
