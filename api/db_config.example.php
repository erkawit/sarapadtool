<?php
/**
 * SarapadTool - Database Configuration Template
 *
 * INSTRUCTIONS:
 *   1. Copy this file: cp db_config.example.php db_config.php
 *   2. Fill in your actual database credentials below
 *   3. db_config.php is in .gitignore — never commit it!
 */

// ── Option A: Direct values (simple setup) ────────────────
$DB_HOST = 'localhost';           // e.g. sql201.infinityfree.com
$DB_NAME = 'sarapadtool_db';     // e.g. if0_41178439_sarapadtool_db
$DB_USER = 'root';               // e.g. if0_41178439
$DB_PASS = '';                   // your database password

// ── Option B: Environment variables (recommended for VPS) ─
// $DB_HOST = getenv('DB_HOST') ?: 'localhost';
// $DB_NAME = getenv('DB_NAME') ?: 'sarapadtool_db';
// $DB_USER = getenv('DB_USER') ?: 'root';
// $DB_PASS = getenv('DB_PASS') ?: '';

// ── Create PDO connection ─────────────────────────────────
try {
    $pdo = new PDO(
        "mysql:host={$DB_HOST};dbname={$DB_NAME};charset=utf8mb4",
        $DB_USER,
        $DB_PASS,
        [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES   => false,
        ]
    );
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'ไม่สามารถเชื่อมต่อฐานข้อมูลได้']);
    exit;
}
