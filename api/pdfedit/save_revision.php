<?php
// api/pdfedit/save_revision.php
require_once __DIR__ . '/../db_config.php';

header('Content-Type: application/json');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'message' => 'Method not allowed']);
    exit;
}

$input = json_decode(file_get_contents('php://input'), true);

if (!isset($input['doc_id']) || !isset($input['editor_data'])) {
    echo json_encode(['success' => false, 'message' => 'Missing data']);
    exit;
}

$docId = $input['doc_id'];
$data = json_encode($input['editor_data']);
$name = isset($input['revision_name']) ? $input['revision_name'] : 'Revision ' . date('Y-m-d H:i');

try {
    $stmt = $pdo->prepare("INSERT INTO pdf_revisions (doc_id, revision_name, editor_data) VALUES (:doc_id, :name, :data)");
    $stmt->execute([
        ':doc_id' => $docId,
        ':name' => $name,
        ':data' => $data
    ]);
    
    echo json_encode(['success' => true, 'message' => 'Revision saved', 'rev_id' => $pdo->lastInsertId()]);
} catch (PDOException $e) {
    echo json_encode(['success' => false, 'message' => 'DB Error: ' . $e->getMessage()]);
}
