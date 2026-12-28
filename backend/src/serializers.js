import { config } from './config.js';

// Chuyển dòng DB (snake_case) sang JSON đúng contract (camelCase).
// Đường dẫn ảnh trong DB là tương đối với gốc repo (vd "assets/logos/SuperCar/
// Aston Martin/…"); client luôn nhận URL tuyệt đối, đã mã hoá dấu cách.

const mediaUrl = (path) =>
  path
    ? `${config.publicBaseUrl}/${path.replace(/^\/+/, '').split('/').map(encodeURIComponent).join('/')}`
    : null;

const iso = (value) => new Date(value).toISOString().replace(/\.\d{3}Z$/, 'Z');

export const collectorJson = (row) => ({
  id: row.id,
  displayName: row.display_name,
  email: row.email,
  // Quyền vào phòng Private do server quyết định; app chỉ phản chiếu.
  privateAccess: row.boutique_access === true,
  createdAt: iso(row.created_at),
});

export const wingJson = (row) => ({
  slug: row.slug,
  name: row.name,
  country: row.country,
  tier: row.tier,
  logoUrl: mediaUrl(row.logo_path),
  logoHasColour: row.logo_has_colour,
  doorImageUrl: mediaUrl(row.door_image_path),
  line: row.line,
  grammar: row.grammar,
  accent: row.accent ?? null,
  workCount: Number(row.work_count ?? 0),
});

export const workJson = (row) => ({
  id: row.id,
  slug: row.slug,
  wingSlug: row.wing_slug,
  model: row.model,
  year: row.year,
  imageUrl: mediaUrl(row.image_path),
  imageWidth: row.image_width,
  imageHeight: row.image_height,
  plateUrl: mediaUrl(row.plate_path),
  plateWidth: row.plate_width ?? null,
  plateHeight: row.plate_height ?? null,
  note: row.note ?? null,
  alt: row.alt,
  position: row.position,
});

export const savedJson = (row) => ({
  workId: row.work_id,
  savedAt: iso(row.saved_at),
});

export const receiptJson = (row) => ({
  id: row.id,
  status: row.status,
  createdAt: iso(row.created_at),
});
