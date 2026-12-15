import jwt from 'jsonwebtoken';
import { config } from './config.js';
import { query } from './db.js';
import { rateLimited, unauthorized } from './errors.js';
import { newId, randomToken, sha256 } from './ids.js';
import { collectorJson } from './serializers.js';

/** Tạo session mới cho collector và trả về đúng dạng Session của contract. */
export async function createSession(db, collector) {
  const sessionId = newId('ses');
  const refreshToken = randomToken();
  await db.query(
    `INSERT INTO sessions (id, collector_id, refresh_token_hash, expires_at)
     VALUES ($1, $2, $3, now() + make_interval(secs => $4))`,
    [sessionId, collector.id, sha256(refreshToken), config.refreshTokenTtl],
  );
  const accessToken = jwt.sign({ sid: sessionId }, config.jwtSecret, {
    subject: collector.id,
    expiresIn: config.accessTokenTtl,
    algorithm: 'HS256',
  });
  return {
    accessToken,
    refreshToken,
    expiresIn: config.accessTokenTtl,
    collector: collectorJson(collector),
  };
}

/**
 * Middleware bắt buộc đăng nhập.
 * Kiểm tra chữ ký JWT, rồi kiểm tra session còn hiệu lực trong DB
 * (để đăng xuất có tác dụng ngay, không phải đợi token hết hạn).
 */
export async function requireAuth(req, res, next) {
  const header = req.get('authorization') ?? '';
  const match = /^Bearer\s+(.+)$/i.exec(header);
  if (!match) throw unauthorized('Please sign in.');

  let payload;
  try {
    payload = jwt.verify(match[1], config.jwtSecret, { algorithms: ['HS256'] });
  } catch {
    throw unauthorized('Your session has expired. Please sign in again.');
  }

  const { rows } = await query(
    `SELECT c.*, s.id AS session_id
       FROM sessions s JOIN collectors c ON c.id = s.collector_id
      WHERE s.id = $1 AND c.id = $2 AND s.revoked_at IS NULL AND s.expires_at > now()`,
    [payload.sid, payload.sub],
  );
  if (rows.length === 0) throw unauthorized('Your session has ended. Please sign in again.');

  req.collector = rows[0];
  req.sessionId = rows[0].session_id;
  next();
}

/**
 * Bộ đếm giới hạn tốc độ đơn giản, lưu trong RAM (đủ cho đồ án chạy 1 tiến trình).
 *   check(key) — ném 429 kèm Retry-After nếu đã vượt giới hạn
 *   hit(key)   — ghi nhận một lần
 *   reset(key) — xoá bộ đếm (vd: đăng nhập đúng thì xoá số lần sai)
 */
export function createLimiter({ windowMs, max }) {
  const hits = new Map();
  const live = (k, now) => {
    const entry = hits.get(k);
    if (entry && entry.resetAt > now) return entry;
    hits.delete(k);
    return null;
  };
  return {
    check(k) {
      const now = Date.now();
      const entry = live(k, now);
      if (entry && entry.count >= max) throw rateLimited(Math.ceil((entry.resetAt - now) / 1000));
    },
    hit(k) {
      const now = Date.now();
      const entry = live(k, now);
      if (entry) entry.count += 1;
      else hits.set(k, { count: 1, resetAt: now + windowMs });
    },
    reset(k) {
      hits.delete(k);
    },
  };
}
