import { badRequest, invalid } from './errors.js';

// Cùng regex với app Flutter (login.dart, forms.dart) để hai bên đồng nhất.
export const EMAIL_RE = /^[^@\s]+@[^@\s]+\.[^@\s]+$/;

/** Body phải là object JSON và không có field ngoài danh sách cho phép. */
export function body(req, allowed) {
  const value = req.body;
  if (value === undefined || value === null || typeof value !== 'object' || Array.isArray(value)) {
    throw badRequest('Expected a JSON object.');
  }
  for (const key of Object.keys(value)) {
    if (!allowed.includes(key)) throw invalid(key, `Unknown field: ${key}.`);
  }
  return value;
}

/**
 * Kiểm tra một field chuỗi.
 * opts: { required, min, max, email, trim, message }
 */
export function str(obj, field, opts = {}) {
  const { required = false, min = 0, max = Infinity, email = false } = opts;
  const raw = obj[field];
  if (raw === undefined || raw === null) {
    if (required) throw invalid(field, opts.message ?? 'This field is required.');
    return undefined;
  }
  if (typeof raw !== 'string') throw invalid(field, opts.message ?? `${field} must be text.`);
  const value = opts.trim === false ? raw : raw.trim();
  if (value.length < min) {
    throw invalid(field, opts.message ?? (min <= 1 ? 'This field is required.' : `Use at least ${min} characters.`));
  }
  if (value.length > max) throw invalid(field, `Use at most ${max} characters.`);
  if (email && !EMAIL_RE.test(value)) throw invalid(field, 'Enter a valid email address.');
  return value;
}
