import { randomBytes } from 'node:crypto';
import { Router } from 'express';
import { z } from 'zod';
import { env } from '../config/env.js';
import { logger } from '../config/logger.js';
import { requireInstallation, requireInternalSecret, tokenHash } from '../middleware/auth.js';
import { GoldProductModel, InstallationModel, LatestPriceModel, PriceAlertModel, PriceHistoryModel, ProviderStatusModel } from '../models/index.js';
import { goldApiProvider } from '../providers/goldapi.js';
import { nhipSoGoldProvider } from '../providers/nhipso.js';
import { marketService, quoteDto } from '../services/market-service.js';
import { failure, success } from '../utils/responses.js';

export const api = Router();
const idSchema = z.string().trim().min(1).max(100).regex(/^[a-zA-Z0-9_-]+$/);
const rangeSchema = z.object({ from: z.coerce.date().optional(), to: z.coerce.date().optional(), days: z.coerce.number().int().min(1).max(3650).optional(), limit: z.coerce.number().int().min(1).max(5000).default(500) }).strict();
const installationSchema = z.object({ platform: z.enum(['android', 'ios', 'unknown']).default('unknown'), appVersion: z.string().trim().max(40).optional() }).strict();
const alertCreateSchema = z.object({ productId: idSchema, direction: z.enum(['above', 'below']), targetPrice: z.number().int().positive().max(10_000_000_000) }).strict();
const alertPatchSchema = z.object({ direction: z.enum(['above', 'below']).optional(), targetPrice: z.number().int().positive().max(10_000_000_000).optional(), enabled: z.boolean().optional() }).strict().refine((v) => Object.keys(v).length > 0);

function parseRange(input: unknown) {
  const parsed = rangeSchema.safeParse(input);
  if (!parsed.success) return { error: parsed.error } as const;
  const to = parsed.data.to ?? new Date();
  const from = parsed.data.from ?? new Date(to.getTime() - (parsed.data.days ?? 30) * 86400_000);
  if (from > to || to.getTime() - from.getTime() > 3650 * 86400_000) return { error: new Error('Invalid date range') } as const;
  return { value: { from, to, limit: parsed.data.limit } } as const;
}

api.get('/config', (_req, res) => success(res, { appName: 'Vàng Việt', apiVersion: 'v1', worldGoldProviderConfigured: env.WORLD_GOLD_PROVIDER_ENABLED && env.WORLD_GOLD_API_KEY.length > 0, domesticGoldProviderConfigured: nhipSoGoldProvider.enabled, demoDataEnabled: false, privacyPolicyUrl: env.PRIVACY_POLICY_URL || null, supportEmail: env.SUPPORT_EMAIL || null, disclaimer: 'Giá vàng tham khảo, có thể chậm hoặc khác với giá giao dịch thực tế.' }));

api.get('/sources/status', async (_req, res) => {
  try {
    const stored = await marketService.providerStatuses() as Array<Record<string, unknown>>;
    const known = [...stored];
    const providers = await Promise.all([goldApiProvider.healthCheck(), nhipSoGoldProvider.healthCheck()]);
    for (const provider of providers) {
      if (!known.some((item) => item.providerId === provider.providerId)) known.push({ providerId: provider.providerId, enabled: provider.enabled, status: provider.status, lastSuccessAt: null, lastFailureAt: null, lastErrorCode: null });
    }
    for (const providerId of ['sjc-official', 'pnj', 'doji', 'btmc', 'phuquy', 'usd-vnd']) {
      if (!known.some((item) => item.providerId === providerId)) known.push({ providerId, enabled: false, status: 'disabled', lastSuccessAt: null, lastFailureAt: null, lastErrorCode: null });
    }
    success(res, known);
  } catch { success(res, [{ providerId: goldApiProvider.providerId, enabled: goldApiProvider.enabled, status: goldApiProvider.enabled ? 'configured' : 'disabled' }, { providerId: nhipSoGoldProvider.providerId, enabled: nhipSoGoldProvider.enabled, status: nhipSoGoldProvider.enabled ? 'configured' : 'disabled' }]); }
});

api.get('/market/overview', async (_req, res) => {
  const result = await marketService.latestPrices();
  success(res, { prices: result.items, sources: await marketService.providerStatuses() }, { updatedAt: result.updatedAt, isStale: result.stale });
});

api.get('/gold/products', async (req, res) => {
  const querySchema = z.object({ brand: z.string().trim().max(80).optional(), category: z.string().trim().max(60).optional(), region: z.string().trim().max(80).optional(), search: z.string().trim().max(100).optional() }).strict();
  const parsed = querySchema.safeParse(req.query);
  if (!parsed.success) { failure(res, 400, 'VALIDATION_ERROR', 'Bộ lọc sản phẩm không hợp lệ.'); return; }
  const filter: Record<string, unknown> = {};
  for (const key of ['brand', 'category', 'region'] as const) if (parsed.data[key]) filter[key] = parsed.data[key];
  if (parsed.data.search) filter.$or = [{ name: { $regex: escapeRegex(parsed.data.search), $options: 'i' } }, { brand: { $regex: escapeRegex(parsed.data.search), $options: 'i' } }];
  const items = await marketService.products(filter);
  success(res, items.map((p) => ({ productId: p.productId, name: p.name, brand: p.brand, category: p.category, purity: p.purity ?? null, region: p.region, currency: p.currency, unit: p.unit })));
});

api.get('/gold/products/:productId', async (req, res) => {
  const parsed = idSchema.safeParse(req.params.productId);
  if (!parsed.success) { failure(res, 400, 'VALIDATION_ERROR', 'Mã sản phẩm không hợp lệ.'); return; }
  const [product, quote] = await Promise.all([marketService.product(parsed.data), marketService.quote(parsed.data)]);
  if (!product) { failure(res, 404, 'NOT_FOUND', 'Không tìm thấy sản phẩm.'); return; }
  success(res, { product: { productId: product.productId, name: product.name, brand: product.brand, category: product.category, purity: product.purity ?? null, region: product.region, currency: product.currency, unit: product.unit }, price: quote ? quoteDto(quote) : null }, { isStale: !quote || Date.now() - quote.collectedAt.getTime() > env.PRICE_STALE_AFTER_MINUTES * 60_000, updatedAt: quote?.collectedAt.toISOString() ?? null });
});

api.get('/gold/prices', async (req, res) => {
  const schema = z.object({ brand: z.string().trim().max(80).optional(), category: z.string().trim().max(60).optional(), region: z.string().trim().max(80).optional() }).strict();
  const parsed = schema.safeParse(req.query);
  if (!parsed.success) { failure(res, 400, 'VALIDATION_ERROR', 'Bộ lọc giá không hợp lệ.'); return; }
  const result = await marketService.latestPrices(parsed.data);
  success(res, { items: result.items }, { updatedAt: result.updatedAt, isStale: result.stale });
});

api.get('/gold/prices/:productId', async (req, res) => {
  const parsed = idSchema.safeParse(req.params.productId);
  if (!parsed.success) { failure(res, 400, 'VALIDATION_ERROR', 'Mã sản phẩm không hợp lệ.'); return; }
  const [product, quote] = await Promise.all([marketService.product(parsed.data), marketService.quote(parsed.data)]);
  if (!product) { failure(res, 404, 'NOT_FOUND', 'Không tìm thấy sản phẩm.'); return; }
  if (!quote) { success(res, { productId: parsed.data, price: null }, { isStale: true, updatedAt: null }); return; }
  const dto = { productId: quote.productId, buyPriceVndPerLuong: quote.buyPriceVndPerLuong ?? null, sellPriceVndPerLuong: quote.sellPriceVndPerLuong ?? null, spotPrice: quote.spotPrice ?? null, currency: quote.currency, unit: quote.unit, changeVnd: quote.changeVnd ?? null, sourceId: quote.sourceId, sourceUrl: quote.sourceUrl, providerTimestamp: quote.providerTimestamp?.toISOString() ?? null, collectedAt: quote.collectedAt.toISOString(), region: quote.region };
  success(res, { productId: parsed.data, price: dto }, { isStale: Date.now() - quote.collectedAt.getTime() > env.PRICE_STALE_AFTER_MINUTES * 60_000, updatedAt: quote.collectedAt.toISOString() });
});

api.get('/gold/prices/:productId/history', async (req, res) => {
  const productId = idSchema.safeParse(req.params.productId);
  const range = parseRange(req.query);
  if (!productId.success || 'error' in range) { failure(res, 400, 'VALIDATION_ERROR', 'Khoảng lịch sử không hợp lệ.'); return; }
  const items = await marketService.history(productId.data, range.value.from, range.value.to, range.value.limit);
  success(res, items.map((item) => ({ price: item.price ?? null, buyPriceVndPerLuong: item.buyPriceVndPerLuong ?? null, sellPriceVndPerLuong: item.sellPriceVndPerLuong ?? null, currency: item.currency, unit: item.unit, sourceId: item.sourceId, observedAt: item.observedAt.toISOString() })), { from: range.value.from.toISOString(), to: range.value.to.toISOString() });
});

api.get('/gold/prices/:productId/statistics', async (req, res) => {
  const productId = idSchema.safeParse(req.params.productId);
  const range = parseRange(req.query);
  if (!productId.success || 'error' in range) { failure(res, 400, 'VALIDATION_ERROR', 'Khoảng thống kê không hợp lệ.'); return; }
  success(res, await marketService.statistics(productId.data, range.value.from, range.value.to));
});

api.get('/gold/brands', async (_req, res) => success(res, await GoldProductModel.distinct('brand', { enabled: true })));
api.get('/gold/regions', async (_req, res) => success(res, await GoldProductModel.distinct('region', { enabled: true })));
api.get('/gold/compare', async (req, res) => {
  const ids = typeof req.query.ids === 'string' ? req.query.ids.split(',') : [];
  if (ids.length < 2 || ids.length > 10 || ids.some((id) => !idSchema.safeParse(id).success)) { failure(res, 400, 'VALIDATION_ERROR', 'Chọn từ 2 đến 10 sản phẩm hợp lệ để so sánh.'); return; }
  const result = await marketService.latestPrices({ productId: { $in: ids } });
  success(res, result.items);
});
api.get('/world/gold', async (_req, res) => {
  const quote = await marketService.quote('world-xau-vnd');
  if (!quote) { success(res, { price: null, currency: 'VND', unit: 'troy_ounce' }, { isStale: true, updatedAt: null }); return; }
  success(res, { productId: quote.productId, price: quote.spotPrice, currency: quote.currency, unit: quote.unit, sourceId: quote.sourceId, sourceUrl: quote.sourceUrl, providerTimestamp: quote.providerTimestamp?.toISOString() ?? null }, { isStale: Date.now() - quote.collectedAt.getTime() > env.PRICE_STALE_AFTER_MINUTES * 60_000, updatedAt: quote.collectedAt.toISOString() });
});
api.get('/world/gold/history', async (req, res) => {
  const range = parseRange(req.query);
  if ('error' in range) { failure(res, 400, 'VALIDATION_ERROR', 'Khoảng lịch sử không hợp lệ.'); return; }
  const items = await marketService.history('world-xau-vnd', range.value.from, range.value.to, range.value.limit);
  success(res, items.map((item) => ({ price: item.price ?? null, currency: item.currency, unit: item.unit, observedAt: item.observedAt.toISOString(), sourceId: item.sourceId })));
});
api.get('/exchange-rates', async (_req, res) => success(res, []));

api.post('/installations', async (req, res) => {
  const body = installationSchema.safeParse(req.body);
  if (!body.success) { failure(res, 400, 'VALIDATION_ERROR', 'Thông tin cài đặt không hợp lệ.'); return; }
  if (!env.INSTALLATION_TOKEN_PEPPER) { failure(res, 503, 'AUTH_NOT_CONFIGURED', 'Tạo mã cài đặt tạm thời chưa khả dụng.'); return; }
  const token = randomBytes(32).toString('base64url');
  const installation = await InstallationModel.create({ tokenHash: tokenHash(token), platform: body.data.platform, ...(body.data.appVersion ? { appVersion: body.data.appVersion } : {}) });
  success(res, { installationId: installation.id, token }, {}, 201);
});
api.patch('/installations/me', requireInstallation, async (req, res) => {
  const body = installationSchema.partial().strict().safeParse(req.body);
  if (!body.success) { failure(res, 400, 'VALIDATION_ERROR', 'Thông tin cài đặt không hợp lệ.'); return; }
  await InstallationModel.updateOne({ _id: req.installationId }, { $set: body.data });
  success(res, { updated: true });
});
api.put('/installations/me/fcm-token', requireInstallation, async (req, res) => {
  const body = z.object({ fcmToken: z.string().min(20).max(4096) }).strict().safeParse(req.body);
  if (!body.success) { failure(res, 400, 'VALIDATION_ERROR', 'Mã thông báo không hợp lệ.'); return; }
  await InstallationModel.updateOne({ _id: req.installationId }, { $set: { fcmToken: body.data.fcmToken } });
  success(res, { updated: true });
});
api.delete('/installations/me', requireInstallation, async (req, res) => {
  await PriceAlertModel.deleteMany({ installationId: req.installationId });
  await InstallationModel.deleteOne({ _id: req.installationId });
  success(res, { deleted: true });
});

api.get('/alerts', requireInstallation, async (req, res) => {
  const items = await PriceAlertModel.find({ installationId: req.installationId }).sort({ createdAt: -1 }).lean().exec() as unknown as Array<{ _id: unknown; productId: string; direction: 'above' | 'below'; targetPrice: number; enabled: boolean; createdAt: Date; lastTriggeredAt?: Date }>;
  success(res, items.map((item) => ({ id: String(item._id), productId: item.productId, direction: item.direction, targetPrice: item.targetPrice, enabled: item.enabled, createdAt: item.createdAt.toISOString(), lastTriggeredAt: item.lastTriggeredAt?.toISOString() ?? null })));
});
api.post('/alerts', requireInstallation, async (req, res) => {
  const body = alertCreateSchema.safeParse(req.body);
  if (!body.success) { failure(res, 400, 'VALIDATION_ERROR', 'Thông tin cảnh báo không hợp lệ.'); return; }
  const product = await GoldProductModel.exists({ productId: body.data.productId, enabled: true });
  if (!product) { failure(res, 404, 'PRODUCT_NOT_FOUND', 'Không tìm thấy sản phẩm giá vàng.'); return; }
  const count = await PriceAlertModel.countDocuments({ installationId: req.installationId, enabled: true });
  if (count >= 20) { failure(res, 429, 'ALERT_LIMIT_REACHED', 'Đã đạt giới hạn 20 cảnh báo đang bật.'); return; }
  const item = await PriceAlertModel.create({ installationId: req.installationId, ...body.data });
  success(res, { id: String(item._id), productId: item.productId, direction: item.direction, targetPrice: item.targetPrice, enabled: item.enabled }, {}, 201);
});
api.get('/alerts/:id', requireInstallation, async (req, res) => {
  const id = z.string().regex(/^[a-f\d]{24}$/i).safeParse(req.params.id);
  if (!id.success) { failure(res, 400, 'VALIDATION_ERROR', 'Mã cảnh báo không hợp lệ.'); return; }
  const item = await PriceAlertModel.findOne({ _id: id.data, installationId: req.installationId }).lean().exec() as ({ _id: unknown; productId: string; direction: 'above' | 'below'; targetPrice: number; enabled: boolean; createdAt: Date } & Record<string, unknown>) | null;
  if (!item) { failure(res, 404, 'NOT_FOUND', 'Không tìm thấy cảnh báo.'); return; }
  success(res, { id: String(item._id), productId: item.productId, direction: item.direction, targetPrice: item.targetPrice, enabled: item.enabled, createdAt: item.createdAt.toISOString() });
});
api.patch('/alerts/:id', requireInstallation, async (req, res) => {
  const id = z.string().regex(/^[a-f\d]{24}$/i).safeParse(req.params.id);
  const body = alertPatchSchema.safeParse(req.body);
  if (!id.success || !body.success) { failure(res, 400, 'VALIDATION_ERROR', 'Thông tin cảnh báo không hợp lệ.'); return; }
  const item = await PriceAlertModel.findOneAndUpdate({ _id: id.data, installationId: req.installationId }, { $set: body.data }, { new: true, runValidators: true }).lean().exec() as ({ _id: unknown; productId: string; direction: 'above' | 'below'; targetPrice: number; enabled: boolean } & Record<string, unknown>) | null;
  if (!item) { failure(res, 404, 'NOT_FOUND', 'Không tìm thấy cảnh báo.'); return; }
  success(res, { id: String(item._id), productId: item.productId, direction: item.direction, targetPrice: item.targetPrice, enabled: item.enabled });
});
api.delete('/alerts/:id', requireInstallation, async (req, res) => {
  const id = z.string().regex(/^[a-f\d]{24}$/i).safeParse(req.params.id);
  if (!id.success) { failure(res, 400, 'VALIDATION_ERROR', 'Mã cảnh báo không hợp lệ.'); return; }
  const result = await PriceAlertModel.deleteOne({ _id: id.data, installationId: req.installationId });
  if (!result.deletedCount) { failure(res, 404, 'NOT_FOUND', 'Không tìm thấy cảnh báo.'); return; }
  success(res, { deleted: true });
});

api.post('/internal/jobs/collect-prices', requireInternalSecret, async (_req, res) => success(res, await marketService.collect()));
api.post('/internal/jobs/aggregate-history', requireInternalSecret, async (req, res) => {
  const days = z.coerce.number().int().min(1).max(90).default(90).safeParse(req.query.days);
  if (!days.success) { failure(res, 400, 'VALIDATION_ERROR', 'Số ngày lưu trữ không hợp lệ.'); return; }
  success(res, await marketService.aggregateDailyHistory(days.data));
});
api.post('/internal/jobs/evaluate-alerts', requireInternalSecret, async (_req, res) => success(res, { status: 'skipped', reason: 'Push delivery is disabled until Firebase Admin credentials are configured.' }));
api.post('/internal/jobs/daily-summary', requireInternalSecret, async (_req, res) => success(res, { status: 'skipped', reason: 'Daily summaries are disabled until notification delivery is configured.' }));

export function logRouteErrors(): void { logger.info('API route table initialized.'); }
function escapeRegex(value: string): string { return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'); }
