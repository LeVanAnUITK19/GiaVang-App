import mongoose, { type InferSchemaType } from 'mongoose';

const productSchema = new mongoose.Schema({
  productId: { type: String, required: true, unique: true, index: true },
  name: { type: String, required: true, maxlength: 120 },
  brand: { type: String, required: true, maxlength: 80 },
  category: { type: String, required: true, maxlength: 60 },
  purity: { type: Number, min: 0, max: 100 },
  region: { type: String, default: 'national', maxlength: 80 },
  currency: { type: String, default: 'VND', maxlength: 3 },
  unit: { type: String, default: 'tael', maxlength: 24 },
  enabled: { type: Boolean, default: true },
}, { timestamps: true, strict: 'throw' });

const quoteSchema = new mongoose.Schema({
  productId: { type: String, required: true, index: true },
  buyPriceVndPerLuong: { type: Number, min: 1 },
  sellPriceVndPerLuong: { type: Number, min: 1 },
  spotPrice: { type: Number, min: 0 },
  currency: { type: String, required: true, maxlength: 3 },
  unit: { type: String, required: true, maxlength: 24 },
  sourceId: { type: String, required: true, maxlength: 80 },
  sourceUrl: { type: String, required: true, maxlength: 300 },
  providerTimestamp: { type: Date },
  collectedAt: { type: Date, required: true, index: true },
  region: { type: String, default: 'national', maxlength: 80 },
  changeVnd: { type: Number },
}, { timestamps: true, strict: 'throw' });
quoteSchema.index({ productId: 1, collectedAt: -1 });

const historySchema = new mongoose.Schema({
  productId: { type: String, required: true },
  buyPriceVndPerLuong: { type: Number, min: 0 },
  sellPriceVndPerLuong: { type: Number, min: 0 },
  price: { type: Number, min: 0 },
  currency: { type: String, required: true },
  unit: { type: String, required: true },
  sourceId: { type: String, required: true },
  observedAt: { type: Date, required: true },
  granularity: { type: String, enum: ['raw', 'hourly', 'daily'], default: 'raw' },
}, { timestamps: true, strict: 'throw' });
historySchema.index({ productId: 1, observedAt: -1 });
historySchema.index({ observedAt: 1 }, { expireAfterSeconds: 90 * 86400, partialFilterExpression: { granularity: 'raw' } });

const dailySchema = new mongoose.Schema({
  productId: { type: String, required: true },
  day: { type: Date, required: true },
  open: Number, high: Number, low: Number, close: Number,
  sampleCount: { type: Number, required: true, min: 1 },
  sourceId: { type: String, required: true },
}, { timestamps: true, strict: 'throw' });
dailySchema.index({ productId: 1, day: -1 }, { unique: true });

const installationSchema = new mongoose.Schema({
  tokenHash: { type: String, required: true, unique: true, select: false },
  fcmToken: { type: String, default: undefined, select: false },
  platform: { type: String, enum: ['android', 'ios', 'unknown'], default: 'unknown' },
  appVersion: { type: String, maxlength: 40 },
  lastSeenAt: { type: Date, default: Date.now },
  deletedAt: { type: Date, default: undefined },
}, { timestamps: true, strict: 'throw' });

const alertSchema = new mongoose.Schema({
  installationId: { type: mongoose.Schema.Types.ObjectId, required: true, index: true },
  productId: { type: String, required: true, maxlength: 100 },
  direction: { type: String, enum: ['above', 'below'], required: true },
  targetPrice: { type: Number, required: true, min: 1 },
  enabled: { type: Boolean, default: true },
  lastTriggeredAt: { type: Date, default: undefined },
  lastTriggeredQuoteId: { type: mongoose.Schema.Types.ObjectId, default: undefined },
}, { timestamps: true, strict: 'throw' });
alertSchema.index({ installationId: 1, createdAt: -1 });

const providerStatusSchema = new mongoose.Schema({
  providerId: { type: String, required: true, unique: true },
  enabled: { type: Boolean, required: true },
  status: { type: String, enum: ['healthy', 'degraded', 'disabled', 'failed'], required: true },
  lastSuccessAt: Date,
  lastFailureAt: Date,
  lastErrorCode: String,
  lastDurationMs: Number,
}, { timestamps: true, strict: 'throw' });

const jobRunSchema = new mongoose.Schema({
  jobName: { type: String, required: true },
  status: { type: String, enum: ['running', 'succeeded', 'partial', 'failed', 'skipped'], required: true },
  startedAt: { type: Date, required: true },
  finishedAt: Date,
  resultCount: Number,
  safeErrorCode: String,
}, { timestamps: true, strict: 'throw' });

const appConfigSchema = new mongoose.Schema({ key: { type: String, required: true, unique: true }, value: { type: mongoose.Schema.Types.Mixed, required: true }, public: { type: Boolean, default: false } }, { timestamps: true, strict: 'throw' });

export type ProductDocument = InferSchemaType<typeof productSchema>;
export type QuoteDocument = InferSchemaType<typeof quoteSchema>;
export type AlertDocument = InferSchemaType<typeof alertSchema>;

function defineModel<T>(name: string, schema: mongoose.Schema<T>, collection: string): mongoose.Model<T> {
  const existing = mongoose.models[name] as mongoose.Model<T> | undefined;
  if (existing) return existing;
  return mongoose.model<T>(name, schema, collection);
}

export const GoldProductModel = defineModel('GoldProduct', productSchema, 'gold_products');
export const LatestPriceModel = defineModel('LatestPrice', quoteSchema, 'latest_gold_prices');
export const PriceHistoryModel = defineModel('PriceHistory', historySchema, 'gold_price_history');
export const DailyAggregateModel = defineModel('DailyAggregate', dailySchema, 'daily_gold_aggregates');
export const InstallationModel = defineModel('Installation', installationSchema, 'app_installations');
export const PriceAlertModel = defineModel('PriceAlert', alertSchema, 'price_alerts');
export const ProviderStatusModel = defineModel('ProviderStatus', providerStatusSchema, 'provider_status');
export const JobRunModel = defineModel('JobRun', jobRunSchema, 'job_runs');
export const AppConfigModel = defineModel('AppConfig', appConfigSchema, 'app_config');
