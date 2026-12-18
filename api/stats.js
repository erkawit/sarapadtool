import { query, setCors } from './_lib/db.js';

export default async function handler(req, res) {
  setCors(res);
  if (req.method === 'OPTIONS') return res.status(200).end();

  try {
    const action = req.query?.action || 'view';
    const rawTool = req.query?.tool || '';
    const tool = String(rawTool).replace(/[^a-z0-9_]/gi, '').toLowerCase();

    if (action === 'global') {
      const [usersR, usageR, shortR, viewsR] = await Promise.all([
        query('SELECT COUNT(*)::int AS cnt FROM users'),
        query('SELECT COUNT(*)::int AS cnt FROM usage_tracking'),
        query('SELECT COUNT(*)::int AS cnt, COALESCE(SUM(clicks),0)::int AS clicks FROM short_urls'),
        query('SELECT COALESCE(SUM(view_count),0)::bigint AS views FROM tool_stats'),
      ]);
      return res.status(200).json({
        success: true,
        total_users: usersR.rows[0].cnt,
        total_usage: usageR.rows[0].cnt,
        total_short_urls: shortR.rows[0].cnt,
        total_clicks: shortR.rows[0].clicks,
        total_views: Number(viewsR.rows[0].views || 0),
      });
    }

    if (!tool) {
      return res.status(400).json({ success: false, message: 'Tool name required' });
    }

    if (action === 'view') {
      await query(
        `INSERT INTO tool_stats (tool_name, view_count, usage_count)
         VALUES ($1, 1, 0)
         ON CONFLICT (tool_name) DO UPDATE SET view_count = tool_stats.view_count + 1, updated_at = NOW()`,
        [tool]
      );
    }

    const [viewRes, usageRes] = await Promise.all([
      query('SELECT view_count FROM tool_stats WHERE tool_name = $1', [tool]),
      query('SELECT COUNT(*)::int AS cnt FROM usage_tracking WHERE tool_name = $1', [tool]),
    ]);

    const views = viewRes.rows.length ? Number(viewRes.rows[0].view_count) : 0;
    const usage = usageRes.rows.length ? Number(usageRes.rows[0].cnt) : 0;

    return res.status(200).json({
      success: true,
      tool,
      views,
      usage,
      views_formatted: views.toLocaleString('en-US'),
      usage_formatted: usage.toLocaleString('en-US'),
    });
  } catch (err) {
    console.error('[api/stats]', err);
    return res.status(500).json({ success: false, error: err.message });
  }
}
