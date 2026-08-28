<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

// Include DB config and start session to access user data
require_once __DIR__ . '/../../api/db_config.php';

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

$response = [
    'logged_in' => false,
    'user' => null,
    'history' => []
];

if (isset($_SESSION['user_id'])) {
    $userId = $_SESSION['user_id'];
    $response['logged_in'] = true;

    // 1. Get User Info
    try {
        $stmt = $pdo->prepare("SELECT id, username, full_name, avatar, role, can_use_ytdl, ytdl_limits FROM users WHERE id = :id");
        $stmt->execute([':id' => $userId]);
        $user = $stmt->fetch(PDO::FETCH_ASSOC);
        if ($user) {
            $response['user'] = $user;
        }
    } catch (PDOException $e) {
        // Handle DB error silently for user info
    }

    // 2. Get Download History
    try {
        $stmt = $pdo->prepare("SELECT * FROM download_history WHERE user_id = :uid ORDER BY created_at DESC LIMIT 50");
        $stmt->execute([':uid' => $userId]);
        $history = $stmt->fetchAll(PDO::FETCH_ASSOC);
        $response['history'] = $history;
    } catch (PDOException $e) {
        // Handle DB error
    }
}

// 3. Cleanup Old Files (Run on every profile load for simplicity)
// Define downloads directory
$downloadDir = __DIR__ . '/../downloads/';
$retentionPeriod = 24 * 60 * 60; // 24 hours in seconds

if (is_dir($downloadDir)) {
    $files = scandir($downloadDir);
    foreach ($files as $file) {
        if ($file === '.' || $file === '..')
            continue;

        $filePath = $downloadDir . $file;
        if (is_file($filePath)) {
            // Check if file is older than 24 hours
            if (time() - filemtime($filePath) > $retentionPeriod) {
                unlink($filePath); // Delete file
                // We do NOT delete the database record as per requirements
            }
        }
    }
}

echo json_encode($response);
?>