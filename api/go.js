import { query } from './_lib/db.js';

export default async function handler(req, res) {
  try {
    const code = String(req.query?.code || req.query?.c || '').trim();
    if (!code) {
      res.writeHead(302, { Location: '/' });
      return res.end();
    }

    const r = await query(
      'UPDATE short_urls SET clicks = clicks + 1 WHERE short_code = $1 RETURNING original_url',
      [code]
    );

    if (!r.rows.length) {
      res.writeHead(302, { Location: `/go.html?notfound=${encodeURIComponent(code)}` });
      return res.end();
    }

    res.writeHead(302, {
      Location: r.rows[0].original_url,
      'Cache-Control': 'no-store',
    });
    return res.end();
  } catch (err) {
    console.error('[api/go]', err);
    res.writeHead(302, { Location: '/go.html?error=1' });
    return res.end();
  }
}
