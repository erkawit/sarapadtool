import fs from 'fs';
import path from 'path';
import { setCors } from './_lib/db.js';

export default async function handler(req, res) {
  setCors(res);
  if (req.method === 'OPTIONS') return res.status(200).end();

  try {
    const fontsDir = path.join(process.cwd(), 'fonts');
    if (!fs.existsSync(fontsDir)) {
      return res.status(200).json({ success: true, fonts: [] });
    }
    const files = fs
      .readdirSync(fontsDir)
      .filter((f) => /\.(ttf|otf|woff2?)$/i.test(f))
      .map((f) => ({
        name: f.replace(/\.(ttf|otf|woff2?)$/i, ''),
        file: f,
        url: 'fonts/' + encodeURIComponent(f),
      }));

    return res.status(200).json({ success: true, fonts: files });
  } catch (err) {
    return res.status(500).json({ success: false, message: err.message, fonts: [] });
  }
}
