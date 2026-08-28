<?php
/**
 * SarapadTool - YouTube Downloader API
 *
 * Actions:
 *   info    - Fetch video metadata (title, thumbnail, duration, formats)
 *   video   - Download video at specified quality (240p/480p/720p/1080p)
 *   audio   - Download video then convert to MP3 at specified bitrate (128/320)
 *             Video file is deleted immediately after audio is served.
 */

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');
set_time_limit(600); // Allow 10 minutes for download/convert

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

// ── Tool paths (cross-platform) ───────────────────────────
function findBinary(string $name): string
{
    // 1. Environment variable override
    $envKey = strtoupper($name);
    if (getenv($envKey)) return getenv($envKey);

    // 2. Check common locations in order
    $candidates = [];
    if (PHP_OS_FAMILY === 'Windows') {
        $candidates = [
            'C:/ffmpeg/bin/' . $name . '.exe',
            'C:/tools/ffmpeg/bin/' . $name . '.exe',
        ];
    } else {
        $candidates = [
            '/usr/bin/' . $name,
            '/usr/local/bin/' . $name,
            '/opt/homebrew/bin/' . $name,  // macOS Homebrew
            '/opt/local/bin/' . $name,
        ];
    }
    foreach ($candidates as $path) {
        if (file_exists($path)) return $path;
    }

    // 3. Fall back to PATH (let the shell find it)
    return $name;
}

// yt-dlp: prefer venv binary, then system PATH
$ytdlpVenv = __DIR__ . '/venv/bin/yt-dlp';
$ytdlpVenvWin = __DIR__ . '/venv/Scripts/yt-dlp.exe';
if (file_exists($ytdlpVenv)) {
    define('YTDLP', $ytdlpVenv);
} elseif (file_exists($ytdlpVenvWin)) {
    define('YTDLP', $ytdlpVenvWin);
} else {
    define('YTDLP', getenv('YTDLP') ?: 'yt-dlp');
}

define('FFMPEG',  findBinary('ffmpeg'));
define('FFPROBE', findBinary('ffprobe'));
define('DL_DIR', dirname(__DIR__) . '/uploads/ytdl/');

// Ensure download directory exists
if (!is_dir(DL_DIR)) {
    mkdir(DL_DIR, 0755, true);
}

// ── Cleanup old files (>2 hours) ─────────────────────────
function cleanOldFiles()
{
    $cutoff = time() - 7200;
    foreach (glob(DL_DIR . '*') as $f) {
        if (is_file($f) && filemtime($f) < $cutoff) {
            @unlink($f);
        }
    }
}
cleanOldFiles();

// ── Input ─────────────────────────────────────────────────
$input = json_decode(file_get_contents('php://input'), true) ?? [];
$action = $_GET['action'] ?? $input['action'] ?? '';
$url = trim($input['url'] ?? $_GET['url'] ?? '');

// Validate YouTube URL
function isValidYouTubeUrl(string $url): bool
{
    return (bool) preg_match(
        '/^https?:\/\/(www\.)?(youtube\.com\/(watch\?v=|shorts\/|embed\/)|youtu\.be\/)[\w\-]{11}/i',
        $url
    );
}

if (empty($url) || !isValidYouTubeUrl($url)) {
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode(['success' => false, 'message' => 'กรุณาระบุ URL YouTube ที่ถูกต้อง']);
    exit;
}

// ── Sanitize filename ─────────────────────────────────────
function safeName(string $s): string
{
    $s = preg_replace('/[^\p{L}\p{N}\s\-_.]/u', '', $s);
    $s = preg_replace('/\s+/', '_', trim($s));
    return mb_substr($s, 0, 80) ?: 'video';
}

// ── Run shell command safely ──────────────────────────────
// ── Run shell command safely ──────────────────────────────
function runCmd(string $cmd, int $timeout = 300): array
{
    // Minimal env if needed, but rely on system path first
    // Re-add LC_ALL to avoid python encoding crashes
    putenv('LC_ALL=en_US.UTF-8');

    $descriptors = [
        0 => ['pipe', 'r'], // stdin
        1 => ['pipe', 'w'], // stdout
        2 => ['pipe', 'w'], // stderr
    ];

    $proc = proc_open($cmd, $descriptors, $pipes);

    if (!is_resource($proc)) {
        return ['out' => '', 'err' => 'Cannot start process cmd: ' . $cmd, 'code' => -1];
    }

    // Set non-blocking for polling
    stream_set_blocking($pipes[1], 0);
    stream_set_blocking($pipes[2], 0);

    $out = '';
    $err = '';
    $code = -1;
    $start = time();

    while (true) {
        $status = proc_get_status($proc);

        // Read available data
        $readOut = stream_get_contents($pipes[1]);
        $readErr = stream_get_contents($pipes[2]);

        if ($readOut)
            $out .= $readOut;
        if ($readErr)
            $err .= $readErr;

        if (!$status['running']) {
            $code = $status['exitcode'];
            // Read remaining buffer one last time
            $out .= stream_get_contents($pipes[1]);
            $err .= stream_get_contents($pipes[2]);
            break;
        }

        if (time() - $start > $timeout) {
            proc_terminate($proc);
            return ['out' => $out, 'err' => 'Timeout', 'code' => -1];
        }

        usleep(50000); // 50ms sleep
    }

    fclose($pipes[0]);
    fclose($pipes[1]);
    fclose($pipes[2]);
    $procCode = proc_close($proc);

    // Use proc_close code if status code missing (though status is more reliable for exitcode usually)
    if ($code === -1)
        $code = $procCode;

    return ['out' => $out, 'err' => $err, 'code' => $code];
}

// ════════════════════════════════════════════════════════
// ACTION: info
// ════════════════════════════════════════════════════════
if ($action === 'info') {
    header('Content-Type: application/json; charset=utf-8');

    $escapedUrl = escapeshellarg($url);
    // Remove 2>&1 to keep stderr separate
    // Add --force-ipv4 to prevent IPv6 timeouts
    // Increase timeout to 90 seconds
    $cmd = YTDLP . " --no-playlist --no-warnings --force-ipv4 --dump-json {$escapedUrl}";
    $result = runCmd($cmd, 90);

    if ($result['code'] !== 0) {
        $msg = 'ไม่สามารถดึงข้อมูลวิดีโอได้';
        // Check for timeout specifically
        if ($result['code'] === -1 && strpos($result['err'], 'Timeout') !== false) {
            $msg .= ' (หมดเวลาเชื่อมต่อ - กรุณาลองใหม่)';
        } elseif ($result['err']) {
            $msg .= ' (' . trim(substr($result['err'], 0, 200)) . ')';
        }
        echo json_encode(['success' => false, 'message' => $msg, 'code' => $result['code']]);
        exit;
    }

    $data = json_decode($result['out'], true);
    if (!$data) {
        echo json_encode(['success' => false, 'message' => 'ไม่สามารถอ่านข้อมูลวิดีโอได้ (JSON Parse error)', 'debug_out' => substr($result['out'], 0, 200)]);
        exit;
    }

    // Check available resolutions (Strict match)
    $formats = $data['formats'] ?? [];
    $available = [];
    // Initialize with false
    $resMap = ['1080' => false, '720' => false, '480' => false, '360' => false, '240' => false];

    foreach ($formats as $f) {
        $h = $f['height'] ?? 0;
        if (!$h)
            continue;

        // Map height to standard resolutions (approximate ranges)
        if ($h >= 1000)
            $resMap['1080'] = true;
        elseif ($h >= 700)
            $resMap['720'] = true;
        elseif ($h >= 400)
            $resMap['480'] = true;
        elseif ($h >= 300)
            $resMap['360'] = true;
        elseif ($h >= 200)
            $resMap['240'] = true;
    }

    // Build available list (sorted highest to lowest automatically if we iterate defined keys order?)
    // No, iterate defined keys to ensure order, but check strict availability
    foreach (['1080', '720', '480', '360', '240'] as $res) {
        if ($resMap[$res])
            $available[] = $res . 'p';
    }

    // Duration format
    $dur = (int) ($data['duration'] ?? 0);
    $durStr = gmdate($dur >= 3600 ? 'H:i:s' : 'i:s', $dur);

    echo json_encode([
        'success' => true,
        'title' => $data['title'] ?? 'ไม่ทราบชื่อ',
        'thumbnail' => $data['thumbnail'] ?? '',
        'duration' => $durStr,
        'channel' => $data['uploader'] ?? $data['channel'] ?? '',
        'view_count' => number_format((int) ($data['view_count'] ?? 0)),
        'upload_date' => $data['upload_date'] ?? '',
        'resolutions' => array_reverse($available),  // highest first
    ]);
    exit;
}

// ════════════════════════════════════════════════════════
// ACTION: video
// ════════════════════════════════════════════════════════
if ($action === 'video') {
    $quality = $_GET['quality'] ?? $input['quality'] ?? '720p';
    $height = (int) filter_var($quality, FILTER_SANITIZE_NUMBER_INT);

    if (!in_array($height, [240, 360, 480, 720, 1080])) {
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode(['success' => false, 'message' => 'ความละเอียดไม่ถูกต้อง']);
        exit;
    }

    // Get title for filename
    $escapedUrl = escapeshellarg($url);
    $titleCmd = YTDLP . " --no-playlist --no-warnings --get-title {$escapedUrl} 2>/dev/null";
    $titleRes = runCmd($titleCmd, 15);
    // Strip any warning lines, take last non-empty line as title
    $titleLines = array_filter(array_map('trim', explode("\n", $titleRes['out'])));
    $title = safeName(end($titleLines)) ?: 'video';

    $outFile = DL_DIR . uniqid('vid_') . "_{$height}p.mp4";
    $escaped = escapeshellarg($outFile);

    // Format selection: best video up to height + best audio, merged to mp4
    // Add --force-ipv4
    $formatStr = "bestvideo[height<={$height}][ext=mp4]+bestaudio[ext=m4a]/bestvideo[height<={$height}]+bestaudio/best[height<={$height}]";
    $cmd = YTDLP
        . " --no-playlist --no-warnings --force-ipv4"
        . " --format " . escapeshellarg($formatStr)
        . " --merge-output-format mp4"
        . " --ffmpeg-location " . escapeshellarg(dirname(FFMPEG))
        . " --output {$escaped}"
        . " {$escapedUrl}";

    // Increase download timeout to 600s (10 mins)
    $result = runCmd($cmd, 600);

    if ($result['code'] !== 0 || !file_exists($outFile)) {
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode(['success' => false, 'message' => 'ดาวน์โหลดวิดีโอไม่สำเร็จ ลองใหม่อีกครั้ง', 'debug' => substr($result['out'] . $result['err'], -500)]);
        exit;
    }

    $fileSize = filesize($outFile);
    $filename = $title . "_{$height}p.mp4";

    header('Content-Type: video/mp4');
    header('Content-Disposition: attachment; filename="' . rawurlencode($filename) . '"');
    header('Content-Length: ' . $fileSize);
    header('X-Content-Type-Options: nosniff');
    header('Cache-Control: no-cache');

    readfile($outFile);
    @unlink($outFile);
    exit;
}

// ════════════════════════════════════════════════════════
// ACTION: audio
// ════════════════════════════════════════════════════════
if ($action === 'audio') {
    $bitrate = $_GET['bitrate'] ?? $input['bitrate'] ?? '128';
    $bitrate = in_array((int) $bitrate, [128, 320]) ? (int) $bitrate : 128;

    // Get title for filename
    $escapedUrl = escapeshellarg($url);
    $titleCmd = YTDLP . " --no-playlist --no-warnings --get-title {$escapedUrl} 2>/dev/null";
    $titleRes = runCmd($titleCmd, 15);
    $titleLines = array_filter(array_map('trim', explode("\n", $titleRes['out'])));
    $title = safeName(end($titleLines)) ?: 'audio';

    $vidFile = DL_DIR . uniqid('aud_vid_') . '.mp4';
    $mp3File = DL_DIR . uniqid('aud_mp3_') . '.mp3';
    $escapedVid = escapeshellarg($vidFile);
    $escapedMp3 = escapeshellarg($mp3File);

    // Step 1: Download best audio-capable video
    // Add --force-ipv4, Increase timeout to 600s
    $cmd = YTDLP
        . " --no-playlist --no-warnings --force-ipv4"
        . " --format bestaudio[ext=m4a]/bestaudio/best"
        . " --ffmpeg-location " . escapeshellarg(dirname(FFMPEG))
        . " --output {$escapedVid}"
        . " {$escapedUrl}";

    $result = runCmd($cmd, 600);

    if ($result['code'] !== 0 || !file_exists($vidFile)) {
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode(['success' => false, 'message' => 'ดาวน์โหลดเสียงไม่สำเร็จ ลองใหม่อีกครั้ง']);
        exit;
    }

    // Step 2: Convert to MP3 with ffmpeg
    $ffmpegCmd = FFMPEG
        . " -y -i {$escapedVid}"
        . " -vn -ar 44100 -ac 2 -b:a {$bitrate}k"
        . " {$escapedMp3} 2>&1";

    $ffResult = runCmd($ffmpegCmd, 120);

    // Delete video file immediately after conversion
    @unlink($vidFile);

    if ($ffResult['code'] !== 0 || !file_exists($mp3File)) {
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode(['success' => false, 'message' => 'แปลงไฟล์เสียงไม่สำเร็จ ลองใหม่อีกครั้ง']);
        exit;
    }

    $fileSize = filesize($mp3File);
    $filename = $title . "_{$bitrate}kbps.mp3";

    header('Content-Type: audio/mpeg');
    header('Content-Disposition: attachment; filename="' . rawurlencode($filename) . '"');
    header('Content-Length: ' . $fileSize);
    header('X-Content-Type-Options: nosniff');
    header('Cache-Control: no-cache');

    readfile($mp3File);
    @unlink($mp3File);  // Delete MP3 after serving
    exit;
}

// ── Unknown action ────────────────────────────────────────
header('Content-Type: application/json; charset=utf-8');
echo json_encode(['success' => false, 'message' => 'Invalid action']);
