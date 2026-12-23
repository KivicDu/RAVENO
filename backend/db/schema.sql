-- RAVENO database schema (PostgreSQL 14+)
-- Khớp với docs/openapi.yaml 0.1.0-draft trong repo Flutter.
-- Chạy lại file này sẽ XOÁ và tạo lại toàn bộ bảng (dùng cho môi trường dev).

DROP TABLE IF EXISTS enquiries CASCADE;
DROP TABLE IF EXISTS saved_works CASCADE;
DROP TABLE IF EXISTS works CASCADE;
DROP TABLE IF EXISTS wings CASCADE;
DROP TABLE IF EXISTS sessions CASCADE;
DROP TABLE IF EXISTS collectors CASCADE;
DROP TYPE IF EXISTS wing_tier CASCADE;
DROP TYPE IF EXISTS wing_grammar CASCADE;
DROP TYPE IF EXISTS enquiry_kind CASCADE;

CREATE TYPE wing_tier AS ENUM ('supercar', 'hypercar', 'boutique');
-- 'salon' có trong lib/data/exhibition.dart (develop) nhưng CHƯA có trong enum
-- của docs/openapi.yaml. Client tự lùi về 'grid' với giá trị lạ, nên vẫn an toàn.
CREATE TYPE wing_grammar AS ENUM ('grid', 'wedge', 'archive', 'salon', 'crest');
CREATE TYPE enquiry_kind AS ENUM ('private_viewing', 'private_enquiry', 'bespoke_sourcing');

-- Người dùng đã đăng nhập (Collector trong contract).
CREATE TABLE collectors (
  id              TEXT PRIMARY KEY,
  email           TEXT NOT NULL UNIQUE CHECK (email = lower(email)),
  display_name    VARCHAR(120) NOT NULL CHECK (length(display_name) >= 1),
  password_hash   TEXT NOT NULL,
  -- Boutique chỉ dành cho khách được mời; API quyết định, không phải client.
  boutique_access BOOLEAN NOT NULL DEFAULT false,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Mỗi lần đăng nhập là một session. DELETE /auth/session đặt revoked_at.
CREATE TABLE sessions (
  id                 TEXT PRIMARY KEY,
  collector_id       TEXT NOT NULL REFERENCES collectors(id) ON DELETE CASCADE,
  refresh_token_hash TEXT NOT NULL UNIQUE,
  created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
  expires_at         TIMESTAMPTZ NOT NULL,
  revoked_at         TIMESTAMPTZ
);
CREATE INDEX sessions_collector_idx ON sessions (collector_id);

-- Một phòng của một hãng xe (Wing).
CREATE TABLE wings (
  slug            TEXT PRIMARY KEY CHECK (slug ~ '^[a-z0-9-]+$'),
  name            TEXT NOT NULL,
  country         TEXT NOT NULL,
  tier            wing_tier NOT NULL,
  logo_path       TEXT NOT NULL,
  logo_has_colour BOOLEAN NOT NULL DEFAULT false,
  door_image_path TEXT,                      -- NULL khi hãng chưa có ảnh cửa
  line            VARCHAR(180) NOT NULL,
  grammar         wing_grammar NOT NULL,
  -- Màu đường kẻ của hãng trên trang chi tiết xe, dạng #RRGGBB.
  accent          TEXT CHECK (accent ~ '^#[0-9A-F]{6}$'),
  display_order   INTEGER NOT NULL UNIQUE
);

-- Một tác phẩm treo trên tường (Work). Cố ý KHÔNG có giá, số km, màu, thông số.
CREATE TABLE works (
  id           TEXT PRIMARY KEY,
  wing_slug    TEXT NOT NULL REFERENCES wings(slug) ON DELETE CASCADE,
  model        TEXT NOT NULL,
  year         INTEGER NOT NULL CHECK (year BETWEEN 1885 AND 2100),
  slug         TEXT NOT NULL UNIQUE,         -- tên file ảnh, vd ferrari-sf90-stradale
  image_path   TEXT NOT NULL,                -- ảnh bìa (…-1.jpg), trả về làm imageUrl
  image_width  INTEGER NOT NULL CHECK (image_width >= 1),
  image_height INTEGER NOT NULL CHECK (image_height >= 1),
  alt          TEXT NOT NULL,
  position     INTEGER NOT NULL CHECK (position >= 0),
  -- Ảnh thứ hai (…-2.jpg) và câu giới thiệu của hãng, hiện ở trang chi tiết.
  plate_path   TEXT,
  plate_width  INTEGER CHECK (plate_width >= 1),
  plate_height INTEGER CHECK (plate_height >= 1),
  note         TEXT,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX works_wing_position_idx ON works (wing_slug, position, id);

-- Danh sách đã lưu của từng collector.
CREATE TABLE saved_works (
  collector_id TEXT NOT NULL REFERENCES collectors(id) ON DELETE CASCADE,
  work_id      TEXT NOT NULL REFERENCES works(id) ON DELETE CASCADE,
  saved_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (collector_id, work_id)
);
CREATE INDEX saved_works_recent_idx ON saved_works (collector_id, saved_at DESC);

-- Yêu cầu xem xe / hỏi riêng / tìm xe theo yêu cầu.
CREATE TABLE enquiries (
  id               TEXT PRIMARY KEY,
  collector_id     TEXT NOT NULL REFERENCES collectors(id) ON DELETE CASCADE,
  kind             enquiry_kind NOT NULL,
  subject          VARCHAR(160) NOT NULL,
  work_id          TEXT REFERENCES works(id) ON DELETE SET NULL,
  name             VARCHAR(120) NOT NULL,
  email            TEXT NOT NULL,
  message          VARCHAR(4000) NOT NULL,
  preferred_timing VARCHAR(160),
  status           TEXT NOT NULL DEFAULT 'received',
  idempotency_key  VARCHAR(128),
  request_hash     TEXT,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (collector_id, idempotency_key)
);
CREATE INDEX enquiries_collector_idx ON enquiries (collector_id, created_at DESC);
