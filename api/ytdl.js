import { Readable } from 'stream';
import { query, getSessionUser, getClientIp, setCors, readJsonBody } from './_lib/db.js';

const CLIENTS = [
  {
    name: 'ANDROID_VR',
    ua: 'com.google.android.apps.youtube.vr.oculus/1.60.19 (Linux; U; Android 12L; eureka-user Build/SQ3A.220605.009.A1) gzip',
    context: {
      client: {
        clientName: 'ANDROID_VR',
        clientVersion: '1.60.19',
        deviceMake: 'Oculus',
        deviceModel: 'Quest 3',
        osName: 'Android',
        osVersion: '12L',
        hl: 'th',
        gl: 'TH',
      },
    },
  },
  {
    name: 'IOS',
    ua: 'com.google.ios.youtube/20.10.4 (iPhone16,2; U; CPU iOS 18_3_2 like Mac OS X;)',
    context: {
      client: {
        clientName: 'IOS',
        clientVersion: '20.10.4',
        deviceMake: 'Apple',
        deviceModel: 'iPhone16,2',
        osName: 'iPhone',
        osVersion: '18.3.2.22D82',
        hl: 'th',
        gl: 'TH',
      },
    },
  },
];

export function extractVideoId(input) {
  if (!input) return null;
  const trimmed = String(input).trim();
  if (/^[a-zA-Z0-9_-]{11}$/.test(trimmed)) return trimmed;
  try {
    const u = new URL(trimmed);
    if (u.hostname.includes('youtu.be')) {
      const id = u.pathname.replace(/^\//, '').split('/')[0];
      if (/^[a-zA-Z0-9_-]{11}$/.test(id)) return id;
    }
    if (u.searchParams.get('v') && /^[a-zA-Z0-9_-]{11}$/.test(u.searchParams.get('v'))) {
      return u.searchParams.get('v');
    }
    const m = u.pathname.match(/\/(?:shorts|embed|live|v)\/([a-zA-Z0-9_-]{11})/);
    if (m) return m[1];
  } catch {
    const m = trimmed.match(/(?:v=|youtu\.be\/|shorts\/|embed\/)([a-zA-Z0-9_-]{11})/);
    if (m) return m[1];
  }
  return null;
}

function formatDuration(sec) {
  const s = Number(sec || 0);
  if (!s) return '0:00';
  const h = Math.floor(s / 3600);
  const m = Math.floor((s % 3600) / 60);
  const r = s % 60;
  if (h > 0) return `${h}:${String(m).padStart(2, '0')}:${String(r).padStart(2, '0')}`;
  return `${m}:${String(r).padStart(2, '0')}`;
}

function sanitizeFilename(title, ext) {
  const clean = String(title || 'youtube_media')
    .replace(/[\\/:*?"<>|]/g, '')
    .replace(/\s+/g, ' ')
    .trim()
    .slice(0, 90);
  return `${clean || 'youtube_media'}.${ext}`;
}

async function fetchPlayerData(videoId) {
  let lastError = 'ไม่สามารถดึงข้อมูลวิดีโอจาก YouTube ได้';
  for (const client of CLIENTS) {
    try {
      const resp = await fetch('https://www.youtube.com/youtubei/v1/player?prettyPrint=false', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'User-Agent': client.ua,
          Accept: 'application/json',
        },
        body: JSON.stringify({
          videoId,
          context: client.context,
          contentCheckOk: true,
          racyCheckOk: true,
        }),
      });
      if (!resp.ok) {
        lastError = `YouTube API HTTP ${resp.status}`;
        continue;
      }
      const data = await resp.json();
      const status = data?.playabilityStatus?.status;
      if (status !== 'OK') {
        lastError = data?.playabilityStatus?.reason || `Playability: ${status}`;
        continue;
      }
      const sd = data.streamingData || {};
      const allFormats = [...(sd.formats || []), ...(sd.adaptiveFormats || [])].filter((f) => !!f.url);
      if (allFormats.length > 0) {
        return { data, client };
      }
    } catch (err) {
      lastError = err.message;
    }
  }
  throw new Error(lastError);
}

function parseFormats(data) {
  const sd = data.streamingData || {};
  const muxedRaw = (sd.formats || []).filter((f) => f.url && (f.mimeType || '').includes('video/mp4'));
  const adaptiveVideoRaw = (sd.adaptiveFormats || []).filter(
    (f) => f.url && (f.mimeType || '').includes('video/mp4') && (f.mimeType || '').includes('avc1')
  );
  const adaptiveAudioRaw = (sd.adaptiveFormats || []).filter(
    (f) => f.url && (f.mimeType || '').includes('audio/mp4')
  );

  // Deduplicate video formats by qualityLabel, preferring muxed (hasAudio: true)
  const videoMap = new Map();
  for (const f of muxedRaw) {
    const label = f.qualityLabel || `${f.height || 360}p`;
    videoMap.set(label, {
      itag: f.itag,
      quality: label,
      height: Number(f.height || 360),
      fps: f.fps || 30,
      hasAudio: true,
      mimeType: f.mimeType,
      size: Number(f.contentLength || 0),
      url: f.url,
    });
  }
  for (const f of adaptiveVideoRaw) {
    const label = f.qualityLabel || `${f.height || 0}p`;
    if (!videoMap.has(label) && Number(f.height || 0) >= 240) {
      videoMap.set(label, {
        itag: f.itag,
        quality: label,
        height: Number(f.height || 0),
        fps: f.fps || 30,
        hasAudio: false,
        mimeType: f.mimeType,
        size: Number(f.contentLength || 0),
        url: f.url,
      });
    }
  }

  const videoFormats = Array.from(videoMap.values()).sort((a, b) => {
    if (a.hasAudio !== b.hasAudio) return a.hasAudio ? -1 : 1;
    return b.height - a.height;
  });

  const audioFormats = adaptiveAudioRaw
    .map((f) => ({
      itag: f.itag,
      bitrate: Math.round(Number(f.bitrate || 128000) / 1000),
      mimeType: f.mimeType,
      size: Number(f.contentLength || 0),
      url: f.url,
    }))
    .sort((a, b) => b.bitrate - a.bitrate);

  return { videoFormats, audioFormats };
}

export default async function handler(req, res) {
  setCors(res);
  if (req.method === 'OPTIONS') return res.status(200).end();

  try {
    const body = req.method === 'POST' ? await readJsonBody(req) : {};
    const action = req.query?.action || body.action || 'info';
    const rawUrl = req.query?.url || body.url || '';
    const videoId = extractVideoId(rawUrl);

    if (!videoId) {
      return res.status(400).json({
        success: false,
        message: 'URL YouTube ไม่ถูกต้อง กรุณาวางลิงก์ youtube.com/watch?v=..., youtu.be/... หรือ Shorts',
      });
    }

    // ─── ACTION: INFO ──────────────────────────────────────────
    if (action === 'info') {
      const { data } = await fetchPlayerData(videoId);
      const vd = data.videoDetails || {};
      const { videoFormats, audioFormats } = parseFormats(data);
      const thumbs = vd.thumbnail?.thumbnails || [];
      const bestThumb = thumbs[thumbs.length - 1]?.url || `https://i.ytimg.com/vi/${videoId}/hqdefault.jpg`;

      return res.status(200).json({
        success: true,
        video_id: videoId,
        title: vd.title || 'YouTube Video',
        channel: vd.author || '-',
        duration: formatDuration(vd.lengthSeconds),
        duration_seconds: Number(vd.lengthSeconds || 0),
        view_count: vd.viewCount ? Number(vd.viewCount).toLocaleString('en-US') : '-',
        thumbnail: bestThumb,
        video_formats: videoFormats.map(({ url, ...rest }) => rest),
        audio_formats: audioFormats.map(({ url, ...rest }) => rest),
      });
    }

    // ─── ACTION: DOWNLOAD / STREAM ─────────────────────────────
    if (action === 'download' || action === 'stream') {
      const type = String(req.query?.type || body.type || 'video').toLowerCase();
      const requestedItag = Number(req.query?.itag || body.itag || 0);
      const { data, client } = await fetchPlayerData(videoId);
      const vd = data.videoDetails || {};
      const { videoFormats, audioFormats } = parseFormats(data);

      let chosen = null;
      let ext = 'mp4';
      let contentType = 'video/mp4';

      if (type === 'audio') {
        chosen =
          (requestedItag ? audioFormats.find((f) => f.itag === requestedItag) : null) ||
          audioFormats[0];
        ext = 'm4a';
        contentType = 'audio/mp4';
      } else {
        chosen =
          (requestedItag ? videoFormats.find((f) => f.itag === requestedItag) : null) ||
          videoFormats.find((f) => f.hasAudio) ||
          videoFormats[0];
        ext = 'mp4';
        contentType = 'video/mp4';
      }

      if (!chosen || !chosen.url) {
        return res.status(404).json({ success: false, message: 'ไม่พบสตรีมไฟล์ที่รองรับสำหรับวิดีโอนี้' });
      }

      // Log to Neon DB (non-blocking)
      const sess = getSessionUser(req);
      const ip = getClientIp(req);
      query(
        `INSERT INTO ytdl_history (user_id, ip_address, video_id, url, title, format, quality)
         VALUES ($1, $2, $3, $4, $5, $6, $7)`,
        [
          sess?.id || null,
          ip,
          videoId,
          rawUrl,
          vd.title || videoId,
          type,
          chosen.quality || `${chosen.bitrate || 128}kbps`,
        ]
      ).catch(() => {});

      const upstreamHeaders = {
        'User-Agent': client.ua,
        Accept: '*/*',
      };
      if (req.headers.range) {
        upstreamHeaders.Range = req.headers.range;
      }

      const upstream = await fetch(chosen.url, { headers: upstreamHeaders });
      if (!upstream.ok && upstream.status !== 206) {
        return res.status(502).json({
          success: false,
          message: `YouTube ส่งสถานะผิดพลาด (${upstream.status}) กรุณาลองใหม่อีกครั้ง`,
        });
      }

      const filename = sanitizeFilename(vd.title, ext);
      const encodedName = encodeURIComponent(filename);

      res.statusCode = upstream.status;
      res.setHeader('Content-Type', upstream.headers.get('content-type') || contentType);
      const contentLen = upstream.headers.get('content-length');
      if (contentLen) res.setHeader('Content-Length', contentLen);
      const contentRange = upstream.headers.get('content-range');
      if (contentRange) res.setHeader('Content-Range', contentRange);
      res.setHeader('Accept-Ranges', 'bytes');
      if (action === 'download') {
        res.setHeader(
          'Content-Disposition',
          `attachment; filename="youtube_${videoId}.${ext}"; filename*=UTF-8''${encodedName}`
        );
      }
      res.setHeader('Cache-Control', 'no-store');

      const nodeStream = Readable.fromWeb(upstream.body);
      nodeStream.on('error', () => {
        if (!res.writableEnded) res.end();
      });
      nodeStream.pipe(res);
      return;
    }

    return res.status(400).json({ success: false, message: 'Unknown action' });
  } catch (err) {
    console.error('[api/ytdl]', err);
    return res.status(500).json({
      success: false,
      message: err.message || 'ไม่สามารถดึงข้อมูลวิดีโอได้',
    });
  }
}
