import { createApp } from './app.js';
import { config } from './config.js';
import { pool } from './db.js';

try {
  await pool.query('SELECT 1');
} catch (err) {
  console.error(`[raveno] Không kết nối được PostgreSQL (${config.databaseUrl}).`);
  console.error('         Kiểm tra Postgres đã chạy chưa và DATABASE_URL trong .env.');
  console.error(`         Chi tiết: ${err.message}`);
  process.exit(1);
}

createApp().listen(config.port, () => {
  console.log(`[raveno] API: http://localhost:${config.port}/v1`);
  console.log(`[raveno] Ảnh trả về với gốc: ${config.publicBaseUrl}`);
});
