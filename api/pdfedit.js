import { query, getSessionUser, setCors, readJsonBody } from './_lib/db.js';

export default async function handler(req, res) {
  setCors(res);
  if (req.method === 'OPTIONS') return res.status(200).end();

  try {
    const body = req.method === 'POST' ? await readJsonBody(req) : {};
    const action = req.query?.action || body.action || '';
    const sess = getSessionUser(req);

    if (action === 'save_revision') {
      const docId = String(body.doc_id || '').trim();
      if (!docId) return res.status(400).json({ success: false, message: 'Missing doc_id' });

      const ins = await query(
        `INSERT INTO pdf_revisions (doc_id, user_id, title, annotations_json)
         VALUES ($1, $2, $3, $4::jsonb)
         RETURNING id, doc_id, title, created_at`,
        [
          docId,
          sess?.id || null,
          String(body.title || 'Revision'),
          JSON.stringify(body.annotations || body.data || []),
        ]
      );
      return res.status(200).json({ success: true, revision: ins.rows[0] });
    }

    if (action === 'list_revisions') {
      const docId = String(req.query?.doc_id || body.doc_id || '').trim();
      if (!docId) return res.status(200).json({ success: true, revisions: [] });
      const r = await query(
        'SELECT id, doc_id, title, created_at FROM pdf_revisions WHERE doc_id = $1 ORDER BY created_at DESC LIMIT 30',
        [docId]
      );
      return res.status(200).json({ success: true, revisions: r.rows });
    }

    if (action === 'load_revision') {
      const revId = Number(req.query?.rev_id || body.rev_id || 0);
      if (!revId) return res.status(400).json({ success: false, message: 'Missing rev_id' });
      const r = await query('SELECT * FROM pdf_revisions WHERE id = $1 LIMIT 1', [revId]);
      if (!r.rows.length) return res.status(404).json({ success: false, message: 'Not found' });
      return res.status(200).json({ success: true, revision: r.rows[0] });
    }

    return res.status(400).json({ success: false, message: 'Unknown action' });
  } catch (err) {
    console.error('[api/pdfedit]', err);
    return res.status(500).json({ success: false, message: err.message });
  }
}
