import { Router } from 'express';
import { requireAuth } from '../auth.js';
import { query } from '../db.js';
import { forbidden, notFound } from '../errors.js';
import { savedJson } from '../serializers.js';

export const savedRouter = Router();
savedRouter.use('/saved', requireAuth);

// GET /v1/saved — danh sách đã lưu, mới nhất trước (màn Saved)
savedRouter.get('/saved', async (req, res) => {
  const { rows } = await query(
    `SELECT work_id, saved_at FROM saved_works
      WHERE collector_id = $1 ORDER BY saved_at DESC, work_id`,
    [req.collector.id],
  );
  res.json({ items: rows.map(savedJson) });
});

// PUT /v1/saved/:id — lưu một tác phẩm (gọi lại nhiều lần vẫn an toàn)
savedRouter.put('/saved/:id', async (req, res) => {
  const work = await query(
    `SELECT k.id, g.tier FROM works k JOIN wings g ON g.slug = k.wing_slug WHERE k.id = $1`,
    [req.params.id],
  );
  if (work.rows.length === 0) throw notFound('No such work.');
  if (work.rows[0].tier === 'boutique' && !req.collector.boutique_access) throw forbidden();

  await query(
    `INSERT INTO saved_works (collector_id, work_id) VALUES ($1, $2)
     ON CONFLICT (collector_id, work_id) DO NOTHING`,
    [req.collector.id, req.params.id],
  );
  const { rows } = await query(
    'SELECT work_id, saved_at FROM saved_works WHERE collector_id = $1 AND work_id = $2',
    [req.collector.id, req.params.id],
  );
  res.status(200).json(savedJson(rows[0]));
});

// DELETE /v1/saved/:id — bỏ lưu (kể cả khi chưa lưu vẫn trả 204)
savedRouter.delete('/saved/:id', async (req, res) => {
  await query('DELETE FROM saved_works WHERE collector_id = $1 AND work_id = $2', [
    req.collector.id,
    req.params.id,
  ]);
  res.status(204).end();
});
