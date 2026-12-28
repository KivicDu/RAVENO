import path from 'node:path';
import express from 'express';
import { config } from './config.js';
import { errorHandler, notFoundHandler } from './errors.js';
import { authRouter } from './routes/auth.js';
import { collectionRouter } from './routes/collection.js';
import { collectorRouter } from './routes/collector.js';
import { enquiriesRouter } from './routes/enquiries.js';
import { savedRouter } from './routes/saved.js';

export function createApp() {
  const app = express();
  app.disable('x-powered-by');
  app.set('trust proxy', 'loopback');

  // CORS: cho phép chạy app bằng `flutter run -d chrome` khi dev.
  app.use((req, res, next) => {
    res.set({
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Headers': 'Authorization, Content-Type, Idempotency-Key',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
      'Access-Control-Expose-Headers': 'Retry-After',
    });
    if (req.method === 'OPTIONS') return res.status(204).end();
    next();
  });

  app.use(express.json({ limit: '64kb' }));

  // Ảnh xe, ảnh cửa phòng và logo: đọc thẳng từ thư mục assets/ của app
  // Flutter (không chép thêm bản thứ hai). Chỉ mở hai thư mục ảnh cần dùng.
  const staticOpts = { maxAge: '30d', immutable: true, fallthrough: true, index: false };
  for (const dir of ['collections', 'logos']) {
    app.use(`/assets/${dir}`, express.static(path.join(config.assetsDir, dir), staticOpts));
  }

  const v1 = express.Router();
  v1.get('/health', (req, res) => res.json({ status: 'ok' }));
  v1.use(authRouter);
  v1.use(collectorRouter);
  v1.use(collectionRouter);
  v1.use(savedRouter);
  v1.use(enquiriesRouter);
  app.use('/v1', v1);

  app.use(notFoundHandler);
  app.use(errorHandler);
  return app;
}
