<?php
/**
 * api/office2pdf.php
 * Convert Office documents (Word/Excel/PowerPoint/ODF) to PDF using LibreOffice headless
 */

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'error' => 'Method not allowed']);
    exit;
}

// ─── Find LibreOffice binary ─────────────────────────────────
$loPaths = [
    '/Applications/LibreOffice.app/Contents/MacOS/soffice',
    '/usr/bin/libreoffice',
    '/usr/bin/soffice',
    '/usr/local/bin/libreoffice',
    '/usr/local/bin/soffice',
    '/opt/homebrew/bin/libreoffice',
    '/opt/homebrew/bin/soffice',
];
$loPath = null;
foreach ($loPaths as $p) {
    if (file_exists($p) && is_executable($p)) {
        $loPath = $p;
        break;
    }
}
if (!$loPath) {
    echo json_encode(['success' => false, 'error' => 'LibreOffice ไม่ได้ติดตั้งบนเซิร์ฟเวอร์ กรุณาติดตั้ง LibreOffice ก่อน']);
    exit;
}

// ─── Validate upload ─────────────────────────────────────────
if (empty($_FILES['file'])) {
    echo json_encode(['success' => false, 'error' => 'ไม่พบไฟล์ที่อัปโหลด']);
    exit;
}
$file = $_FILES['file'];
if ($file['error'] !== UPLOAD_ERR_OK) {
    echo json_encode(['success' => false, 'error' => 'อัปโหลดไฟล์ล้มเหลว (code ' . $file['error'] . ']']);
    exit;
}

$allowed = [
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.oasis.opendocument.text',
    'application/vnd.oasis.opendocument.text-template',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'application/vnd.oasis.opendocument.spreadsheet',
    'application/vnd.oasis.opendocument.spreadsheet-template',
    'application/vnd.ms-powerpoint',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'application/vnd.oasis.opendocument.presentation',
    'application/vnd.oasis.opendocument.presentation-template',
    'application/octet-stream', // fallback for some browsers
];
$allowedExt = ['doc', 'docx', 'odt', 'ott', 'xls', 'xlsx', 'ods', 'ots', 'ppt', 'pptx', 'odp', 'otp'];
$ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
if (!in_array($ext, $allowedExt)) {
    echo json_encode(['success' => false, 'error' => 'ไม่รองรับนามสกุลไฟล์ .' . $ext]);
    exit;
}
if ($file['size'] > 50 * 1024 * 1024) { // 50MB limit
    echo json_encode(['success' => false, 'error' => 'ไฟล์ใหญ่เกิน 50MB']);
    exit;
}

// ─── Temp directory ──────────────────────────────────────────
$tmpDir = sys_get_temp_dir() . '/office2pdf_' . uniqid();
mkdir($tmpDir, 0755, true);

$inputPath = $tmpDir . '/' . basename($file['name']);
if (!move_uploaded_file($file['tmp_name'], $inputPath)) {
    echo json_encode(['success' => false, 'error' => 'ไม่สามารถบันทึกไฟล์ชั่วคราวได้']);
    rmdir($tmpDir);
    exit;
}

// ─── Run LibreOffice ─────────────────────────────────────────
// Use a unique user profile dir to avoid lock conflicts with running LO instance
$userProfile = $tmpDir . '/lo_profile';
mkdir($userProfile, 0755, true);

$cmd = escapeshellarg($loPath)
    . ' --headless'
    . ' --norestore'
    . ' --nofirststartwizard'
    . ' -env:UserInstallation=' . escapeshellarg('file://' . $userProfile)
    . ' --convert-to pdf'
    . ' --outdir ' . escapeshellarg($tmpDir)
    . ' ' . escapeshellarg($inputPath)
    . ' 2>&1';

$output = [];
$returnCode = 0;
exec($cmd, $output, $returnCode);

// ─── Find output PDF ─────────────────────────────────────────
$baseName = pathinfo($file['name'], PATHINFO_FILENAME);
$pdfPath = $tmpDir . '/' . $baseName . '.pdf';

if (!file_exists($pdfPath) || filesize($pdfPath) === 0) {
    // Cleanup
    array_map('unlink', glob($tmpDir . '/*'));
    rmdir($tmpDir);
    $errMsg = implode("\n", $output);
    echo json_encode(['success' => false, 'error' => 'LibreOffice ไม่สามารถแปลงไฟล์ได้: ' . $errMsg]);
    exit;
}

// ─── Stream PDF to client ────────────────────────────────────
$pdfSize = filesize($pdfPath);
$outName = $baseName . '.pdf';

// Return as base64 JSON (avoids header conflicts)
$pdfData = base64_encode(file_get_contents($pdfPath));

// Cleanup
@unlink($inputPath);
@unlink($pdfPath);
array_map('unlink', glob($userProfile . '/*'));
@rmdir($userProfile);
@rmdir($tmpDir);

echo json_encode([
    'success' => true,
    'filename' => $outName,
    'size' => $pdfSize,
    'data' => $pdfData,
]);
