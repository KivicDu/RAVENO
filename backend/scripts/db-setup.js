// Tạo lại toàn bộ bảng và nạp dữ liệu mẫu.
// Chạy: npm run db:setup
import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import bcrypt from 'bcryptjs';
import { pool, transaction } from '../src/db.js';
import { newId } from '../src/ids.js';
import { collectors, wings } from '../db/seed-data.js';

const root = path.dirname(path.dirname(fileURLToPath(import.meta.url)));

try {
  const schema = await fs.readFile(path.join(root, 'db', 'schema.sql'), 'utf8');

  await transaction(async (db) => {
    await db.query(schema);

    for (const [order, w] of wings.entries()) {
      await db.query(
        `INSERT INTO wings (slug, name, country, tier, logo_path, logo_has_colour, door_image_path, line, grammar, accent, display_order)
         VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11)`,
        [w.slug, w.name, w.country, w.tier, w.logo, w.logoHasColour, w.door, w.line, w.grammar, w.accent, order + 1],
      );
      for (const [position, k] of w.works.entries()) {
        await db.query(
          `INSERT INTO works (id, wing_slug, slug, model, year, image_path, image_width, image_height, alt, position,
                              plate_path, plate_width, plate_height, note)
           VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)`,
          // Mã cố định theo slug: nạp lại dữ liệu không làm hỏng danh sách đã lưu
          // hay đường dẫn app đang giữ. Client vẫn coi mã là chuỗi mờ.
          [`wrk_${k.slug}`, w.slug, k.slug, k.model, k.year, k.image, k.w, k.h, k.alt, position + 1,
            k.plate, k.plateW, k.plateH, k.note],
        );
      }
    }

    for (const c of collectors) {
      await db.query(
        `INSERT INTO collectors (id, email, display_name, password_hash, boutique_access)
         VALUES ($1,$2,$3,$4,$5)`,
        [newId('col'), c.email.toLowerCase(), c.displayName, await bcrypt.hash(c.password, 10), c.boutiqueAccess],
      );
    }
  });

  const works = wings.reduce((n, w) => n + w.works.length, 0);
  console.log(`Xong: ${wings.length} phòng, ${works} tác phẩm, ${collectors.length} tài khoản demo.`);
  for (const c of collectors) console.log(`  ${c.email} / ${c.password}${c.boutiqueAccess ? '  (được vào Boutique)' : ''}`);
} catch (err) {
  console.error('Không tạo được database:', err.message);
  process.exitCode = 1;
} finally {
  await pool.end();
}
