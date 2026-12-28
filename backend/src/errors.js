// Mọi phản hồi lỗi dùng chung một dạng:
// { "error": { "code": "...", "message": "...", "details": {...} } }

const STATUS = {
  bad_request: 400,
  unauthorized: 401,
  forbidden: 403,
  not_found: 404,
  conflict: 409,
  validation_failed: 422,
  rate_limited: 429,
  internal: 500,
};

export class ApiError extends Error {
  constructor(code, message, details, headers) {
    super(message);
    this.code = code;
    this.status = STATUS[code] ?? 500;
    this.details = details;
    this.headers = headers;
  }
}

export const badRequest = (message, details) => new ApiError('bad_request', message, details);
export const unauthorized = (message = 'Please sign in again.') => new ApiError('unauthorized', message);
export const forbidden = (message = 'This room is held for invited collectors.') => new ApiError('forbidden', message);
export const notFound = (message = 'Not found.') => new ApiError('not_found', message);
export const conflict = (message, details) => new ApiError('conflict', message, details);
export const invalid = (field, message) => new ApiError('validation_failed', message, { field });
export const rateLimited = (retryAfter) =>
  new ApiError('rate_limited', 'Please wait a moment and try again.', undefined, {
    'Retry-After': String(retryAfter),
  });

export function notFoundHandler(req, res) {
  res.status(404).json({ error: { code: 'not_found', message: 'Not found.' } });
}

// eslint-disable-next-line no-unused-vars
export function errorHandler(err, req, res, next) {
  if (err instanceof ApiError) {
    if (err.headers) res.set(err.headers);
    const body = { code: err.code, message: err.message };
    if (err.details) body.details = err.details;
    return res.status(err.status).json({ error: body });
  }
  // JSON gửi lên bị hỏng hoặc quá lớn
  if (err?.type === 'entity.parse.failed') {
    return res.status(400).json({ error: { code: 'bad_request', message: 'The request body is not valid JSON.' } });
  }
  if (err?.type === 'entity.too.large') {
    return res.status(400).json({ error: { code: 'bad_request', message: 'The request body is too large.' } });
  }
  console.error('[raveno] unexpected error', err);
  return res.status(500).json({ error: { code: 'internal', message: 'Something went wrong on our side.' } });
}
