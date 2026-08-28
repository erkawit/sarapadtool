<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');

// Disable cache
header("Cache-Control: no-store, no-cache, must-revalidate, max-age=0");
header("Cache-Control: post-check=0, pre-check=0", false);
header("Pragma: no-cache");

$id = $_GET['id'] ?? '';

if (empty($id) || !preg_match('/^[a-f0-9-]+$/', $id)) {
    echo json_encode(['progress' => 0, 'status' => 'Invalid ID']);
    exit;
}

$logFile = __DIR__ . '/../temp/' . $id . '.log';

if (!file_exists($logFile)) {
    echo json_encode(['progress' => 0, 'status' => 'waiting']);
    exit;
}

// Read the last few lines to find progress
// Efficiently reading from end of file
$handle = fopen($logFile, 'rb');
if ($handle === false) {
    echo json_encode(['progress' => 0, 'status' => 'error opening log']);
    exit;
}

// Seek to end
fseek($handle, -1024, SEEK_END);
if (ftell($handle) < 0)
    fseek($handle, 0); // Handle small files

$content = fread($handle, 1024);
fclose($handle);

if (!$content) {
    echo json_encode(['progress' => 0, 'status' => 'starting']);
    exit;
}

// Parse progress from yt-dlp output
// Example: [download]  45.6% of 10.00MiB at  2.00MiB/s ETA 00:03
$lines = explode("\n", $content);
$progress = 0;
$status = 'downloading';

foreach (array_reverse($lines) as $line) {
    if (preg_match('/\[download\]\s+(\d+\.\d+)%/', $line, $matches)) {
        $progress = floatval($matches[1]);
        break;
    }
    if (strpos($line, 'Destination:') !== false) {
        $status = 'starting download';
    }
    if (strpos($line, 'Merging formats') !== false) {
        $progress = 99;
        $status = 'processing';
        break;
    }
}

echo json_encode([
    'progress' => $progress,
    'status' => $status
]);
