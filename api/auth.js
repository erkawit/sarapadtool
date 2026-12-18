import {
  query,
  hashPassword,
  verifyPassword,
  setSessionCookie,
  clearSessionCookie,
  getSessionUser,
  getClientIp,
  setCors,
  readJsonBody,
  formatUser,
} from './_lib/db.js';

export default async function handler(req, res) {
  setCors(res);
  if (req.method === 'OPTIONS') return res.status(200).end();

  try {
    const body = req.method === 'POST' ? await readJsonBody(req) : {};
    const action = req.query?.action || body.action || '';
    const ip = getClientIp(req);
    const ua = String(req.headers['user-agent'] || '').slice(0, 300);

    // 1. Get Profile
    if (action === 'get_profile') {
      const sess = getSessionUser(req);
      if (!sess?.id) {
        return res.status(200).json({ success: false, user: null });
      }
      const r = await query('SELECT * FROM users WHERE id = $1 LIMIT 1', [sess.id]);
      if (!r.rows.length) return res.status(200).json({ success: false, user: null });
      return res.status(200).json({ success: true, user: formatUser(r.rows[0]) });
    }

    // 2. Logout
    if (action === 'logout') {
      clearSessionCookie(res);
      return res.status(200).json({ success: true });
    }

    // 3. Register
    if (action === 'register') {
      const name = String(body.name || '').trim();
      const email = String(body.email || '').trim().toLowerCase();
      const password = String(body.password || '');
      const username = String(body.username || '').trim().toLowerCase() || null;

      if (!name || !email || password.length < 6) {
        return res.status(400).json({ success: false, message: 'กรุณากรอกชื่อ อีเมล และรหัสผ่านอย่างน้อย 6 ตัวอักษร' });
      }
      if (username && !/^[a-z0-9_]{3,30}$/.test(username)) {
        return res.status(400).json({ success: false, message: 'Username ใช้ได้เฉพาะ a-z, 0-9, _ (3-30 ตัว)' });
      }

      const dup = await query(
        'SELECT id FROM users WHERE email = $1 OR ($2::text IS NOT NULL AND username = $2) LIMIT 1',
        [email, username]
      );
      if (dup.rows.length) {
        return res.status(409).json({ success: false, message: 'อีเมลหรือ Username นี้มีผู้ใช้งานแล้ว' });
      }

      // First registered user automatically becomes admin
      const countRes = await query('SELECT COUNT(*)::int AS cnt FROM users');
      const role = countRes.rows[0].cnt === 0 ? 'admin' : 'user';

      const passHash = hashPassword(password);
      const ins = await query(
        `INSERT INTO users (email, username, password_hash, full_name, role, provider, can_use_ytdl)
         VALUES ($1, $2, $3, $4, $5, 'email', TRUE)
         RETURNING *`,
        [email, username, passHash, name, role]
      );
      const user = formatUser(ins.rows[0]);
      setSessionCookie(res, user);
      return res.status(200).json({ success: true, message: 'สมัครสมาชิกสำเร็จ!', user });
    }

    // 4. Login
    if (action === 'login') {
      const identifier = String(body.email || body.identifier || '').trim().toLowerCase();
      const password = String(body.password || '');

      if (!identifier || !password) {
        return res.status(400).json({ success: false, message: 'กรุณากรอกอีเมล/Username และรหัสผ่าน' });
      }

      const r = await query(
        'SELECT * FROM users WHERE LOWER(email) = $1 OR LOWER(username) = $1 LIMIT 1',
        [identifier]
      );
      if (!r.rows.length || !verifyPassword(password, r.rows[0].password_hash)) {
        await query(
          `INSERT INTO login_history (email, ip_address, user_agent, login_method, status)
           VALUES ($1, $2, $3, 'email', 'failed')`,
          [identifier, ip, ua]
        ).catch(() => {});
        return res.status(401).json({ success: false, message: 'อีเมล/Username หรือรหัสผ่านไม่ถูกต้อง' });
      }

      const user = formatUser(r.rows[0]);
      setSessionCookie(res, user);
      await query(
        `INSERT INTO login_history (user_id, email, ip_address, user_agent, login_method, status)
         VALUES ($1, $2, $3, $4, 'email', 'success')`,
        [user.id, user.email, ip, ua]
      ).catch(() => {});

      return res.status(200).json({ success: true, message: 'เข้าสู่ระบบสำเร็จ', user });
    }

    // 5. Google Login
    if (action === 'google_login') {
      const email = String(body.email || '').trim().toLowerCase();
      const name = String(body.name || 'Google User').trim();
      const googleId = String(body.google_id || '');
      const avatar = String(body.avatar || '') || null;

      if (!email) return res.status(400).json({ success: false, message: 'ไม่พบอีเมลจาก Google' });

      let r = await query('SELECT * FROM users WHERE LOWER(email) = $1 LIMIT 1', [email]);
      if (!r.rows.length) {
        const countRes = await query('SELECT COUNT(*)::int AS cnt FROM users');
        const role = countRes.rows[0].cnt === 0 ? 'admin' : 'user';
        r = await query(
          `INSERT INTO users (email, full_name, avatar, role, provider, social_id, can_use_ytdl)
           VALUES ($1, $2, $3, $4, 'google', $5, TRUE)
           RETURNING *`,
          [email, name, avatar, role, googleId]
        );
      } else {
        r = await query(
          `UPDATE users SET avatar = COALESCE($1, avatar), social_id = COALESCE($2, social_id), updated_at = NOW()
           WHERE id = $3 RETURNING *`,
          [avatar, googleId, r.rows[0].id]
        );
      }

      const user = formatUser(r.rows[0]);
      setSessionCookie(res, user);
      return res.status(200).json({ success: true, user });
    }

    // 6. Update Profile
    if (action === 'update_profile') {
      const sess = getSessionUser(req);
      const userId = sess?.id || Number(body.user_id);
      if (!userId) return res.status(401).json({ success: false, message: 'กรุณาเข้าสู่ระบบก่อน' });

      const fullName = String(body.full_name || '').trim();
      const email = String(body.email || '').trim().toLowerCase();
      const username = String(body.username || '').trim().toLowerCase() || null;

      if (!fullName || !email) {
        return res.status(400).json({ success: false, message: 'กรุณากรอกชื่อและอีเมล' });
      }
      if (username && !/^[a-z0-9_]{3,30}$/.test(username)) {
        return res.status(400).json({ success: false, message: 'Username ใช้ได้เฉพาะ a-z, 0-9, _ (3-30 ตัว)' });
      }

      const dup = await query(
        'SELECT id FROM users WHERE (email = $1 OR ($2::text IS NOT NULL AND username = $2)) AND id != $3 LIMIT 1',
        [email, username, userId]
      );
      if (dup.rows.length) {
        return res.status(409).json({ success: false, message: 'อีเมลหรือ Username นี้ถูกใช้งานแล้ว' });
      }

      const r = await query(
        'UPDATE users SET full_name = $1, email = $2, username = $3, updated_at = NOW() WHERE id = $4 RETURNING *',
        [fullName, email, username, userId]
      );
      return res.status(200).json({ success: true, message: 'อัปเดตสำเร็จ', user: formatUser(r.rows[0]) });
    }

    // 7. Change Password
    if (action === 'change_password') {
      const sess = getSessionUser(req);
      const userId = sess?.id || Number(body.user_id);
      if (!userId) return res.status(401).json({ success: false, message: 'กรุณาเข้าสู่ระบบก่อน' });

      const oldPass = String(body.old_password || '');
      const newPass = String(body.new_password || '');
      if (newPass.length < 6) {
        return res.status(400).json({ success: false, message: 'รหัสผ่านใหม่ต้องมีอย่างน้อย 6 ตัวอักษร' });
      }

      const r = await query('SELECT password_hash FROM users WHERE id = $1 LIMIT 1', [userId]);
      if (!r.rows.length) return res.status(404).json({ success: false, message: 'ไม่พบบัญชีผู้ใช้' });

      if (r.rows[0].password_hash && !verifyPassword(oldPass, r.rows[0].password_hash)) {
        return res.status(400).json({ success: false, message: 'รหัสผ่านเดิมไม่ถูกต้อง' });
      }

      await query('UPDATE users SET password_hash = $1, updated_at = NOW() WHERE id = $2', [
        hashPassword(newPass),
        userId,
      ]);
      clearSessionCookie(res);
      return res.status(200).json({ success: true, message: 'เปลี่ยนรหัสผ่านสำเร็จ' });
    }

    // 8. Check Usage (Guest IP quota: 10 per tool per 24h)
    if (action === 'check_usage') {
      const tool = String(body.tool || req.query?.tool || '').replace(/[^a-z0-9_]/gi, '').toLowerCase();
      if (!tool) return res.status(200).json({ success: true, count: 0 });
      const r = await query(
        `SELECT COUNT(*)::int AS cnt FROM usage_tracking
         WHERE ip_address = $1 AND tool_name = $2 AND user_id IS NULL
           AND created_at > NOW() - INTERVAL '24 hours'`,
        [ip, tool]
      );
      return res.status(200).json({ success: true, count: r.rows[0].cnt });
    }

    // 9. Track Usage
    if (action === 'track_usage') {
      const tool = String(body.tool || '').replace(/[^a-z0-9_]/gi, '').toLowerCase();
      const sess = getSessionUser(req);
      const userId = sess?.id || (body.user_id ? Number(body.user_id) : null);
      if (tool) {
        await query(
          'INSERT INTO usage_tracking (ip_address, user_id, tool_name) VALUES ($1, $2, $3)',
          [ip, userId, tool]
        );
        await query(
          `INSERT INTO tool_stats (tool_name, view_count, usage_count)
           VALUES ($1, 0, 1)
           ON CONFLICT (tool_name) DO UPDATE SET usage_count = tool_stats.usage_count + 1, updated_at = NOW()`,
          [tool]
        );
      }
      return res.status(200).json({ success: true });
    }

    return res.status(400).json({ success: false, message: 'Unknown action' });
  } catch (err) {
    console.error('[api/auth]', err);
    return res.status(500).json({ success: false, message: 'Server error: ' + err.message });
  }
}
