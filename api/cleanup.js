import { query, getSessionUser, getClientIp, setCors, readJsonBody } from './_lib/db.js';

export default async function handler(req, res) {
  setCors(res);
  if (req.method === 'OPTIONS') return res.status(200).end();

  try {
    const body = req.method === 'POST' ? await readJsonBody(req) : {};
    const action = req.query?.action || body.action || '';
    const sess = getSessionUser(req);
    const ip = getClientIp(req);

    if (action === 'track_file') {
      const userId = sess?.id || (body.user_id ? Number(body.user_id) : null);
      const r = await query(
        `INSERT INTO temp_files
          (user_id, ip_address, tool_name, original_filename, stored_filename, file_size, file_path, output_filename, output_path, output_size, status)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, 'uploaded')
         RETURNING id`,
        [
          userId,
          ip,
          String(body.tool || 'unknown'),
          String(body.original_filename || 'file'),
          body.stored_filename || null,
          Number(body.file_size || 0),
          body.file_path || null,
          body.output_filename || null,
          body.output_path || null,
          Number(body.output_size || 0),
        ]
      );
      return res.status(200).json({ success: true, file_id: r.rows[0].id });
    }

    if (action === 'mark_downloaded') {
      const fileId = Number(body.file_id || 0);
      if (fileId) {
        await query(
          `UPDATE temp_files
           SET status = 'downloaded', downloaded_at = NOW(), expires_at = NOW() + INTERVAL '24 hours'
           WHERE id = $1`,
          [fileId]
        );
      }
      return res.status(200).json({ success: true });
    }

    if (action === 'get_file_history') {
      const userId = sess?.id || (body.user_id ? Number(body.user_id) : null);
      const limit = Math.min(Number(body.limit?.limit || body.limit || 50), 100);
      const tool = body.tool || body.limit?.tool || null;

      let r;
      if (userId) {
        r = tool
          ? await query(
              'SELECT * FROM temp_files WHERE user_id = $1 AND tool_name = $2 ORDER BY uploaded_at DESC LIMIT $3',
              [userId, tool, limit]
            )
          : await query('SELECT * FROM temp_files WHERE user_id = $1 ORDER BY uploaded_at DESC LIMIT $2', [
              userId,
              limit,
            ]);
      } else {
        r = tool
          ? await query(
              'SELECT * FROM temp_files WHERE ip_address = $1 AND tool_name = $2 ORDER BY uploaded_at DESC LIMIT $3',
              [ip, tool, limit]
            )
          : await query('SELECT * FROM temp_files WHERE ip_address = $1 ORDER BY uploaded_at DESC LIMIT $2', [
              ip,
              limit,
            ]);
      }

      return res.status(200).json({ success: true, files: r.rows });
    }

    if (action === 'cleanup') {
      const r = await query(
        `UPDATE temp_files SET status = 'expired', deleted_at = NOW()
         WHERE status = 'downloaded' AND expires_at < NOW()
         RETURNING id`
      );
      return res.status(200).json({ success: true, cleaned: r.rowCount });
    }

    return res.status(400).json({ success: false, message: 'Unknown action' });
  } catch (err) {
    console.error('[api/cleanup]', err);
    return res.status(500).json({ success: false, message: err.message });
  }
}
