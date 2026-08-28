<?php
// api/pdfedit/upload.php
require_once __DIR__ . '/../db_config.php';

header('Content-Type: application/json');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['success' => false, 'message' => 'Method not allowed']);
    exit;
}

if (!isset($_FILES['pdfFile'])) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'No file uploaded']);
    exit;
}

$file = $_FILES['pdfFile'];
if ($file['error'] !== UPLOAD_ERR_OK) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'File upload error: ' . $file['error']]);
    exit;
}

// Check mime type (basic check)
$mime = mime_content_type($file['tmp_name']);
if ($mime !== 'application/pdf') {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'Invalid file type. Only PDF allowed.']);
    exit;
}

// Generate unique filename
$originalName = $file['name'];
$ext = pathinfo($originalName, PATHINFO_EXTENSION);
$newFilename = uniqid('doc_', true) . '.' . $ext;
$uploadDir = __DIR__ . '/../../uploads/pdf_originals/';

if (!is_dir($uploadDir)) {
    mkdir($uploadDir, 0777, true);
}

$destination = $uploadDir . $newFilename;

if (move_uploaded_file($file['tmp_name'], $destination)) {
    // Save to database
    try {
        $stmt = $pdo->prepare("INSERT INTO pdf_documents (doc_name, original_file_path) VALUES (:name, :path)");
        $relativePath = 'uploads/pdf_originals/' . $newFilename;
        $stmt->execute([':name' => $originalName, ':path' => $relativePath]);
        $docId = $pdo->lastInsertId();

        echo json_encode([
            'success' => true,
            'message' => 'File uploaded successfully',
            'doc_id' => $docId,
            'file_url' => $relativePath,
            'doc_name' => $originalName
        ]);
    } catch (PDOException $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Database error: ' . $e->getMessage()]);
    }
} else {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Failed to move uploaded file']);
}
