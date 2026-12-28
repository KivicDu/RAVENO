import crypto from 'node:crypto';

// ID dạng ULID có tiền tố (col_, wrk_, enq_, ses_), giống ví dụ trong contract.
// Client coi ID là chuỗi mờ, không được phân tích.
const ALPHABET = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

export function ulid(now = Date.now()) {
  let time = '';
  let t = now;
  for (let i = 0; i < 10; i += 1) {
    time = ALPHABET[t % 32] + time;
    t = Math.floor(t / 32);
  }
  const bytes = crypto.randomBytes(16);
  let rand = '';
  for (let i = 0; i < 16; i += 1) rand += ALPHABET[bytes[i] % 32];
  return time + rand;
}

export const newId = (prefix) => `${prefix}_${ulid()}`;

export const randomToken = () => crypto.randomBytes(32).toString('base64url');

export const sha256 = (value) => crypto.createHash('sha256').update(value).digest('hex');
