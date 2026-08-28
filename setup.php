<?php
/**
 * SarapadTool Database Setup Script
 */
header('Content-Type: text/html; charset=utf-8');

$DB_HOST = 'localhost';
$DB_USER = 'root';
$DB_PASS = '';
$DB_NAME = 'sarapadtool_db';

echo "<!DOCTYPE html>
<html lang='th'>
<head>
    <meta charset='UTF-8'>
    <meta name='viewport' content='width=device-width, initial-scale=1.0'>
    <title>SarapadTool Database Setup</title>
    <script src='https://cdn.tailwindcss.com'></script>
    <link href='https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css' rel='stylesheet'>
    <link href='https://fonts.googleapis.com/css2?family=Noto+Sans+Thai:wght@300;400;500;600;700;800&display=swap' rel='stylesheet'>
    <style>
        body { font-family: 'Noto Sans Thai', sans-serif; }
    </style>
</head>
<body class='bg-gray-900 text-gray-100 min-h-screen flex items-center justify-center p-4'>
    <div class='max-w-xl w-full bg-gray-800 rounded-2xl shadow-2xl border border-gray-700 p-8'>
        <div class='text-center mb-6'>
            <div class='w-16 h-16 bg-blue-500/20 text-blue-400 rounded-2xl flex items-center justify-center text-3xl mx-auto mb-4 border border-blue-500/30'>
                <i class='fas fa-database'></i>
            </div>
            <h1 class='text-2xl font-bold'>SarapadTool Database Setup</h1>
            <p class='text-sm text-gray-400 mt-1'>ระบบตั้งค่าฐานข้อมูลอัตโนมัติ</p>
        </div>
        <div class='space-y-4'>";

try {
    // 1. Connect to MySQL Server
    $pdo = new PDO("mysql:host={$DB_HOST};charset=utf8mb4", $DB_USER, $DB_PASS, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION
    ]);
    echo "<div class='flex items-center gap-3 p-3 bg-green-500/10 border border-green-500/20 text-green-400 rounded-xl text-sm'>
            <i class='fas fa-check-circle text-lg'></i>
            <span>เชื่อมต่อ MySQL Server สำเร็จ</span>
          </div>";

    // 2. Create Database
    $pdo->exec("CREATE DATABASE IF NOT EXISTS `{$DB_NAME}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci");
    $pdo->exec("USE `{$DB_NAME}`");
    echo "<div class='flex items-center gap-3 p-3 bg-green-500/10 border border-green-500/20 text-green-400 rounded-xl text-sm'>
            <i class='fas fa-check-circle text-lg'></i>
            <span>สร้าง/เลือกฐานข้อมูล `{$DB_NAME}` สำเร็จ</span>
          </div>";

    // 3. Read and Execute database.sql
    $sqlFile = __DIR__ . '/database.sql';
    if (!file_exists($sqlFile)) {
        throw new Exception("ไม่พบไฟล์ database.sql ในไดเรกทอรีราก");
    }

    $sql = file_get_contents($sqlFile);
    // Remove comments
    $sql = preg_replace('/--.*\n/', '', $sql);
    // Split queries by semicolon (simplified, assuming standard SQL structure)
    $queries = explode(';', $sql);
    
    $executedCount = 0;
    foreach ($queries as $query) {
        $query = trim($query);
        if (!empty($query)) {
            $pdo->exec($query);
            $executedCount++;
        }
    }
    
    echo "<div class='flex items-center gap-3 p-3 bg-green-500/10 border border-green-500/20 text-green-400 rounded-xl text-sm'>
            <i class='fas fa-check-circle text-lg'></i>
            <span>นำเข้าโครงสร้างตารางหลักจาก database.sql สำเร็จ ({$executedCount} คำสั่ง)</span>
          </div>";

    // 4. Setup additional tables (download_history)
    $ytdlSql = "
    CREATE TABLE IF NOT EXISTS download_history (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT DEFAULT NULL,
        video_title VARCHAR(255),
        file_name VARCHAR(255),
        youtube_url TEXT,
        resolution VARCHAR(50),
        file_type VARCHAR(20),
        ip_address VARCHAR(45),
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        is_deleted TINYINT(1) DEFAULT 0,
        INDEX idx_user (user_id),
        INDEX idx_ip (ip_address),
        INDEX idx_created (created_at)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    ";
    $pdo->exec($ytdlSql);
    echo "<div class='flex items-center gap-3 p-3 bg-green-500/10 border border-green-500/20 text-green-400 rounded-xl text-sm'>
            <i class='fas fa-check-circle text-lg'></i>
            <span>สร้างตาราง `download_history` สำเร็จ</span>
          </div>";

    // 5. Add ytdl_limits column to users
    $stmt = $pdo->query("SHOW COLUMNS FROM users LIKE 'ytdl_limits'");
    if (!$stmt->fetch()) {
        $pdo->exec("ALTER TABLE users ADD COLUMN ytdl_limits TEXT DEFAULT NULL");
        echo "<div class='flex items-center gap-3 p-3 bg-green-500/10 border border-green-500/20 text-green-400 rounded-xl text-sm'>
                <i class='fas fa-check-circle text-lg'></i>
                <span>เพิ่มคอลัมน์ `ytdl_limits` ในตาราง `users` สำเร็จ</span>
              </div>";
    } else {
        echo "<div class='flex items-center gap-3 p-3 bg-gray-500/10 border border-gray-500/20 text-gray-400 rounded-xl text-sm'>
                <i class='fas fa-info-circle text-lg'></i>
                <span>คอลัมน์ `ytdl_limits` ในตาราง `users` มีอยู่แล้ว</span>
              </div>";
    }

    // 6. Create pdf_documents & pdf_revisions tables as referenced in README2.md
    $pdfDocsSql = "
    CREATE TABLE IF NOT EXISTS pdf_documents (
        id INT AUTO_INCREMENT PRIMARY KEY,
        doc_name VARCHAR(255) NOT NULL,
        original_file_path VARCHAR(255) NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    ";
    $pdo->exec($pdfDocsSql);

    $pdfRevSql = "
    CREATE TABLE IF NOT EXISTS pdf_revisions (
        id INT AUTO_INCREMENT PRIMARY KEY,
        doc_id INT NOT NULL,
        revision_name VARCHAR(255) NOT NULL,
        editor_data JSON NOT NULL,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (doc_id) REFERENCES pdf_documents(id) ON DELETE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    ";
    $pdo->exec($pdfRevSql);
    echo "<div class='flex items-center gap-3 p-3 bg-green-500/10 border border-green-500/20 text-green-400 rounded-xl text-sm'>
            <i class='fas fa-check-circle text-lg'></i>
            <span>สร้างตาราง `pdf_documents` และ `pdf_revisions` สำเร็จ</span>
          </div>";

    // Create admin account if none exists
    $stmt = $pdo->query("SELECT COUNT(*) FROM users");
    $userCount = $stmt->fetchColumn();
    if ($userCount == 0) {
        $adminPass = password_hash('admin1234', PASSWORD_DEFAULT);
        $pdo->exec("INSERT INTO users (email, password_hash, full_name, role) VALUES ('admin@sarapadtool.com', '{$adminPass}', 'ผู้ดูแลระบบ', 'admin')");
        echo "<div class='flex flex-col gap-1 p-3 bg-blue-500/10 border border-blue-500/20 text-blue-400 rounded-xl text-sm'>
                <div class='flex items-center gap-3'>
                    <i class='fas fa-user-shield text-lg'></i>
                    <span class='font-semibold'>สร้างบัญชี Admin เริ่มต้นสำเร็จ</span>
                </div>
                <div class='pl-8 text-xs text-gray-400 mt-1'>
                    อีเมล: <span class='text-white font-mono'>admin@sarapadtool.com</span><br>
                    รหัสผ่าน: <span class='text-white font-mono'>admin1234</span>
                </div>
              </div>";
    }

    echo "<div class='mt-6 text-center'>
            <a href='index.html' class='inline-flex items-center gap-2 bg-blue-600 hover:bg-blue-500 text-white font-bold py-2.5 px-6 rounded-xl transition shadow-lg shadow-blue-600/20'>
                <i class='fas fa-home'></i> ไปหน้าแรก
            </a>
          </div>";

} catch (Exception $e) {
    echo "<div class='flex flex-col gap-1 p-3 bg-red-500/10 border border-red-500/20 text-red-400 rounded-xl text-sm'>
            <div class='flex items-center gap-3'>
                <i class='fas fa-times-circle text-lg'></i>
                <span class='font-semibold'>เกิดข้อผิดพลาด</span>
            </div>
            <p class='pl-8 text-xs text-red-300 mt-1'>" . htmlspecialchars($e->getMessage()) . "</p>
          </div>";
}

echo "        </div>
    </div>
</body>
</html>";
