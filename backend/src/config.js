import 'dotenv/config';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

// backend/ nằm trong repo Flutter; ảnh lấy từ <gốc repo>/assets.
const repoRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');

const int = (value, fallback) => {
  const n = Number.parseInt(value ?? '', 10);
  return Number.isFinite(n) ? n : fallback;
};

export const config = {
  port: int(process.env.PORT, 3000),
  databaseUrl: process.env.DATABASE_URL ?? 'postgres://localhost:5432/raveno',
  assetsDir: path.resolve(process.env.ASSETS_DIR ?? path.join(repoRoot, 'assets')),
  publicBaseUrl:(process.env.PUBLIC_BASE_URL ?? 'http://localhost:3000').replace(/\/+$/, ''),
  jwtSecret: process.env.JWT_SECRET ?? 'dev-only-secret-change-me',
  accessTokenTtl: Math.max(60, int(process.env.ACCESS_TOKEN_TTL, 900)),
  refreshTokenTtl: int(process.env.REFRESH_TOKEN_TTL, 60 * 60 * 24 * 30),
};

if (!process.env.JWT_SECRET) {
  console.warn('[raveno] JWT_SECRET chưa được đặt trong .env — đang dùng khoá dev.');
}
