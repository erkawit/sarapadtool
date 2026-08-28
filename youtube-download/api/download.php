<?php
// Prevent timeouts for long downloads
set_time_limit(0);
ini_set('max_execution_time', 0);

// Suppress warnings/errors that would break JSON structure
ini_set('display_errors', 0);
error_reporting(0);

// Start output buffering to catch any stray output
ob_start();

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

// Include DB config and start session to access user data
require_once __DIR__ . '/../../api/db_config.php';

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

// Application Configuration
define('DOWNLOAD_DIR', '../downloads/');

// Detect OS
$isWindows = strtoupper(substr(PHP_OS, 0, 3)) === 'WIN';

// Adjust this path if yt-dlp is not in system PATH
if ($isWindows) {
    define('YTDLP_PATH', realpath(__DIR__ . '/../yt-dlp.exe') ?: __DIR__ . '/../yt-dlp.exe');
    define('FFMPEG_PATH', realpath(__DIR__ . '/../ffmpeg.exe') ?: __DIR__ . '/../ffmpeg.exe');
} else {
    // Linux/Unix paths - assuming binaries are in the same folder or in PATH
    // You might need to chmod +x these files
    $localYtDlp = __DIR__ . '/../yt-dlp';
    define('YTDLP_PATH', file_exists($localYtDlp) ? realpath($localYtDlp) : 'yt-dlp');
    
    $localFfmpeg = __DIR__ . '/../ffmpeg';
    define('FFMPEG_PATH', file_exists($localFfmpeg) ? realpath($localFfmpeg) : 'ffmpeg');
}

// Recursive function to force UTF-8 encoding
function utf8ize($mixed)
{
    if (is_array($mixed)) {
        foreach ($mixed as $key => $value) {
            $mixed[$key] = utf8ize($value);
        }
    } else if (is_string($mixed)) {
        return mb_convert_encoding($mixed, "UTF-8", "UTF-8");
    }
    return $mixed;
}

function respond($data)
{
    // Clean any previous output (warnings, echoes)
    ob_clean();

    // Sanitize data recursively
    $data = utf8ize($data);

    $json = json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);

    if ($json === false) {
        // If encoding fails (e.g. bad characters), return a safe error
        echo json_encode([
            'success' => false,
            'message' => 'Internal JSON Error: ' . json_last_error_msg()
        ]);
    } else {
        echo $json;
    }
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    respond(['success' => false, 'message' => 'Invalid Request Method']);
}

$url = $_POST['url'] ?? '';
$format = $_POST['format'] ?? 'video';
$quality = $_POST['quality'] ?? 'best';
$id = $_POST['id'] ?? uniqid(); // Progress tracking ID

// Ensure temp dir exists
$tempDir = __DIR__ . '/../temp/';
if (!is_dir($tempDir))
    mkdir($tempDir, 0777, true);

$logFile = $tempDir . $id . '.log';

if (empty($url)) {
    respond(['success' => false, 'message' => 'URL is required']);
}

// Basic URL Validation
if (!filter_var($url, FILTER_VALIDATE_URL)) {
    respond(['success' => false, 'message' => 'Invalid URL format']);
}

// Prepare Download Directory
if (!is_dir(DOWNLOAD_DIR)) {
    if (!mkdir(DOWNLOAD_DIR, 0777, true)) {
        respond(['success' => false, 'message' => 'Failed to create download directory']);
    }
}
$absDownloadDir = realpath(DOWNLOAD_DIR);

// ------------------------------------------------------------------
// STEP 1: Fetch Video Title First
// ------------------------------------------------------------------
// We fetch the title first to:
// 1. Get the real YouTube title (including Thai chars).
// 2. Control the filename manually so we know exactly what to look for/return.
// 3. Avoid parsing yt-dlp's complex download output for filenames.

// Command to get title (Force UTF-8 with chcp 65001 on Windows)
// We add --encoding utf-8 to yt-dlp to ensure it outputs UTF-8
if ($isWindows) {
    $titleCmd = 'chcp 65001 & ' . YTDLP_PATH . ' --get-title --encoding utf-8 --no-warnings --no-playlist ' . escapeshellarg($url);
} else {
    // On Linux, chcp is not needed. Ensure LANG is set if necessary, though yt-dlp usually handles it.
    // We can prepend LC_ALL=C.UTF-8 or similar if needed, but standard environment usually suffices.
    $titleCmd = YTDLP_PATH . ' --get-title --encoding utf-8 --no-warnings --no-playlist ' . escapeshellarg($url);
}
exec($titleCmd, $titleOutput, $titleReturn);

// Filter out empty lines or "Active code page" messages
$videoTitle = 'video_' . time(); // Default fallback
foreach ($titleOutput as $line) {
    if (trim($line) !== '' && strpos($line, 'Active code page') === false) {
        $videoTitle = trim($line);
        break; // Take the first valid line
    }
}

// Ensure Title is UTF-8
if (!mb_check_encoding($videoTitle, 'UTF-8')) {
    $videoTitle = mb_convert_encoding($videoTitle, 'UTF-8', 'auto');
}

// Sanitize Filename (Remove illegal chars for Windows/Linux: < > : " / \ | ? *)
// We keep Thai characters and spaces.
$sanitizedTitle = preg_replace('/[<>:"\/\\|?*]/', '', $videoTitle);
$sanitizedTitle = trim($sanitizedTitle);
if (empty($sanitizedTitle))
    $sanitizedTitle = 'video_' . time();

// ------------------------------------------------------------------
// STEP 2: Configure Download Command
// ------------------------------------------------------------------

$cmd = YTDLP_PATH;

// Use the sanitized title in the output template
// Note: We use the specific filename, so we don't rely on %(title)s anymore for the name part,
// strictly controlling the output.
// We must ensure that the filename passed to command line is properly handled.
$outputTemplate = $absDownloadDir . DIRECTORY_SEPARATOR . $sanitizedTitle . '.%(ext)s';

$options = [
    '--no-playlist',
    // '--no-progress', // Enable progress for tracking!
    '--newline', // Output each progress on a new line
    '--encoding', 'utf-8', // Force yt-dlp to output/handle UTF-8
    // '--restrict-filenames', // Removed to allow Thai characters
    '--ffmpeg-location',
    FFMPEG_PATH,
    '-o',
    '"' . $outputTemplate . '"',
];

// Format Specific Options
if ($format === 'audio') {
    // Audio Extraction (MP3)
    $options[] = '-x';
    $options[] = '--audio-format';
    $options[] = 'mp3';
    $options[] = '--audio-quality';
    $options[] = '0';

} else {
    // Video Download
    $formatStr = "bestvideo[ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]/best";

    if (is_numeric($quality)) {
        $formatStr = "bestvideo[height<={$quality}][ext=mp4]+bestaudio[ext=m4a]/best[height<={$quality}][ext=mp4]/best";
    }

    $options[] = '-f';
    $options[] = escapeshellarg($formatStr);
    $options[] = '--merge-output-format';
    $options[] = 'mp4';
}

$options[] = escapeshellarg($url);

// ------------------------------------------------------------------
// STEP 3: Execute Download with Logging
// ------------------------------------------------------------------

// Redirect output to log file for progress tracking
// Redirect output to log file for progress tracking
if ($isWindows) {
    $fullCmd = 'chcp 65001 & ' . $cmd . ' ' . implode(' ', $options) . ' > ' . escapeshellarg($logFile) . ' 2>&1';
} else {
    $fullCmd = $cmd . ' ' . implode(' ', $options) . ' > ' . escapeshellarg($logFile) . ' 2>&1';
}

// Initialize log file
file_put_contents($logFile, "Starting download...\n");

exec($fullCmd, $dummyOutput, $returnCode);

// Read output from log file into $output array for consistency with existing logic
$output = file($logFile, FILE_IGNORE_NEW_LINES);

// Cleanup log file
if (file_exists($logFile))
    unlink($logFile);

if ($returnCode !== 0) {
    respond([
        'success' => false,
        'message' => 'Download failed (Code: ' . $returnCode . ')',
        'command' => $fullCmd,
        'debug' => implode("\n", $output)
    ]);
}

// ------------------------------------------------------------------
// STEP 4: Verification & Response
// ------------------------------------------------------------------

// We know the filename because we set it!
// Format might define extension
$ext = ($format === 'audio') ? 'mp3' : 'mp4';
$expectedFilename = $sanitizedTitle . '.' . $ext;
$expectedPath = $absDownloadDir . DIRECTORY_SEPARATOR . $expectedFilename;

// Sometimes yt-dlp might merge into mkv if mp4 not available (though we forced merge-output-format mp4)
// Check exact match first
$finalFilename = $expectedFilename;

if (!file_exists($expectedPath)) {
    // Fallback: This is rare if yt-dlp succeeded.
    respond([
        'success' => false,
        'message' => 'File not found after processing. (Expected: ' . $expectedFilename . ')',
        'debug_file' => $expectedPath,
        'debug_output' => $output
    ]);
}

// Server check path relative to api/ (Use raw filename for filesystem check)
$checkPath = '../downloads/' . $finalFilename;

// Save to History Database
if (isset($_SESSION['user_id']) && isset($pdo)) {
    try {
        $stmt = $pdo->prepare("INSERT INTO download_history (user_id, video_title, file_name, youtube_url, resolution, file_type) VALUES (:uid, :title, :fname, :url, :res, :type)");
        $stmt->execute([
            ':uid' => $_SESSION['user_id'],
            ':title' => $videoTitle,
            ':fname' => $finalFilename,
            ':url' => $url,
            ':res' => ($format === 'audio') ? 'Audio Only' : ($quality === 'best' ? 'Best' : $quality . 'p'),
            ':type' => ($format === 'audio') ? 'Audio' : 'Video'
        ]);
    } catch (PDOException $e) {
        // Log error silently or just ignore as it's not critical for the user flow
    }
}

// Path for client-side download (Use URL encoded filename for browser)
// Use stream.php to handle filename encoding issues reliably
$publicUrl = 'api/stream.php?file=' . rawurlencode($finalFilename);

respond([
    'success' => true,
    'message' => 'Download successful',
    'download_url' => $publicUrl,
    'filename' => $finalFilename,
    'video_title' => $videoTitle
]);
