import { connectDatabase, disconnectDatabase } from '../config/database.js';
import { DailyAggregateModel, PriceHistoryModel } from '../models/index.js';

const connected = await connectDatabase();
if (!connected) throw new Error('MONGODB_URI is required for history aggregation.');
try {
  const days = await PriceHistoryModel.aggregate([
    { $match: { granularity: 'raw', observedAt: { $gte: new Date(Date.now() - 90 * 86400_000) }, price: { $gt: 0 } } },
    { $sort: { observedAt: 1 } },
    { $group: { _id: { productId: '$productId', day: { $dateTrunc: { date: '$observedAt', unit: 'day', timezone: 'UTC' } } }, open: { $first: '$price' }, high: { $max: '$price' }, low: { $min: '$price' }, close: { $last: '$price' }, sampleCount: { $sum: 1 }, sourceId: { $last: '$sourceId' } } },
  ]);
  for (const day of days) await DailyAggregateModel.updateOne({ productId: day._id.productId, day: day._id.day }, { $set: { productId: day._id.productId, day: day._id.day, open: day.open, high: day.high, low: day.low, close: day.close, sampleCount: day.sampleCount, sourceId: day.sourceId } }, { upsert: true });
  console.info(`Aggregated ${days.length} observed product-days.`);
} finally {
  await disconnectDatabase();
}
