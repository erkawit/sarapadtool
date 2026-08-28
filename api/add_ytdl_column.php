<?php
require_once __DIR__ . '/db_config.php';

try {
    // Check if column exists
    $stmt = $pdo->query("SHOW COLUMNS FROM users LIKE 'ytdl_limits'");
    if ($stmt->fetch()) {
        echo "Column 'ytdl_limits' already exists.";
    } else {
        // Add column
        $pdo->exec("ALTER TABLE users ADD COLUMN ytdl_limits TEXT DEFAULT NULL");
        echo "Column 'ytdl_limits' added successfully.";
    }
} catch (PDOException $e) {
    echo "Error: " . $e->getMessage();
}
?>