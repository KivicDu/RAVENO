// Kiểm tra toàn bộ API với database thật.
// Yêu cầu: đã chạy `npm run db:setup` trước. Chạy: npm test
import assert from 'node:assert/strict';
import { after, before, describe, test } from 'node:test';
import { createApp } from '../src/app.js';
import { pool } from '../src/db.js';

let server;
let base;

const call = async (method, path, { token, body, headers = {} } = {}) => {
  const res = await fetch(`${base}${path}`, {
    method,
    headers: {
      ...(body !== undefined ? { 'content-type': 'application/json' } : {}),
      ...(token ? { authorization: `Bearer ${token}` } : {}),
      ...headers,
    },
    body: body === undefined ? undefined : typeof body === 'string' ? body : JSON.stringify(body),
  });
  const text = await res.text();
  return { status: res.status, headers: res.headers, json: text ? JSON.parse(text) : null };
};

const signIn = async (email = 'alex@example.com', password = 'raveno2026') => {
  const r = await call('POST', '/v1/auth/session', { body: { email, password } });
  assert.equal(r.status, 200, JSON.stringify(r.json));
  return r.json;
};

const isErrorEnvelope = (json, code) => {
  assert.ok(json?.error, 'missing error envelope');
  assert.equal(json.error.code, code);
  assert.equal(typeof json.error.message, 'string');
};

const ISO = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$/;

before(async () => {
  server = createApp().listen(0);
  await new Promise((r) => server.once('listening', r));
  base = `http://localhost:${server.address().port}`;
});

after(async () => {
  await pool.query(`DELETE FROM works WHERE id LIKE 'wrk_TEST%'`);
  server.close();
  await pool.end();
});

describe('System', () => {
  test('GET /health', async () => {
    const r = await call('GET', '/v1/health');
    assert.equal(r.status, 200);
    assert.deepEqual(r.json, { status: 'ok' });
  });

  test('unknown route returns not_found envelope', async () => {
    const r = await call('GET', '/v1/nope');
    assert.equal(r.status, 404);
    isErrorEnvelope(r.json, 'not_found');
  });
});

describe('Auth', () => {
  test('sign in returns a Session', async () => {
    const s = await signIn();
    assert.equal(typeof s.accessToken, 'string');
    assert.equal(typeof s.refreshToken, 'string');
    assert.ok(s.expiresIn >= 60);
    assert.match(s.collector.id, /^col_/);
    assert.equal(s.collector.email, 'alex@example.com');
    assert.equal(s.collector.displayName, 'Alex Morgan');
    assert.match(s.collector.createdAt, ISO);
  });

  test('email is case-insensitive', async () => {
    await signIn('ALEX@Example.com');
  });

  test('wrong password → 401 with the UI sentence', async () => {
    const r = await call('POST', '/v1/auth/session', { body: { email: 'alex@example.com', password: 'wrongpass' } });
    assert.equal(r.status, 401);
    isErrorEnvelope(r.json, 'unauthorized');
    assert.equal(r.json.error.message, 'Those details were not recognised.');
  });

  test('bad email / short password / extra field → 422', async () => {
    for (const body of [
      { email: 'not-an-email', password: 'raveno2026' },
      { email: 'alex@example.com', password: 'short' },
      { email: 'alex@example.com', password: 'raveno2026', remember: true },
      { password: 'raveno2026' },
    ]) {
      const r = await call('POST', '/v1/auth/session', { body });
      assert.equal(r.status, 422, JSON.stringify(body));
      isErrorEnvelope(r.json, 'validation_failed');
      assert.ok(r.json.error.details.field);
    }
  });

  test('malformed JSON → 400', async () => {
    const r = await call('POST', '/v1/auth/session', { body: '{bad json' });
    assert.equal(r.status, 400);
    isErrorEnvelope(r.json, 'bad_request');
  });

  test('no token / garbage token → 401', async () => {
    isErrorEnvelope((await call('GET', '/v1/collector')).json, 'unauthorized');
    const r = await call('GET', '/v1/collector', { token: 'garbage' });
    assert.equal(r.status, 401);
  });

  test('sign out revokes the token immediately', async () => {
    const s = await signIn();
    assert.equal((await call('GET', '/v1/collector', { token: s.accessToken })).status, 200);
    assert.equal((await call('DELETE', '/v1/auth/session', { token: s.accessToken })).status, 204);
    assert.equal((await call('GET', '/v1/collector', { token: s.accessToken })).status, 401);
  });

  test('refresh rotates tokens and retires the old refresh token', async () => {
    const s = await signIn();
    const r = await call('POST', '/v1/auth/refresh', { body: { refreshToken: s.refreshToken } });
    assert.equal(r.status, 200);
    assert.notEqual(r.json.refreshToken, s.refreshToken);
    assert.equal((await call('GET', '/v1/collector', { token: r.json.accessToken })).status, 200);
    const again = await call('POST', '/v1/auth/refresh', { body: { refreshToken: s.refreshToken } });
    assert.equal(again.status, 401);
  });
});

describe('Collector', () => {
  test('GET and PATCH /collector', async () => {
    const { accessToken: token } = await signIn();
    const r = await call('GET', '/v1/collector', { token });
    assert.deepEqual(Object.keys(r.json).sort(), ['createdAt', 'displayName', 'email', 'id', 'privateAccess']);
    assert.equal(r.json.privateAccess, false);
    const vip = await signIn('vip@example.com');
    assert.equal(vip.collector.privateAccess, true, 'the server owns private access');

    const p = await call('PATCH', '/v1/collector', { token, body: { displayName: 'Alex M.' } });
    assert.equal(p.status, 200);
    assert.equal(p.json.displayName, 'Alex M.');
    await call('PATCH', '/v1/collector', { token, body: { displayName: 'Alex Morgan' } });

    const bad = await call('PATCH', '/v1/collector', { token, body: { displayName: '' } });
    assert.equal(bad.status, 422);
    const extra = await call('PATCH', '/v1/collector', { token, body: { email: 'x@y.z' } });
    assert.equal(extra.status, 422);
  });
});

describe('Collection', () => {
  let token;
  before(async () => {
    token = (await signIn()).accessToken;
  });

  test('GET /wings: open collection A–Z, no Private rooms for a public account', async () => {
    const r = await call('GET', '/v1/wings', { token });
    assert.equal(r.status, 200);
    const items = r.json.items;
    assert.equal(items.length, 11);
    assert.ok(items.every((w) => w.tier !== 'boutique'));
    const names = items.map((w) => w.name);
    assert.deepEqual(names, [...names].sort((a, b) => a.toLowerCase().localeCompare(b.toLowerCase())));
    assert.deepEqual(items.slice(0, 3).map((w) => w.slug), ['aston-martin', 'bugatti', 'ferrari']);

    for (const w of items) {
      assert.deepEqual(Object.keys(w).sort(),
        ['accent', 'country', 'doorImageUrl', 'grammar', 'line', 'logoHasColour', 'logoUrl', 'name', 'slug', 'tier', 'workCount']);
      assert.ok(w.accent === null || /^#[0-9A-F]{6}$/.test(w.accent), `${w.slug} accent`);
      assert.match(w.logoUrl, /^https?:\/\//);
      assert.ok(w.line.length <= 180);
      assert.ok(w.country.length > 0);
    }
    const ferrari = items.find((w) => w.slug === 'ferrari');
    assert.equal(ferrari.grammar, 'grid');
    assert.equal(ferrari.country, 'Italy');
    assert.equal(ferrari.accent, '#3A1114');
    assert.equal(ferrari.workCount, 4);
    assert.equal(items.find((w) => w.slug === 'mclaren').logoHasColour, false);
    assert.equal(items.find((w) => w.slug === 'bugatti').grammar, 'salon');
  });

  test('invited collector gets all 17 rooms, Private last and A–Z', async () => {
    const vip = (await signIn('vip@example.com')).accessToken;
    const items = (await call('GET', '/v1/wings', { token: vip })).json.items;
    assert.equal(items.length, 17);
    assert.deepEqual(items.slice(11).map((w) => w.slug),
      ['apollo', 'czinger', 'de-tomaso', 'hennessey', 'pininfarina', 'zenvo']);
    for (const w of items.filter((x) => x.grammar === 'crest')) assert.equal(w.workCount, 0);
  });

  test('media URLs actually serve the image (also paths with spaces)', async () => {
    for (const slug of ['ferrari', 'aston-martin']) {
      const { json } = await call('GET', `/v1/wings/${slug}`, { token });
      for (const url of [json.logoUrl, json.doorImageUrl]) {
        assert.ok(!url.includes(' '), 'URL must be encoded');
        const res = await fetch(url.replace(/^https?:\/\/[^/]+/, base));
        assert.equal(res.status, 200, url);
        assert.match(res.headers.get('content-type'), /^image\//);
      }
    }
    const work = (await call('GET', '/v1/wings/porsche/works', { token })).json.items[0];
    assert.equal((await fetch(work.imageUrl.replace(/^https?:\/\/[^/]+/, base))).status, 200);
    assert.equal((await fetch(`${base}/assets/videos/Car_backface.mp4`)).status, 404, 'only image folders are served');
    assert.equal((await fetch(`${base}/assets/logos/../../pubspec.yaml`)).status, 404);
  });

  test('GET /wings/:slug and unknown slug', async () => {
    assert.equal((await call('GET', '/v1/wings/porsche', { token })).json.grammar, 'archive');
    const r = await call('GET', '/v1/wings/tesla', { token });
    assert.equal(r.status, 404);
    isErrorEnvelope(r.json, 'not_found');
    assert.equal((await call('GET', '/v1/wings/BAD_slug!', { token })).status, 404);
  });

  test('GET /wings/:slug/works returns works in position order', async () => {
    const r = await call('GET', '/v1/wings/ferrari/works', { token });
    assert.equal(r.status, 200);
    assert.deepEqual(r.json.items.map((w) => w.model), ['12Cilindri', '296 GTB', 'F8 Tributo', 'SF90 Stradale']);
    for (const w of r.json.items) {
      assert.deepEqual(Object.keys(w).sort(),
        ['alt', 'id', 'imageHeight', 'imageUrl', 'imageWidth', 'model', 'note', 'plateHeight', 'plateUrl',
          'plateWidth', 'position', 'slug', 'wingSlug', 'year']);
      assert.equal(typeof w.year, 'number');
      assert.ok(w.imageWidth > 0 && w.imageHeight > 0);
      assert.ok(w.plateWidth > 0 && w.plateHeight > 0);
      assert.match(w.plateUrl, /-2\.jpg$/);
      assert.equal(w.id, `wrk_${w.slug}`, 'ids stay stable across reseeds');
    }
    assert.equal(r.json.items[0].slug, 'ferrari-12cilindri');
    // Không có giá, km, màu xe hay thông số.
    const vip = (await signIn('vip@example.com')).accessToken;
    const crest = await call('GET', '/v1/wings/czinger/works', { token: vip });
    assert.deepEqual(crest.json.items, []);
  });

  test('GET /works search, filter, pagination', async () => {
    const all = await call('GET', '/v1/works?limit=100', { token });
    assert.equal(all.json.items.length, 38, '39 works minus the one Apollo work held privately');
    assert.equal(all.json.nextCursor, null);

    const q = await call('GET', '/v1/works?q=sf90', { token });
    assert.deepEqual(q.json.items.map((w) => w.model), ['SF90 Stradale']);

    const byMarque = await call('GET', '/v1/works?q=lambo', { token });
    assert.equal(byMarque.json.items.length, 4);

    const both = await call('GET', '/v1/works?q=ferrari%20296', { token });
    assert.deepEqual(both.json.items.map((w) => w.model), ['296 GTB']);

    const accent = await call('GET', `/v1/works?q=${encodeURIComponent('Huracán')}`, { token });
    assert.deepEqual(accent.json.items.map((w) => w.model), ['Huracán STO']);

    const wing = await call('GET', '/v1/works?wing=porsche', { token });
    assert.equal(wing.json.items.length, 2);

    const pct = await call('GET', '/v1/works?q=%25', { token });
    assert.equal(pct.json.items.length, 0, '% must be matched literally');

    const def = await call('GET', '/v1/works', { token });
    assert.equal(def.json.items.length, 38, 'all 38 fit under the default limit of 40');
    const ids = [];
    let cursor;
    let pages = 0;
    do {
      const page = await call('GET', `/v1/works?limit=10${cursor ? `&cursor=${cursor}` : ''}`, { token });
      ids.push(...page.json.items.map((w) => w.id));
      cursor = page.json.nextCursor;
      pages += 1;
    } while (cursor);
    assert.equal(pages, 4);
    assert.equal(new Set(ids).size, 38);

    assert.equal((await call('GET', '/v1/works?limit=0', { token })).status, 422);
    assert.equal((await call('GET', '/v1/works?limit=101', { token })).status, 422);
    assert.equal((await call('GET', `/v1/works?q=${'x'.repeat(121)}`, { token })).status, 422);
    assert.equal((await call('GET', '/v1/works?cursor=@@@', { token })).status, 400);
  });

  test('GET /works/:id', async () => {
    const list = await call('GET', '/v1/wings/lamborghini/works', { token });
    const one = await call('GET', `/v1/works/${list.json.items[0].id}`, { token });
    assert.equal(one.status, 200);
    assert.equal(one.json.model, 'Revuelto');
    assert.equal((await call('GET', '/v1/works/wrk_missing', { token })).status, 404);
  });

  test('collection requires a session', async () => {
    assert.equal((await call('GET', '/v1/wings')).status, 401);
    assert.equal((await call('GET', '/v1/works')).status, 401);
  });
});

describe('Boutique access is decided by the API', () => {
  let regular;
  let vip;
  before(async () => {
    await pool.query(
      `INSERT INTO works (id, wing_slug, slug, model, year, image_path, image_width, image_height, alt, position)
       VALUES ('wrk_TEST_BOUTIQUE', 'zenvo', 'test-zenvo', 'TSR-S', 2018, 'assets/collections/zenvo-door.jpg', 10, 10, 'test', 1)`,
    );
    regular = (await signIn()).accessToken;
    vip = (await signIn('vip@example.com')).accessToken;
  });

  test('regular collector neither sees nor enters a Private room', async () => {
    const wings = await call('GET', '/v1/wings', { token: regular });
    assert.ok(!wings.json.items.some((w) => w.slug === 'zenvo'));
    assert.equal((await call('GET', '/v1/wings/zenvo', { token: regular })).status, 403);
    assert.equal((await call('GET', '/v1/wings/apollo/works', { token: regular })).status, 403);
    const r = await call('GET', '/v1/wings/zenvo/works', { token: regular });
    assert.equal(r.status, 403);
    isErrorEnvelope(r.json, 'forbidden');
    assert.equal((await call('GET', '/v1/works/wrk_TEST_BOUTIQUE', { token: regular })).status, 403);
    assert.equal((await call('PUT', '/v1/saved/wrk_TEST_BOUTIQUE', { token: regular })).status, 403);
    const search = await call('GET', '/v1/works?q=TSR', { token: regular });
    assert.equal(search.json.items.length, 0);
  });

  test('invited collector can enter', async () => {
    const r = await call('GET', '/v1/wings/zenvo/works', { token: vip });
    assert.equal(r.status, 200);
    assert.equal(r.json.items.length, 1);
    const search = await call('GET', '/v1/works?q=TSR', { token: vip });
    assert.equal(search.json.items.length, 1);
  });
});

describe('Saved', () => {
  test('save, list newest first, idempotent, remove', async () => {
    const { accessToken: token } = await signIn();
    const works = (await call('GET', '/v1/wings/ferrari/works', { token })).json.items;
    for (const w of works) await call('DELETE', `/v1/saved/${w.id}`, { token });

    const a = await call('PUT', `/v1/saved/${works[0].id}`, { token });
    assert.equal(a.status, 200);
    assert.deepEqual(Object.keys(a.json).sort(), ['savedAt', 'workId']);
    assert.match(a.json.savedAt, ISO);
    await new Promise((r) => setTimeout(r, 1100));
    await call('PUT', `/v1/saved/${works[1].id}`, { token });

    const again = await call('PUT', `/v1/saved/${works[0].id}`, { token });
    assert.equal(again.status, 200);
    assert.equal(again.json.savedAt, a.json.savedAt, 'saving twice keeps the first timestamp');

    const list = await call('GET', '/v1/saved', { token });
    assert.deepEqual(list.json.items.map((s) => s.workId), [works[1].id, works[0].id]);

    assert.equal((await call('DELETE', `/v1/saved/${works[0].id}`, { token })).status, 204);
    assert.equal((await call('DELETE', `/v1/saved/${works[0].id}`, { token })).status, 204);
    assert.equal((await call('GET', '/v1/saved', { token })).json.items.length, 1);
    await call('DELETE', `/v1/saved/${works[1].id}`, { token });

    assert.equal((await call('PUT', '/v1/saved/wrk_missing', { token })).status, 404);
  });

  test('saved lists are private to each collector', async () => {
    const alex = (await signIn()).accessToken;
    const vip = (await signIn('vip@example.com')).accessToken;
    const work = (await call('GET', '/v1/wings/porsche/works', { token: alex })).json.items[0];
    await call('PUT', `/v1/saved/${work.id}`, { token: alex });
    const vipList = await call('GET', '/v1/saved', { token: vip });
    assert.ok(!vipList.json.items.some((s) => s.workId === work.id));
    await call('DELETE', `/v1/saved/${work.id}`, { token: alex });
  });
});

describe('Enquiries', () => {
  let token;
  const valid = {
    kind: 'private_enquiry',
    subject: 'Ferrari',
    name: 'Alex Morgan',
    email: 'alex@example.com',
    message: 'I would like to discuss this automobile.',
  };
  before(async () => {
    token = (await signIn()).accessToken;
  });

  test('creates a receipt (201)', async () => {
    const r = await call('POST', '/v1/enquiries', { token, body: valid });
    assert.equal(r.status, 201);
    assert.deepEqual(Object.keys(r.json).sort(), ['createdAt', 'id', 'status']);
    assert.match(r.json.id, /^enq_/);
    assert.equal(r.json.status, 'received');
  });

  test('all three kinds, optional workId and preferredTiming', async () => {
    const work = (await call('GET', '/v1/wings/ferrari/works', { token })).json.items[0];
    for (const kind of ['private_viewing', 'private_enquiry', 'bespoke_sourcing']) {
      const r = await call('POST', '/v1/enquiries', {
        token,
        body: { ...valid, kind, workId: work.id, preferredTiming: 'Weekday afternoons' },
      });
      assert.equal(r.status, 201, kind);
    }
    // subject có thể rỗng (form "Enquiry about" không bắt buộc trong UI)
    assert.equal((await call('POST', '/v1/enquiries', { token, body: { ...valid, subject: '' } })).status, 201);
  });

  test('each form sends exactly what its fields hold', async () => {
    // Form "Request a private viewing": Automobile, name, email, Preferred timing.
    const viewing = await call('POST', '/v1/enquiries', {
      token,
      body: { kind: 'private_viewing', subject: 'Ferrari 12Cilindri', workId: 'wrk_ferrari-12cilindri',
        name: 'Alex Morgan', email: 'alex@example.com', preferredTiming: 'Weekday afternoons' },
    });
    assert.equal(viewing.status, 201, JSON.stringify(viewing.json));

    // Form "A particular vision": Marque / model, Your preferences (→ message), name, email.
    const sourcing = await call('POST', '/v1/enquiries', {
      token,
      body: { kind: 'bespoke_sourcing', subject: 'Porsche 911', name: 'Alex Morgan', email: 'alex@example.com' },
    });
    assert.equal(sourcing.status, 201, 'preferences are optional');

    // Viewing and sourcing still need the automobile; only the enquiry form may leave it empty.
    for (const kind of ['private_viewing', 'bespoke_sourcing']) {
      const r = await call('POST', '/v1/enquiries', {
        token,
        body: { kind, subject: '', name: 'Alex Morgan', email: 'alex@example.com' },
      });
      assert.equal(r.status, 422, kind);
      assert.equal(r.json.error.details.field, 'subject');
    }
    const noMessage = await call('POST', '/v1/enquiries', {
      token,
      body: { kind: 'private_enquiry', name: 'Alex Morgan', email: 'alex@example.com' },
    });
    assert.equal(noMessage.status, 422);
    assert.equal(noMessage.json.error.details.field, 'message');
  });

  test('Idempotency-Key returns the same receipt; reuse with another body → 409', async () => {
    const key = `test-${Date.now()}`;
    const headers = { 'Idempotency-Key': key };
    const a = await call('POST', '/v1/enquiries', { token, body: valid, headers });
    const b = await call('POST', '/v1/enquiries', { token, body: valid, headers });
    assert.equal(a.status, 201);
    assert.equal(b.status, 201);
    assert.equal(a.json.id, b.json.id);
    const { rows } = await pool.query('SELECT count(*)::int AS n FROM enquiries WHERE idempotency_key = $1', [key]);
    assert.equal(rows[0].n, 1);

    const c = await call('POST', '/v1/enquiries', { token, body: { ...valid, message: 'Different' }, headers });
    assert.equal(c.status, 409);
    isErrorEnvelope(c.json, 'conflict');

    const short = await call('POST', '/v1/enquiries', { token, body: valid, headers: { 'Idempotency-Key': 'abc' } });
    assert.equal(short.status, 422);
  });

  test('validation', async () => {
    const cases = [
      [{ ...valid, kind: 'test_drive' }, 'kind'],
      [{ ...valid, email: 'nope' }, 'email'],
      [{ ...valid, name: '  ' }, 'name'],
      [{ ...valid, message: '' }, 'message'],
      [{ ...valid, message: 'x'.repeat(4001) }, 'message'],
      [{ ...valid, subject: 'x'.repeat(161) }, 'subject'],
      [{ ...valid, workId: 'wrk_missing' }, 'workId'],
      [{ ...valid, price: 1 }, 'price'],
    ];
    for (const [body, field] of cases) {
      const r = await call('POST', '/v1/enquiries', { token, body });
      assert.equal(r.status, 422, field);
      assert.equal(r.json.error.details.field, field);
    }
    assert.equal((await call('POST', '/v1/enquiries', { body: valid })).status, 401);
  });
});

describe('Rate limit', () => {
  test('too many failed sign-ins → 429 with Retry-After', async () => {
    let last;
    for (let i = 0; i < 11; i += 1) {
      last = await call('POST', '/v1/auth/session', { body: { email: 'ratelimit@example.com', password: 'wrongpass' } });
    }
    assert.equal(last.status, 429);
    isErrorEnvelope(last.json, 'rate_limited');
    assert.ok(Number(last.headers.get('retry-after')) > 0);
  });
});
