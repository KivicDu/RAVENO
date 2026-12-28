import { Router } from 'express';
import { createLimiter, requireAuth } from '../auth.js';
import { query } from '../db.js';
import { conflict, invalid } from '../errors.js';
import { newId, sha256 } from '../ids.js';
import { receiptJson } from '../serializers.js';
import { body, str } from '../validate.js';

export const enquiriesRouter = Router();

const KINDS = ['private_viewing', 'private_enquiry', 'bespoke_sourcing'];
const FIELDS = ['kind', 'subject', 'workId', 'name', 'email', 'message', 'preferredTiming'];

// 20 yêu cầu mới / giờ cho mỗi collector.
const enquiryLimit = createLimiter({ windowMs: 60 * 60 * 1000, max: 20 });

// POST /v1/enquiries — gửi yêu cầu xem xe / hỏi riêng / tìm xe theo yêu cầu
enquiriesRouter.post('/enquiries', requireAuth, async (req, res) => {
  const input = body(req, FIELDS);

  const kind = input.kind;
  if (!KINDS.includes(kind)) throw invalid('kind', `kind must be one of: ${KINDS.join(', ')}.`);
  // Form xem xe và form tìm xe không có ô lời nhắn bắt buộc: ô "Preferred
  // timing" gửi vào preferredTiming, ô "Your preferences" gửi vào message.
  // Chỉ form Enquire mới bắt buộc lời nhắn, và chỉ form đó được để trống
  // "Enquiry about"; hai form kia bắt buộc tên xe.
  const enquiry = kind === 'private_enquiry';
  const subject = str(input, 'subject', { required: !enquiry, min: enquiry ? 0 : 1, max: 160 }) ?? '';
  const name = str(input, 'name', { required: true, min: 1, max: 120 });
  const email = str(input, 'email', { required: true, email: true });
  const message = str(input, 'message', { required: enquiry, min: enquiry ? 1 : 0, max: 4000 }) ?? '';
  const preferredTiming = str(input, 'preferredTiming', { max: 160 }) || null;
  const workId = str(input, 'workId', { min: 1 }) ?? null;

  if (workId) {
    const found = await query('SELECT 1 FROM works WHERE id = $1', [workId]);
    if (found.rows.length === 0) throw invalid('workId', 'That work is no longer in the collection.');
  }

  // Idempotency-Key: gửi lại cùng key thì trả lại đúng biên nhận cũ,
  // không tạo bản ghi trùng.
  const key = req.get('idempotency-key');
  if (key !== undefined && (key.length < 8 || key.length > 128)) {
    throw invalid('Idempotency-Key', 'Idempotency-Key must be 8 to 128 characters.');
  }
  const requestHash = sha256(JSON.stringify([kind, subject, workId, name, email, message, preferredTiming]));

  if (key) {
    const existing = await query(
      'SELECT * FROM enquiries WHERE collector_id = $1 AND idempotency_key = $2',
      [req.collector.id, key],
    );
    if (existing.rows.length) {
      if (existing.rows[0].request_hash !== requestHash) {
        throw conflict('This Idempotency-Key was already used for a different request.');
      }
      return res.status(201).json(receiptJson(existing.rows[0]));
    }
  }

  // Chỉ tính giới hạn tốc độ cho yêu cầu mới, không tính lần gửi lại.
  enquiryLimit.check(req.collector.id);
  enquiryLimit.hit(req.collector.id);

  const { rows } = await query(
    `INSERT INTO enquiries
       (id, collector_id, kind, subject, work_id, name, email, message,
        preferred_timing, idempotency_key, request_hash)
     VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11)
     ON CONFLICT (collector_id, idempotency_key) DO NOTHING
     RETURNING *`,
    [newId('enq'), req.collector.id, kind, subject, workId, name, email, message,
      preferredTiming, key ?? null, requestHash],
  );
  if (rows.length === 0) {
    // Hai lần gửi cùng key đến cùng lúc: trả biên nhận của lần thắng.
    const again = await query(
      'SELECT * FROM enquiries WHERE collector_id = $1 AND idempotency_key = $2',
      [req.collector.id, key],
    );
    return res.status(201).json(receiptJson(again.rows[0]));
  }
  res.status(201).json(receiptJson(rows[0]));
});
