<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

// require_once 'auth.php'; // REMOVED to prevent JSON pollution ("Invalid action")

// Configuration
$UPLOAD_DIR = '../uploads/';
$MAX_FILE_SIZE = 500 * 1024 * 1024; // 500MB
$ALLOWED_FORMATS = ['mp4', 'avi', 'mov', 'mkv', 'flv', 'wmv', 'webm', 'wav'];

// Helper to find FFmpeg
function getFFmpegPath()
{
    $paths = [
        'ffmpeg', // PATH
        __DIR__ . '/../youtube-download/ffmpeg.exe', // Project Local
        'C:/WINDOWS/ffmpeg.exe', // System Folder
        '/usr/bin/ffmpeg',
        '/usr/local/bin/ffmpeg',
        '/opt/homebrew/bin/ffmpeg', // Mac Homebrew
        'C:/ffmpeg/bin/ffmpeg.exe', // Common Windows
    ];
    foreach ($paths as $p) {
        $out = [];
        $ret = 0;
        exec("$p -version", $out, $ret);
        if ($ret === 0)
            return $p;
    }
    return null;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'message' => 'Invalid Request Method']);
    exit;
}

// 1. Check FFmpeg availability
$ffmpegPath = getFFmpegPath();
if (!$ffmpegPath) {
    echo json_encode([
        'success' => false,
        'message' => 'System Error: FFmpeg not installed or configured on server.',
        'debug' => 'Please install FFmpeg to use this feature.'
    ]);
    exit;
}

// 2. Check File Upload
if (!isset($_FILES['file']) || $_FILES['file']['error'] !== UPLOAD_ERR_OK) {
    echo json_encode(['success' => false, 'message' => 'Upload failed or no file selected']);
    exit;
}

$file = $_FILES['file'];
$ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));

if (!in_array($ext, $ALLOWED_FORMATS)) {
    echo json_encode(['success' => false, 'message' => 'Format not supported (Video/Audio only)']);
    exit;
}

if ($file['size'] > $MAX_FILE_SIZE) {
    echo json_encode(['success' => false, 'message' => 'File too large (Max 500MB)']);
    exit;
}

// 3. Process
$targetFormat = $_POST['format'] ?? 'mp3';
if (!in_array($targetFormat, ['mp3', 'm4a']))
    $targetFormat = 'mp3';

// Create Upload Dir
if (!file_exists($UPLOAD_DIR))
    mkdir($UPLOAD_DIR, 0777, true);

$uniqueId = uniqid() . '_' . time();
$inputPath = $UPLOAD_DIR . $uniqueId . '.' . $ext;
$outputFilename = pathinfo($file['name'], PATHINFO_FILENAME) . '.' . $targetFormat;
$outputPath = $UPLOAD_DIR . $uniqueId . '_' . $outputFilename; // Store with unique prefix physically

if (!move_uploaded_file($file['tmp_name'], $inputPath)) {
    echo json_encode(['success' => false, 'message' => 'Failed to move uploaded file']);
    exit;
}

// 4. Run Conversion
// Command: ffmpeg -i input -vn -acodec (libmp3lame/aac) options output
$cmd = '';
$inputArg = escapeshellarg($inputPath);
$outputArg = escapeshellarg($outputPath);

if ($targetFormat === 'mp3') {
    // MP3: -q:a 2 (High quality VBR ~190kbps)
    $cmd = "$ffmpegPath -i $inputArg -vn -acodec libmp3lame -q:a 2 $outputArg 2>&1";
} else {
    // M4A: AAC -b:a 192k
    $cmd = "$ffmpegPath -i $inputArg -vn -acodec aac -b:a 192k $outputArg 2>&1";
}

$output = [];
$returnVar = 0;
exec($cmd, $output, $returnVar);

// Cleanup input
if (file_exists($inputPath))
    unlink($inputPath);

if ($returnVar !== 0) {
    // Log error
    error_log("FFmpeg Error: " . implode("\n", $output));
    echo json_encode(['success' => false, 'message' => 'Conversion failed', 'debug' => implode("\n", $output)]);
    if (file_exists($outputPath))
        unlink($outputPath);
    exit;
}

// 5. Success
echo json_encode([
    'success' => true,
    'downloadUrl' => 'uploads/' . basename($outputPath),
    'filename' => $outputFilename,
    'size' => filesize($outputPath)
]);
