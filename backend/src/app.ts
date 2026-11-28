import cors from 'cors';
import express, { type ErrorRequestHandler } from 'express';
import rateLimit from 'express-rate-limit';
import helmet from 'helmet';
import swaggerUi from 'swagger-ui-express';
import { env } from './config/env.js';
import { logger } from './config/logger.js';
import { api } from './routes/api.js';
import { failure, success } from './utils/responses.js';

const openapi = {
  openapi: '3.0.3',
  info: { title: 'Vàng Việt API', version: '1.0.0', description: 'API thông tin giá vàng tham khảo và cảnh báo giá.' },
  servers: [{ url: '/api/v1' }],
  paths: {
    '/market/overview': { get: { summary: 'Tổng quan giá thị trường', responses: { '200': { description: 'Giá đang có trong cơ sở dữ liệu' } } } },
    '/gold/products': { get: { summary: 'Danh sách sản phẩm vàng', responses: { '200': { description: 'Danh sách sản phẩm đã có dữ liệu' } } } },
    '/gold/prices': { get: { summary: 'Giá mới nhất', responses: { '200': { description: 'Giá mới nhất và trạng thái cũ' } } } },
    '/gold/prices/{productId}/history': { get: { summary: 'Lịch sử giá có giới hạn thời gian', parameters: [{ name: 'productId', in: 'path', required: true, schema: { type: 'string' } }], responses: { '200': { description: 'Các quan sát lịch sử thực tế' } } } },
    '/world/gold': { get: { summary: 'Giá XAU/VND', responses: { '200': { description: 'Giá quốc tế nếu nhà cung cấp đã được cấu hình' } } } },
    '/alerts': { get: { summary: 'Danh sách cảnh báo thuộc thiết bị', security: [{ installation: [] }], responses: { '200': { description: 'Cảnh báo của thiết bị hiện tại' } } }, post: { summary: 'Tạo cảnh báo', security: [{ installation: [] }], responses: { '201': { description: 'Cảnh báo đã được tạo' } } } },
  },
  components: { securitySchemes: { installation: { type: 'http', scheme: 'bearer' } } },
};

export function createApp() {
  const app = express();
  app.disable('x-powered-by');
  app.set('trust proxy', 1);
  const origins = env.CORS_ALLOWED_ORIGINS.split(',').map((x) => x.trim()).filter(Boolean);
  app.use(helmet({ crossOriginResourcePolicy: { policy: 'cross-origin' } }));
  app.use(cors({ origin: origins.length ? origins : env.NODE_ENV === 'development' ? true : false, methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE'], allowedHeaders: ['Content-Type', 'Authorization', 'X-Internal-Job-Secret'] }));
  app.use(express.json({ limit: '128kb', strict: true }));
  app.use(rateLimit({ windowMs: 60_000, limit: 120, standardHeaders: 'draft-8', legacyHeaders: false, message: { success: false, error: { code: 'RATE_LIMITED', message: 'Vui lòng thử lại sau.' } } }));
  app.get('/health', (_req, res) => success(res, { status: 'ok', database: mongooseState(), uptimeSeconds: Math.floor(process.uptime()) }));
  app.get('/ready', (_req, res) => mongooseState() === 'connected' ? success(res, { status: 'ready' }) : failure(res, 503, 'NOT_READY', 'Cơ sở dữ liệu chưa sẵn sàng.'));
  app.use('/api/v1', api);
  app.use('/api/docs', swaggerUi.serve, swaggerUi.setup(openapi));
  app.get('/api/openapi.json', (_req, res) => res.json(openapi));
  app.use((_req, res) => failure(res, 404, 'NOT_FOUND', 'Không tìm thấy tài nguyên.'));
  const errors: ErrorRequestHandler = (error, _req, res, _next) => {
    const requestId = res.getHeader('x-request-id');
    logger.error({ errorName: error instanceof Error ? error.name : 'UnknownError', requestId }, 'Unhandled request error.');
    if (res.headersSent) return;
    failure(res, 500, 'INTERNAL_ERROR', 'Đã xảy ra lỗi. Vui lòng thử lại sau.');
  };
  app.use(errors);
  return app;
}

function mongooseState(): string {
  // Avoid exposing MongoDB hostnames, collection details, or connection errors.
  return process.env.MONGODB_URI && (globalThis as Record<string, unknown>).__vangVietDbConnected === true ? 'connected' : 'unavailable';
}
