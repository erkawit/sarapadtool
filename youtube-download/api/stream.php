<?php
// Prevent timeouts
set_time_limit(0);
ini_set('max_execution_time', 0);

// Basic configuration
define('DOWNLOAD_DIR', '../downloads/');

$filename = $_GET['file'] ?? '';

if (empty($filename)) {
    http_response_code(400);
    die('Filename required.');
}

// Security: Prevent directory traversal
$filename = basename($filename);
$filepath = __DIR__ . '/../downloads/' . $filename;

if (!file_exists($filepath)) {
    // Try to handle potential encoding issues by globbing? 
    // Or just fail.
    http_response_code(404);
    die('File not found.');
}

// Determine MIME type
$ext = strtolower(pathinfo($filepath, PATHINFO_EXTENSION));
$mimeType = 'application/octet-stream';
switch ($ext) {
    case 'mp4':
        $mimeType = 'video/mp4';
        break;
    case 'mp3':
        $mimeType = 'audio/mpeg';
        break;
    case 'm4a':
        $mimeType = 'audio/mp4';
        break;
    case 'webm':
        $mimeType = 'video/webm';
        break;
}

// Serve file
header('Content-Description: File Transfer');
header('Content-Type: ' . $mimeType);
header('Content-Disposition: attachment; filename="' . $filename . '"');
header('Expires: 0');
header('Cache-Control: must-revalidate');
header('Pragma: public');
header('Content-Length: ' . filesize($filepath));

// Clear buffer just in case
if (ob_get_level())
    ob_end_clean();

readfile($filepath);
exit;
