import { Router } from 'express';
import { requireAuth } from '../auth.js';
import { query } from '../db.js';
import { collectorJson } from '../serializers.js';
import { body, str } from '../validate.js';

export const collectorRouter = Router();

// GET /v1/collector — hồ sơ người đang đăng nhập (màn Profile)
collectorRouter.get('/collector', requireAuth, (req, res) => {
  res.json(collectorJson(req.collector));
});

// PATCH /v1/collector — đổi tên hiển thị
collectorRouter.patch('/collector', requireAuth, async (req, res) => {
  const input = body(req, ['displayName']);
  const displayName = str(input, 'displayName', { min: 1, max: 120 });
  if (displayName === undefined) return res.json(collectorJson(req.collector));

  const { rows } = await query(
    'UPDATE collectors SET display_name = $1, updated_at = now() WHERE id = $2 RETURNING *',
    [displayName, req.collector.id],
  );
  res.json(collectorJson(rows[0]));
});
