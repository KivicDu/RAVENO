import { Router } from 'express';
import { requireAuth } from '../auth.js';
import { query } from '../db.js';
import { badRequest, forbidden, invalid, notFound } from '../errors.js';
import { wingJson, workJson } from '../serializers.js';

export const collectionRouter = Router();
collectionRouter.use(['/wings', '/works'], requireAuth);

const SLUG_RE = /^[a-z0-9-]+$/;

const WING_SELECT = `
  SELECT w.*, (SELECT count(*) FROM works k WHERE k.wing_slug = w.slug) AS work_count
    FROM wings w`;

/** Boutique chỉ mở cho collector được mời. Quyết định nằm ở API. */
const mayEnter = (collector, tier) => tier !== 'boutique' || collector.boutique_access;

async function findWing(slug) {
  if (!SLUG_RE.test(slug)) throw notFound('No such room.');
  const { rows } = await query(`${WING_SELECT} WHERE w.slug = $1`, [slug]);
  if (rows.length === 0) throw notFound('No such room.');
  return rows[0];
}

// GET /v1/wings — các cửa phòng theo thứ tự trưng bày (màn Collection):
// bộ sưu tập mở A–Z, rồi Private (Boutique) A–Z — giống alphabeticalMarques().
// Tài khoản chưa được mời không nhận các phòng Boutique, đúng như UI develop
// ("a public account never sees this landing").
collectionRouter.get('/wings', async (req, res) => {
  const { rows } = await query(
    `${WING_SELECT} ${req.collector.boutique_access ? '' : `WHERE w.tier <> 'boutique'`} ORDER BY w.display_order`,
  );
  res.json({ items: rows.map(wingJson) });
});

// GET /v1/wings/:slug — một phòng
collectionRouter.get('/wings/:slug', async (req, res) => {
  const wing = await findWing(req.params.slug);
  if (!mayEnter(req.collector, wing.tier)) throw forbidden();
  res.json(wingJson(wing));
});

// GET /v1/wings/:slug/works — các tác phẩm trên tường, theo position
collectionRouter.get('/wings/:slug/works', async (req, res) => {
  const wing = await findWing(req.params.slug);
  if (!mayEnter(req.collector, wing.tier)) throw forbidden();
  const { rows } = await query(
    'SELECT * FROM works WHERE wing_slug = $1 ORDER BY position, id',
    [wing.slug],
  );
  res.json({ items: rows.map(workJson) });
});

// ---- Tìm kiếm (màn Index) ----

const encodeCursor = (offset) => Buffer.from(JSON.stringify({ o: offset })).toString('base64url');

function decodeCursor(cursor) {
  if (cursor === undefined) return 0;
  try {
    const { o } = JSON.parse(Buffer.from(String(cursor), 'base64url').toString('utf8'));
    if (Number.isInteger(o) && o >= 0) return o;
  } catch {
    /* rơi xuống lỗi bên dưới */
  }
  throw badRequest('The cursor is not valid.', { field: 'cursor' });
}

const escapeLike = (s) => s.replace(/[\\%_]/g, (c) => `\\${c}`);

// GET /v1/works?q=&wing=&cursor=&limit=
collectionRouter.get('/works', async (req, res) => {
  const { q, wing, cursor } = req.query;

  if (q !== undefined && typeof q !== 'string') throw badRequest('q must be text.', { field: 'q' });
  if (wing !== undefined && typeof wing !== 'string') throw badRequest('wing must be text.', { field: 'wing' });
  if (typeof q === 'string' && q.length > 120) throw invalid('q', 'Use at most 120 characters.');

  let limit = 40;
  if (req.query.limit !== undefined) {
    limit = Number(req.query.limit);
    if (!Number.isInteger(limit) || limit < 1 || limit > 100) {
      throw invalid('limit', 'limit must be a whole number from 1 to 100.');
    }
  }
  const offset = decodeCursor(cursor);

  const where = [];
  const params = [];
  if (!req.collector.boutique_access) where.push(`g.tier <> 'boutique'`);
  if (wing) {
    params.push(wing);
    where.push(`k.wing_slug = $${params.length}`);
  }
  // Mỗi từ trong q phải khớp tên model hoặc tên hãng ("ferrari 296" vẫn ra).
  const terms = (q ?? '').trim().split(/\s+/).filter(Boolean);
  for (const term of terms) {
    params.push(`%${escapeLike(term)}%`);
    where.push(`(k.model ILIKE $${params.length} OR g.name ILIKE $${params.length})`);
  }

  params.push(limit + 1, offset);
  const { rows } = await query(
    `SELECT k.* FROM works k JOIN wings g ON g.slug = k.wing_slug
      ${where.length ? `WHERE ${where.join(' AND ')}` : ''}
      ORDER BY g.display_order, k.position, k.id
      LIMIT $${params.length - 1} OFFSET $${params.length}`,
    params,
  );

  const hasMore = rows.length > limit;
  res.json({
    items: rows.slice(0, limit).map(workJson),
    nextCursor: hasMore ? encodeCursor(offset + limit) : null,
  });
});

// GET /v1/works/:id — một tác phẩm
collectionRouter.get('/works/:id', async (req, res) => {
  const { rows } = await query(
    `SELECT k.*, g.tier FROM works k JOIN wings g ON g.slug = k.wing_slug WHERE k.id = $1`,
    [req.params.id],
  );
  if (rows.length === 0) throw notFound('No such work.');
  if (!mayEnter(req.collector, rows[0].tier)) throw forbidden();
  res.json(workJson(rows[0]));
});
