import crypto from 'crypto';
import { query, hashPassword, getSessionUser, setCors, readJsonBody } from './_lib/db.js';

async function requireAdmin(req) {
  const sess = getSessionUser(req);
  if (!sess?.id) return null;
  const r = await query('SELECT id, role FROM users WHERE id = $1 LIMIT 1', [sess.id]);
  if (!r.rows.length || r.rows[0].role !== 'admin') return null;
  return r.rows[0];
}

export default async function handler(req, res) {
  setCors(res);
  if (req.method === 'OPTIONS') return res.status(200).end();

  try {
    const admin = await requireAdmin(req);
    if (!admin) {
      return res.status(403).json({ success: false, message: 'Unauthorized Access (Admin Only)' });
    }

    const body = req.method === 'POST' ? await readJsonBody(req) : {};
    const action = req.query?.action || body.action || '';

    if (action === 'list') {
      const r = await query(
        `SELECT id, full_name, username, email, role, provider, storage_used, max_storage, can_use_ytdl, ytdl_limits, created_at
         FROM users ORDER BY created_at DESC`
      );
      return res.status(200).json({ success: true, data: r.rows });
    }

    if (action === 'update') {
      const id = Number(body.id || 0);
      if (!id) return res.status(400).json({ success: false, message: 'User ID required' });

      const sets = ['updated_at = NOW()'];
      const vals = [];
      let idx = 1;

      if ('role' in body) {
        if (id === admin.id && body.role !== 'admin') {
          return res.status(400).json({ success: false, message: 'ไม่สามารถลดสิทธิ์ตัวเองได้' });
        }
        sets.push(`role = $${idx++}`);
        vals.push(body.role);
      }
      if ('max_storage' in body) {
        sets.push(`max_storage = $${idx++}`);
        vals.push(Number(body.max_storage));
      }
      if ('can_use_ytdl' in body) {
        sets.push(`can_use_ytdl = $${idx++}`);
        vals.push(Boolean(Number(body.can_use_ytdl)));
      }
      if ('full_name' in body) {
        sets.push(`full_name = $${idx++}`);
        vals.push(String(body.full_name || '').trim());
      }
      if ('email' in body) {
        const email = String(body.email || '').trim().toLowerCase();
        if (email) {
          const dup = await query('SELECT id FROM users WHERE email = $1 AND id != $2 LIMIT 1', [email, id]);
          if (dup.rows.length) return res.status(409).json({ success: false, message: 'อีเมลนี้ถูกใช้งานแล้ว' });
        }
        sets.push(`email = $${idx++}`);
        vals.push(email);
      }
      if ('username' in body) {
        const username = String(body.username || '').trim().toLowerCase() || null;
        if (username) {
          const dup = await query('SELECT id FROM users WHERE username = $1 AND id != $2 LIMIT 1', [username, id]);
          if (dup.rows.length) return res.status(409).json({ success: false, message: 'Username นี้ถูกใช้งานแล้ว' });
        }
        sets.push(`username = $${idx++}`);
        vals.push(username);
      }
      if ('ytdl_limits' in body) {
        sets.push(`ytdl_limits = $${idx++}`);
        vals.push(typeof body.ytdl_limits === 'string' ? body.ytdl_limits : JSON.stringify(body.ytdl_limits || {}));
      }

      vals.push(id);
      await query(`UPDATE users SET ${sets.join(', ')} WHERE id = $${idx}`, vals);
      return res.status(200).json({ success: true, message: 'อัปเดตข้อมูลแล้ว' });
    }

    if (action === 'reset_password') {
      const id = Number(body.id || 0);
      if (!id) return res.status(400).json({ success: false, message: 'User ID required' });
      const chars = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789!@#$';
      const bytes = crypto.randomBytes(12);
      let newPass = '';
      for (let i = 0; i < 12; i++) newPass += chars[bytes[i] % chars.length];

      await query('UPDATE users SET password_hash = $1, updated_at = NOW() WHERE id = $2', [
        hashPassword(newPass),
        id,
      ]);
      return res.status(200).json({ success: true, message: 'รีเซ็ตรหัสผ่านสำเร็จ', new_password: newPass });
    }

    if (action === 'delete') {
      const id = Number(body.id || 0);
      if (!id || id === admin.id) {
        return res.status(400).json({ success: false, message: 'ไม่สามารถลบบัญชีนี้ได้' });
      }
      await query('DELETE FROM users WHERE id = $1', [id]);
      return res.status(200).json({ success: true, message: 'ลบผู้ใช้สำเร็จ' });
    }

    return res.status(400).json({ success: false, message: 'Unknown action' });
  } catch (err) {
    console.error('[api/users]', err);
    return res.status(500).json({ success: false, message: err.message });
  }
}
