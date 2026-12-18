import crypto from 'crypto';
import { query, getSessionUser, setCors, readJsonBody } from './_lib/db.js';

function generateCode(len = 6) {
  const chars = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  const bytes = crypto.randomBytes(len);
  let out = '';
  for (let i = 0; i < len; i++) out += chars[bytes[i] % chars.length];
  return out;
}

export default async function handler(req, res) {
  setCors(res);
  if (req.method === 'OPTIONS') return res.status(200).end();

  try {
    const sess = getSessionUser(req);

    // GET: list or resolve
    if (req.method === 'GET') {
      const code = String(req.query?.code || '').trim();
      if (code) {
        const r = await query(
          'SELECT id, original_url, short_code, clicks, created_at FROM short_urls WHERE short_code = $1 LIMIT 1',
          [code]
        );
        if (!r.rows.length) {
          return res.status(404).json({ success: false, message: 'ไม่พบลิงก์ย่อนี้ในระบบ' });
        }
        return res.status(200).json({ success: true, data: r.rows[0] });
      }

      const userId = sess?.id || (req.query?.user_id ? Number(req.query.user_id) : null);
      const r = userId
        ? await query(
            'SELECT id, original_url, short_code, clicks, created_at FROM short_urls WHERE user_id = $1 ORDER BY created_at DESC LIMIT 50',
            [userId]
          )
        : await query(
            'SELECT id, original_url, short_code, clicks, created_at FROM short_urls ORDER BY created_at DESC LIMIT 20'
          );
      return res.status(200).json({ success: true, data: r.rows });
    }

    // POST: create short link
    if (req.method === 'POST') {
      const body = await readJsonBody(req);
      let originalUrl = String(body.original_url || body.url || '').trim();
      const customCode = String(body.custom_code || '').trim().replace(/[^a-zA-Z0-9_-]/g, '');

      if (!originalUrl) {
        return res.status(400).json({ success: false, message: 'กรุณาระบุ URL ที่ต้องการย่อ' });
      }
      if (!/^https?:\/\//i.test(originalUrl)) {
        originalUrl = 'https://' + originalUrl;
      }
      try {
        new URL(originalUrl);
      } catch {
        return res.status(400).json({ success: false, message: 'รูปแบบ URL ไม่ถูกต้อง' });
      }

      let code = customCode || generateCode(6);
      if (customCode) {
        if (customCode.length < 3 || customCode.length > 24) {
          return res.status(400).json({ success: false, message: 'รหัสกำหนดเองต้องยาว 3–24 ตัวอักษร' });
        }
        const dup = await query('SELECT id FROM short_urls WHERE short_code = $1 LIMIT 1', [code]);
        if (dup.rows.length) {
          return res.status(409).json({ success: false, message: 'รหัสลิงก์นี้ถูกใช้แล้ว กรุณาเปลี่ยนรหัสใหม่' });
        }
      } else {
        for (let i = 0; i < 5; i++) {
          const dup = await query('SELECT id FROM short_urls WHERE short_code = $1 LIMIT 1', [code]);
          if (!dup.rows.length) break;
          code = generateCode(7);
        }
      }

      const userId = sess?.id || (body.user_id ? Number(body.user_id) : null);
      const ins = await query(
        `INSERT INTO short_urls (user_id, original_url, short_code, clicks)
         VALUES ($1, $2, $3, 0)
         RETURNING id, user_id, original_url, short_code, clicks, created_at`,
        [userId, originalUrl, code]
      );
      return res.status(200).json({ success: true, data: ins.rows[0] });
    }

    // DELETE: delete short link
    if (req.method === 'DELETE') {
      const code = String(req.query?.code || '').trim();
      if (!code) return res.status(400).json({ success: false, message: 'Missing code' });
      await query('DELETE FROM short_urls WHERE short_code = $1', [code]);
      return res.status(200).json({ success: true });
    }

    return res.status(405).json({ success: false, message: 'Method not allowed' });
  } catch (err) {
    console.error('[api/shorten]', err);
    return res.status(500).json({ success: false, message: 'Server error: ' + err.message });
  }
}
