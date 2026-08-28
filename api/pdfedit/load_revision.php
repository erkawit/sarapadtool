<?php
// api/pdfedit/load_revision.php
require_once __DIR__ . '/../db_config.php';

header('Content-Type: application/json');

if (!isset($_GET['rev_id'])) {
    echo json_encode(['success' => false, 'message' => 'Missing rev_id']);
    exit;
}

$revId = $_GET['rev_id'];

try {
    $stmt = $pdo->prepare("SELECT * FROM pdf_revisions WHERE id = :id");
    $stmt->execute([':id' => $revId]);
    $revision = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($revision) {
        $revision['editor_data'] = json_decode($revision['editor_data']);
        echo json_encode(['success' => true, 'revision' => $revision]);
    } else {
        echo json_encode(['success' => false, 'message' => 'Revision not found']);
    }
} catch (PDOException $e) {
    echo json_encode(['success' => false, 'message' => 'DB Error']);
}
