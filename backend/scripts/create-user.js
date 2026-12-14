// Tạo thêm tài khoản (app chưa có màn đăng ký).
// Chạy: npm run create-user -- email@vidu.com "Tên Hiển Thị" matkhau8kytu [--boutique]
import bcrypt from 'bcryptjs';
import { pool } from '../src/db.js';
import { newId } from '../src/ids.js';
import { EMAIL_RE } from '../src/validate.js';

const args = process.argv.slice(2);
const boutique = args.includes('--boutique');
const [email, displayName, password] = args.filter((a) => a !== '--boutique');

if (!email || !displayName || !password || !EMAIL_RE.test(email) || password.length < 8) {
  console.error('Cách dùng: npm run create-user -- <email> "<tên>" <mật khẩu ≥ 8 ký tự> [--boutique]');
  process.exit(1);
}

try {
  await pool.query(
    `INSERT INTO collectors (id, email, display_name, password_hash, boutique_access)
     VALUES ($1,$2,$3,$4,$5)`,
    [newId('col'), email.toLowerCase(), displayName, await bcrypt.hash(password, 10), boutique],
  );
  console.log(`Đã tạo ${email.toLowerCase()}${boutique ? ' (được vào Boutique)' : ''}.`);
} catch (err) {
  console.error(err.code === '23505' ? 'Email này đã có tài khoản.' : `Lỗi: ${err.message}`);
  process.exitCode = 1;
} finally {
  await pool.end();
}
