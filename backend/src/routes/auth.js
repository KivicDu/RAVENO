import bcrypt from 'bcryptjs';
import { Router } from 'express';
import { createLimiter, createSession, requireAuth } from '../auth.js';
import { query, transaction } from '../db.js';
import { unauthorized } from '../errors.js';
import { sha256 } from '../ids.js';
import { body, str } from '../validate.js';

export const authRouter = Router();

// Hash giả để so sánh khi email không tồn tại, tránh lộ email nào có tài khoản
// qua thời gian phản hồi.
const DUMMY_HASH = bcrypt.hashSync('not-a-real-password', 10);

// Tối đa 10 lần SAI mật khẩu / 15 phút cho mỗi IP + email.
// Đăng nhập đúng không bị tính và xoá bộ đếm.
const failedLogins = createLimiter({ windowMs: 15 * 60 * 1000, max: 10 });

// POST /v1/auth/session — đăng nhập
authRouter.post('/auth/session', async (req, res) => {
  const input = body(req, ['email', 'password']);
  const email = str(input, 'email', { required: true, email: true }).toLowerCase();
  const password = str(input, 'password', { required: true, min: 8, trim: false });

  const limitKey = `${req.ip}|${email}`;
  failedLogins.check(limitKey);

  const { rows } = await query('SELECT * FROM collectors WHERE email = $1', [email]);
  const collector = rows[0];
  const ok = await bcrypt.compare(password, collector?.password_hash ?? DUMMY_HASH);
  if (!collector || !ok) {
    failedLogins.hit(limitKey);
    throw unauthorized('Those details were not recognised.');
  }

  failedLogins.reset(limitKey);
  res.status(200).json(await createSession({ query }, collector));
});

// DELETE /v1/auth/session — đăng xuất (thu hồi session hiện tại)
authRouter.delete('/auth/session', requireAuth, async (req, res) => {
  await query('UPDATE sessions SET revoked_at = now() WHERE id = $1', [req.sessionId]);
  res.status(204).end();
});

// POST /v1/auth/refresh — BỔ SUNG ngoài contract 0.1.0 (contract ghi
// "refresh it on 401" nhưng chưa định nghĩa endpoint). Đổi refreshToken cũ
// lấy Session mới; token cũ bị thu hồi ngay.
authRouter.post('/auth/refresh', async (req, res) => {
  const input = body(req, ['refreshToken']);
  const token = str(input, 'refreshToken', { required: true, min: 1, trim: false });

  const session = await transaction(async (db) => {
    const { rows } = await db.query(
      `UPDATE sessions SET revoked_at = now()
        WHERE refresh_token_hash = $1 AND revoked_at IS NULL AND expires_at > now()
        RETURNING collector_id`,
      [sha256(token)],
    );
    if (rows.length === 0) throw unauthorized('Your session has ended. Please sign in again.');
    const collector = (await db.query('SELECT * FROM collectors WHERE id = $1', [rows[0].collector_id])).rows[0];
    return createSession(db, collector);
  });
  res.status(200).json(session);
});
