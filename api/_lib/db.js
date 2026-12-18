import pg from 'pg';
import crypto from 'crypto';

const { Pool, types } = pg;

// Parse Postgres BIGINT (OID 20) as JS Number
types.setTypeParser(20, (val) => parseInt(val, 10));

let pool = null;

function sanitizeDatabaseUrl(rawUrl) {
  if (!rawUrl) return '';
  try {
    const u = new URL(rawUrl);
    u.searchParams.delete('channel_binding');
    return u.toString();
  } catch {
    return rawUrl.replace(/[&?]channel_binding=[^&]*/g, '');
  }
}

export function getPool() {
  if (!pool) {
    const connStr = sanitizeDatabaseUrl(process.env.DATABASE_URL);
    if (!connStr) {
      throw new Error('DATABASE_URL environment variable is not configured');
    }
    pool = new Pool({
      connectionString: connStr,
      ssl: { rejectUnauthorized: false },
      max: 5,
      idleTimeoutMillis: 20000,
      connectionTimeoutMillis: 10000,
    });
  }
  return pool;
}

export async function query(text, params = []) {
  const p = getPool();
  return p.query(text, params);
}

// ─── Password Hashing (Node built-in scrypt) ─────────────────
export function hashPassword(password) {
  const salt = crypto.randomBytes(16).toString('hex');
  const derived = crypto.scryptSync(password, salt, 64).toString('hex');
  return `scrypt:${salt}:${derived}`;
}

export function verifyPassword(password, storedHash) {
  if (!storedHash || typeof storedHash !== 'string') return false;
  if (storedHash.startsWith('scrypt:')) {
    const [, salt, keyHex] = storedHash.split(':');
    if (!salt || !keyHex) return false;
    const derived = crypto.scryptSync(password, salt, 64);
    const keyBuf = Buffer.from(keyHex, 'hex');
    if (derived.length !== keyBuf.length) return false;
    return crypto.timingSafeEqual(derived, keyBuf);
  }
  return false;
}

// ─── Signed Session Cookie (HMAC-SHA256) ─────────────────────
const SESSION_COOKIE = 'spt_session';
function getSecret() {
  return process.env.SESSION_SECRET || process.env.DATABASE_URL || 'sarapadtool-fallback-secret-2026';
}

export function signToken(payload) {
  const data = Buffer.from(JSON.stringify({ ...payload, iat: Date.now() })).toString('base64url');
  const sig = crypto.createHmac('sha256', getSecret()).update(data).digest('base64url');
  return `${data}.${sig}`;
}

export function verifyToken(token) {
  if (!token || !token.includes('.')) return null;
  const [data, sig] = token.split('.');
  const expected = crypto.createHmac('sha256', getSecret()).update(data).digest('base64url');
  if (sig.length !== expected.length) return null;
  if (!crypto.timingSafeEqual(Buffer.from(sig), Buffer.from(expected))) return null;
  try {
    return JSON.parse(Buffer.from(data, 'base64url').toString('utf8'));
  } catch {
    return null;
  }
}

export function setSessionCookie(res, user) {
  const token = signToken({ id: user.id, role: user.role, email: user.email });
  const isProd = process.env.VERCEL === '1' || process.env.NODE_ENV === 'production';
  const cookie = `${SESSION_COOKIE}=${token}; Path=/; HttpOnly; SameSite=Lax; Max-Age=2592000${isProd ? '; Secure' : ''}`;
  res.setHeader('Set-Cookie', cookie);
}

export function clearSessionCookie(res) {
  res.setHeader('Set-Cookie', `${SESSION_COOKIE}=; Path=/; HttpOnly; SameSite=Lax; Max-Age=0`);
}

export function getSessionUser(req) {
  const cookieHeader = req.headers.cookie || '';
  const match = cookieHeader.match(new RegExp(`(?:^|;\\s*)${SESSION_COOKIE}=([^;]+)`));
  if (!match) return null;
  return verifyToken(match[1]);
}

// ─── HTTP Helpers ────────────────────────────────────────────
export function getClientIp(req) {
  const fwd = req.headers['x-forwarded-for'];
  if (fwd) return String(fwd).split(',')[0].trim().slice(0, 64);
  return String(req.socket?.remoteAddress || '0.0.0.0').slice(0, 64);
}

export function setCors(res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
}

export async function readJsonBody(req) {
  if (req.body && typeof req.body === 'object') return req.body;
  if (typeof req.body === 'string') {
    try { return JSON.parse(req.body); } catch { return {}; }
  }
  const chunks = [];
  for await (const chunk of req) chunks.push(chunk);
  const raw = Buffer.concat(chunks).toString('utf8');
  if (!raw) return {};
  try { return JSON.parse(raw); } catch { return {}; }
}

export function formatUser(u) {
  if (!u) return null;
  return {
    id: u.id,
    full_name: u.full_name,
    email: u.email,
    username: u.username || null,
    avatar: u.avatar || null,
    role: u.role || 'user',
    provider: u.provider || 'email',
    storage_used: Number(u.storage_used || 0),
    max_storage: Number(u.max_storage || 31457280),
    can_use_ytdl: u.can_use_ytdl !== false,
    ytdl_limits: u.ytdl_limits || {},
    created_at: u.created_at,
  };
}
