import { connectDatabase, disconnectDatabase } from '../config/database.js';
import { LatestPriceModel, PriceAlertModel, JobRunModel } from '../models/index.js';

const connected = await connectDatabase();
if (!connected) throw new Error('MONGODB_URI is required to evaluate alerts.');
try {
  const now = new Date();
  const job = await JobRunModel.create({ jobName: 'evaluate-alerts', status: 'running', startedAt: now });
  const alerts = await PriceAlertModel.find({ enabled: true }).limit(5000).lean().exec() as unknown as Array<{ _id: unknown; productId: string; direction: 'above' | 'below'; targetPrice: number; lastTriggeredAt?: Date }>;
  let matched = 0;
  for (const alert of alerts) {
    const quote = await LatestPriceModel.findOne({ productId: alert.productId }).sort({ collectedAt: -1 }).lean().exec() as ({ _id: unknown; sellPriceVndPerLuong?: number; collectedAt: Date } & Record<string, unknown>) | null;
    if (!quote || !quote.sellPriceVndPerLuong || quote.collectedAt.getTime() < now.getTime() - 24 * 3600_000) continue;
    const crossed = alert.direction === 'above' ? quote.sellPriceVndPerLuong >= alert.targetPrice : quote.sellPriceVndPerLuong <= alert.targetPrice;
    const cooldownDone = !alert.lastTriggeredAt || now.getTime() - alert.lastTriggeredAt.getTime() >= 60 * 60_000;
    if (crossed && cooldownDone) {
      // Mark each crossed quote once; push delivery is deliberately disabled until Firebase is configured.
      await PriceAlertModel.updateOne({ _id: alert._id, lastTriggeredQuoteId: { $ne: quote._id } }, { $set: { lastTriggeredAt: now, lastTriggeredQuoteId: quote._id } });
      matched++;
    }
  }
  await job.updateOne({ status: 'skipped', finishedAt: new Date(), resultCount: matched, safeErrorCode: 'PUSH_DELIVERY_NOT_CONFIGURED' });
  console.info(`Evaluated ${alerts.length} alerts; ${matched} threshold crossings recorded without push delivery.`);
} finally {
  await disconnectDatabase();
}
