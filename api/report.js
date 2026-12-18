import { query, getSessionUser, setCors, readJsonBody } from './_lib/db.js';

async function isAdmin(userId) {
  if (!userId) return false;
  const r = await query('SELECT role FROM users WHERE id = $1 LIMIT 1', [userId]);
  return r.rows.length > 0 && r.rows[0].role === 'admin';
}

export default async function handler(req, res) {
  setCors(res);
  if (req.method === 'OPTIONS') return res.status(200).end();

  try {
    const body = req.method === 'POST' ? await readJsonBody(req) : {};
    const action = req.query?.action || body.action || '';
    const sess = getSessionUser(req);

    if (action === 'submit_report') {
      const subject = String(body.subject || '').trim();
      const problemType = String(body.problem_type || '').trim();
      const details = String(body.details || '').trim();
      const userId = sess?.id || (body.user_id ? Number(body.user_id) : null);
      const imagePath = body.image_data || null;

      if (!subject || !problemType || !details) {
        return res.status(400).json({ success: false, message: 'กรุณากรอกข้อมูลให้ครบถ้วน' });
      }

      const ins = await query(
        `INSERT INTO bug_reports (user_id, subject, problem_type, details, image_path, status)
         VALUES ($1, $2, $3, $4, $5, 'pending')
         RETURNING id`,
        [userId, subject, problemType, details, imagePath]
      );
      return res.status(200).json({
        success: true,
        id: ins.rows[0].id,
        message: 'ส่งข้อความสำเร็จ ขอบคุณที่แจ้งปัญหาครับ',
      });
    }

    if (action === 'get_reports') {
      const userId = sess?.id || Number(req.query?.user_id || 0);
      if (!(await isAdmin(userId))) {
        return res.status(403).json({ success: false, message: 'Unauthorized' });
      }
      const r = await query(
        `SELECT r.*, u.full_name, u.username
         FROM bug_reports r
         LEFT JOIN users u ON r.user_id = u.id
         ORDER BY r.created_at DESC
         LIMIT 200`
      );
      return res.status(200).json({ success: true, data: r.rows });
    }

    if (action === 'update_status') {
      const userId = sess?.id || Number(body.user_id || 0);
      if (!(await isAdmin(userId))) {
        return res.status(403).json({ success: false, message: 'Unauthorized' });
      }
      const reportId = Number(body.report_id || 0);
      const status = String(body.status || 'pending');
      if (!reportId) return res.status(400).json({ success: false, message: 'Missing report_id' });

      await query('UPDATE bug_reports SET status = $1, updated_at = NOW() WHERE id = $2', [status, reportId]);
      return res.status(200).json({ success: true, message: 'อัปเดตสถานะสำเร็จ' });
    }

    return res.status(400).json({ success: false, message: 'Unknown action' });
  } catch (err) {
    console.error('[api/report]', err);
    return res.status(500).json({ success: false, message: err.message });
  }
}
