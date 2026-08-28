<?php
/**
 * SarapadTool - Real-time Stats API
 * 
 * Handles:
 * 1. Increment page view count for a tool
 * 2. Return real-time stats (views & usage)
 */

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

require_once __DIR__ . '/db_config.php';


$input = json_decode(file_get_contents('php://input'), true);
$action = $_GET['action'] ?? $input['action'] ?? '';
$tool = $_GET['tool'] ?? $input['tool'] ?? '';

if (empty($tool)) {
    echo json_encode(['success' => false, 'message' => 'Tool name required']);
    exit;
}

// Clean tool name
$tool = preg_replace('/[^a-z0-9_]/', '', strtolower($tool));

if ($action === 'view') {
    // 1. Increment View Count
    // Using ON DUPLICATE KEY UPDATE to insure row exists
    $stmt = $pdo->prepare("INSERT INTO tool_stats (tool_name, view_count, usage_count) VALUES (:tool, 1, 0)
        ON DUPLICATE KEY UPDATE view_count = view_count + 1");
    $stmt->execute([':tool' => $tool]);
}

// 2. Fetch Helper: Get Stats
// Usage count: strictly from usage_tracking table (source of truth)
// View count: strictly from tool_stats table
try {
    // Get Views
    $stmtView = $pdo->prepare("SELECT view_count FROM tool_stats WHERE tool_name = :tool");
    $stmtView->execute([':tool' => $tool]);
    $viewData = $stmtView->fetch();
    $views = $viewData ? (int) $viewData['view_count'] : 0;

    // Get Usage (Works/Files processed)
    // Cached in tool_stats? Or live count?
    // For "realtime" feeling but performance, let's query the usage_tracking table directly.
    // Index on tool_name is missing? Ah, looking at schema: `tool_name` has no index in usage_tracking!
    // This might be slow if table grows large.
    // Let's optimize: Store usage_count in tool_stats as a cache, update it on usage.

    // Check if we should sync usage count (e.g. periodically or if 0)
    // For now, let's just query usage_tracking directly to be accurate, 
    // BUT we should add an index for performance if possible. 
    // ALTER TABLE usage_tracking ADD INDEX idx_tool_name (tool_name);

    $stmtUsage = $pdo->prepare("SELECT COUNT(*) as cnt FROM usage_tracking WHERE tool_name = :tool");
    $stmtUsage->execute([':tool' => $tool]);
    $usageData = $stmtUsage->fetch();
    $usage = $usageData ? (int) $usageData['cnt'] : 0;

    echo json_encode([
        'success' => true,
        'tool' => $tool,
        'views' => $views,
        'usage' => $usage,
        'views_formatted' => number_format($views),
        'usage_formatted' => number_format($usage)
    ]);

} catch (PDOException $e) {
    echo json_encode(['success' => false, 'error' => $e->getMessage()]);
}
