<?php
// api/pdfedit/list_revisions.php
require_once __DIR__ . '/../db_config.php';

header('Content-Type: application/json');

if (!isset($_GET['doc_id'])) {
    echo json_encode(['success' => false, 'message' => 'Missing doc_id']);
    exit;
}

$docId = $_GET['doc_id'];

try {
    $stmt = $pdo->prepare("SELECT id, revision_name, updated_at FROM pdf_revisions WHERE doc_id = :doc_id ORDER BY updated_at DESC");
    $stmt->execute([':doc_id' => $docId]);
    $revisions = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    echo json_encode(['success' => true, 'revisions' => $revisions]);
} catch (PDOException $e) {
    echo json_encode(['success' => false, 'message' => 'DB Error']);
}
