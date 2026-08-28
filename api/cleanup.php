<?php
/**
 * SarapadTool - File Cleanup & Tracking API
 * 
 * Handles:
 * 1. track_file   - Record a new file upload/process operation
 * 2. mark_downloaded - Mark file as downloaded, set 24h auto-delete timer
 * 3. cleanup      - Delete expired files (24h after download)
 * 4. get_file_history - Get file activity history for a user
 * 
 * Can be called as API or via cron:
 *   php cleanup.php --cron     (command-line cleanup)
 *   GET cleanup.php?action=cleanup  (web-triggered cleanup)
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


// Ensure temp_files table exists
try {
    $pdo->exec("CREATE TABLE IF NOT EXISTS temp_files (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT DEFAULT NULL,
        ip_address VARCHAR(45) NOT NULL,
        tool_name VARCHAR(50) NOT NULL,
        original_filename VARCHAR(255) NOT NULL,
        stored_filename VARCHAR(255) DEFAULT NULL,
        file_size BIGINT DEFAULT 0,
        file_path VARCHAR(500) DEFAULT NULL,
        output_filename VARCHAR(255) DEFAULT NULL,
        output_path VARCHAR(500) DEFAULT NULL,
        output_size BIGINT DEFAULT 0,
        status ENUM('uploaded', 'processing', 'downloaded', 'expired', 'deleted') DEFAULT 'uploaded',
        uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        downloaded_at TIMESTAMP NULL DEFAULT NULL,
        expires_at TIMESTAMP NULL DEFAULT NULL,
        deleted_at TIMESTAMP NULL DEFAULT NULL,
        INDEX idx_expires (expires_at),
        INDEX idx_status (status),
        INDEX idx_tool (tool_name),
        INDEX idx_ip (ip_address)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");
} catch (PDOException $e) {
    // Table likely already exists, continue
}

// Get client IP
function getClientIP()
{
    $headers = ['HTTP_CLIENT_IP', 'HTTP_X_FORWARDED_FOR', 'HTTP_X_FORWARDED', 'HTTP_FORWARDED_FOR', 'HTTP_FORWARDED', 'REMOTE_ADDR'];
    foreach ($headers as $h) {
        if (!empty($_SERVER[$h])) {
            $ip = explode(',', $_SERVER[$h])[0];
            return trim($ip);
        }
    }
    return '127.0.0.1';
}

// Handle cron mode (command-line execution)
if (php_sapi_name() === 'cli') {
    $result = performCleanup($pdo);
    echo "Cleanup completed: {$result['deleted_count']} files deleted, {$result['cleaned_size']} bytes freed.\n";
    exit;
}

// Get request action
$action = $_GET['action'] ?? $_POST['action'] ?? '';
$input = json_decode(file_get_contents('php://input'), true);
if ($input) {
    $action = $action ?: ($input['action'] ?? '');
}

// Auto-trigger cleanup on every API call (lightweight check)
triggerAutoCleanup($pdo);

switch ($action) {
    case 'track_file':
        handleTrackFile($pdo, $input);
        break;
    case 'mark_downloaded':
        handleMarkDownloaded($pdo, $input);
        break;
    case 'cleanup':
        handleCleanup($pdo);
        break;
    case 'get_file_history':
        handleGetFileHistory($pdo, $input);
        break;
    case 'get_pending_files':
        handleGetPendingFiles($pdo, $input);
        break;
    default:
        echo json_encode(['success' => false, 'message' => 'Invalid action']);
        break;
}

// ─── Track File Upload/Process ────────────────────────────
function handleTrackFile($pdo, $input)
{
    $toolName = trim($input['tool'] ?? '');
    $originalFilename = trim($input['original_filename'] ?? '');
    $fileSize = (int) ($input['file_size'] ?? 0);
    $outputFilename = trim($input['output_filename'] ?? '');
    $outputSize = (int) ($input['output_size'] ?? 0);
    $userId = isset($input['user_id']) ? (int) $input['user_id'] : null;
    $ip = getClientIP();

    if (empty($toolName) || empty($originalFilename)) {
        echo json_encode(['success' => false, 'message' => 'กรุณาระบุข้อมูลให้ครบ']);
        return;
    }

    // Check if file was saved to server (uploads directory)
    $storedFilename = trim($input['stored_filename'] ?? '');
    $filePath = trim($input['file_path'] ?? '');
    $outputPath = trim($input['output_path'] ?? '');

    $stmt = $pdo->prepare("INSERT INTO temp_files 
        (user_id, ip_address, tool_name, original_filename, stored_filename, file_size, file_path, output_filename, output_path, output_size, status) 
        VALUES (:uid, :ip, :tool, :orig, :stored, :fsize, :fpath, :outname, :outpath, :outsize, 'uploaded')");
    $stmt->execute([
        ':uid' => $userId,
        ':ip' => $ip,
        ':tool' => $toolName,
        ':orig' => $originalFilename,
        ':stored' => $storedFilename ?: null,
        ':fsize' => $fileSize,
        ':fpath' => $filePath ?: null,
        ':outname' => $outputFilename ?: null,
        ':outpath' => $outputPath ?: null,
        ':outsize' => $outputSize,
    ]);

    $fileId = (int) $pdo->lastInsertId();

    // Enforce 150-item limit per user/IP
    if ($userId) {
        $stmt = $pdo->prepare("SELECT COUNT(*) FROM temp_files WHERE user_id = :uid");
        $stmt->execute([':uid' => $userId]);
        $count = $stmt->fetchColumn();
        if ($count > 150) {
            $limit = $count - 150;
            $delParams = [':uid' => $userId, ':lim' => (int)$limit];
            // Sort by ID ASC (oldest) to delete
            $delSql = "DELETE FROM temp_files WHERE user_id = :uid ORDER BY id ASC LIMIT :lim";
            // Check if DB supports LIMIT in DELETE (MySQL does)
            $pdo->setAttribute(PDO::ATTR_EMULATE_PREPARES, false); // ensure LIMIT works
            $delStmt = $pdo->prepare($delSql);
            $delStmt->bindValue(':uid', $userId, PDO::PARAM_INT); // re-bind
            $delStmt->bindValue(':lim', $limit, PDO::PARAM_INT);
            $delStmt->execute();
        }
    } else {
        $stmt = $pdo->prepare("SELECT COUNT(*) FROM temp_files WHERE ip_address = :ip");
        $stmt->execute([':ip' => $ip]);
        $count = $stmt->fetchColumn();
        if ($count > 150) {
            $limit = $count - 150;
            $delSql = "DELETE FROM temp_files WHERE ip_address = :ip ORDER BY id ASC LIMIT :lim";
            $pdo->setAttribute(PDO::ATTR_EMULATE_PREPARES, false);
            $delStmt = $pdo->prepare($delSql);
            $delStmt->bindValue(':ip', $ip, PDO::PARAM_STR);
            $delStmt->bindValue(':lim', $limit, PDO::PARAM_INT);
            $delStmt->execute();
        }
    }

    echo json_encode([
        'success' => true,
        'message' => 'บันทึกข้อมูลไฟล์แล้ว',
        'file_id' => $fileId,
    ]);
}

// ─── Mark File as Downloaded (start 24h countdown) ────────
function handleMarkDownloaded($pdo, $input)
{
    $fileId = isset($input['file_id']) ? (int) $input['file_id'] : 0;
    $toolName = trim($input['tool'] ?? '');
    $ip = getClientIP();

    if ($fileId > 0) {
        // Update specific file record
        $stmt = $pdo->prepare("UPDATE temp_files 
            SET status = 'downloaded', 
                downloaded_at = NOW(), 
                expires_at = DATE_ADD(NOW(), INTERVAL 1 DAY) 
            WHERE id = :id");
        $stmt->execute([':id' => $fileId]);
    } elseif (!empty($toolName)) {
        // Update the latest undownloaded file for this IP + tool
        $stmt = $pdo->prepare("UPDATE temp_files 
            SET status = 'downloaded', 
                downloaded_at = NOW(), 
                expires_at = DATE_ADD(NOW(), INTERVAL 1 DAY) 
            WHERE ip_address = :ip 
              AND tool_name = :tool 
              AND status IN ('uploaded', 'processing') 
            ORDER BY uploaded_at DESC 
            LIMIT 1");
        $stmt->execute([':ip' => $ip, ':tool' => $toolName]);
    } else {
        echo json_encode(['success' => false, 'message' => 'กรุณาระบุ file_id หรือ tool']);
        return;
    }

    echo json_encode([
        'success' => true,
        'message' => 'บันทึกการดาวน์โหลดแล้ว ไฟล์จะถูกลบอัตโนมัติใน 24 ชั่วโมง',
        'expires_in' => '24 ชั่วโมง',
    ]);
}

// ─── Cleanup Expired Files ────────────────────────────────
function handleCleanup($pdo)
{
    $result = performCleanup($pdo);

    echo json_encode([
        'success' => true,
        'message' => "ลบไฟล์หมดอายุแล้ว {$result['deleted_count']} รายการ",
        'deleted_count' => $result['deleted_count'],
        'cleaned_size' => $result['cleaned_size'],
        'cleaned_size_formatted' => formatFileSize($result['cleaned_size']),
        'errors' => $result['errors'],
    ]);
}

// ─── Get File Activity History ────────────────────────────
function handleGetFileHistory($pdo, $input)
{
    $ip = getClientIP();
    $userId = isset($input['user_id']) ? (int) $input['user_id'] : null;
    $limit = min((int) ($input['limit'] ?? 50), 100);
    $tool = isset($input['tool']) ? trim($input['tool']) : '';

    $sql = "SELECT id, tool_name, original_filename, file_size, output_filename, output_size, status, uploaded_at, downloaded_at, expires_at, deleted_at, file_path, output_path 
            FROM temp_files WHERE ";
    
    $params = [];
    if ($userId) {
        $sql .= "user_id = :uid";
        $params[':uid'] = $userId;
    } else {
        $sql .= "ip_address = :ip";
        $params[':ip'] = $ip;
    }

    if (!empty($tool)) {
        $sql .= " AND tool_name = :tool";
        $params[':tool'] = $tool;
    }

    $sql .= " ORDER BY uploaded_at DESC LIMIT :lim";
    
    // Prepare and Bind
    // Need to handle binding manually because limit needs PARAM_INT
    $stmt = $pdo->prepare($sql);
    foreach ($params as $key => $val) {
        $stmt->bindValue($key, $val, is_int($val) ? PDO::PARAM_INT : PDO::PARAM_STR);
    }
    $stmt->bindValue(':lim', $limit, PDO::PARAM_INT);
    
    $stmt->execute();
    $files = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        'success' => true,
        'files' => $files,
        'total' => count($files),
    ]);
}

// ─── Get Pending Files (uploaded but not yet expired) ─────
function handleGetPendingFiles($pdo, $input)
{
    $ip = getClientIP();

    $stmt = $pdo->prepare("SELECT id, tool_name, original_filename, file_size, status, uploaded_at, downloaded_at, expires_at,
        TIMESTAMPDIFF(SECOND, NOW(), expires_at) as seconds_remaining
        FROM temp_files 
        WHERE ip_address = :ip AND status IN ('uploaded', 'downloaded') AND (expires_at IS NULL OR expires_at > NOW())
        ORDER BY uploaded_at DESC");
    $stmt->execute([':ip' => $ip]);
    $files = $stmt->fetchAll();

    echo json_encode([
        'success' => true,
        'files' => $files,
    ]);
}

// ─── Core Cleanup Function ────────────────────────────────
function performCleanup($pdo)
{
    $deletedCount = 0;
    $cleanedSize = 0;
    $errors = [];
    $uploadsDir = dirname(__DIR__) . '/uploads/';

    // 1. Find all expired files (status = 'downloaded' AND expires_at < NOW())
    $stmt = $pdo->prepare("SELECT * FROM temp_files 
        WHERE status = 'downloaded' AND expires_at IS NOT NULL AND expires_at <= NOW()");
    $stmt->execute();
    $expiredFiles = $stmt->fetchAll();

    foreach ($expiredFiles as $file) {
        $fileDeleted = true;

        // Delete stored input file from filesystem
        if (!empty($file['file_path'])) {
            $fullPath = $uploadsDir . basename($file['file_path']);
            if (file_exists($fullPath)) {
                if (!unlink($fullPath)) {
                    $errors[] = "ไม่สามารถลบไฟล์: {$file['file_path']}";
                    $fileDeleted = false;
                } else {
                    $cleanedSize += $file['file_size'];
                }
            }
        }

        // Delete stored output file from filesystem
        if (!empty($file['output_path'])) {
            $fullPath = $uploadsDir . basename($file['output_path']);
            if (file_exists($fullPath)) {
                if (!unlink($fullPath)) {
                    $errors[] = "ไม่สามารถลบไฟล์: {$file['output_path']}";
                    $fileDeleted = false;
                } else {
                    $cleanedSize += $file['output_size'];
                }
            }
        }

        // Update database record status (keep for history)
        if ($fileDeleted) {
            $update = $pdo->prepare("UPDATE temp_files SET status = 'deleted', deleted_at = NOW() WHERE id = :id");
            $update->execute([':id' => $file['id']]);
            $deletedCount++;
        }
    }

    // 2. Also cleanup orphaned files in uploads/ that are older than 24 hours
    //    (files not tracked in the database)
    if (is_dir($uploadsDir)) {
        $cutoffTime = time() - (24 * 60 * 60); // 24 hours ago
        $dirIterator = new DirectoryIterator($uploadsDir);
        foreach ($dirIterator as $fileInfo) {
            if ($fileInfo->isDot() || $fileInfo->isDir())
                continue;
            $filename = $fileInfo->getFilename();

            // Skip system files
            if (in_array($filename, ['.htaccess', '.gitkeep', 'index.html']))
                continue;

            // Check if file is older than 24 hours
            if ($fileInfo->getMTime() < $cutoffTime) {
                // Check if this file is tracked in the database
                $checkStmt = $pdo->prepare("SELECT id FROM temp_files 
                    WHERE (stored_filename = :fname OR file_path LIKE :fpath) 
                    AND status NOT IN ('expired', 'deleted')");
                $checkStmt->execute([
                    ':fname' => $filename,
                    ':fpath' => '%' . $filename,
                ]);

                if (!$checkStmt->fetch()) {
                    // Orphaned file — delete it
                    $fileSize = $fileInfo->getSize();
                    if (unlink($fileInfo->getPathname())) {
                        $cleanedSize += $fileSize;
                        $deletedCount++;
                    }
                }
            }
        }
    }

    // 3. Mark old 'uploaded' files that were never downloaded as expired (after 24h)
    $stmt = $pdo->prepare("UPDATE temp_files 
        SET status = 'expired', deleted_at = NOW() 
        WHERE status = 'uploaded' 
        AND uploaded_at < DATE_SUB(NOW(), INTERVAL 1 DAY)");
    $stmt->execute();

    return [
        'deleted_count' => $deletedCount,
        'cleaned_size' => $cleanedSize,
        'errors' => $errors,
    ];
}

// ─── Auto-trigger cleanup (runs at most once per hour) ────
function triggerAutoCleanup($pdo)
{
    $lastCleanup = 0;
    $flagFile = dirname(__DIR__) . '/uploads/.last_cleanup';

    if (file_exists($flagFile)) {
        $lastCleanup = (int) file_get_contents($flagFile);
    }

    // Only run cleanup once per hour
    if (time() - $lastCleanup > 3600) {
        performCleanup($pdo);
        @file_put_contents($flagFile, time());
    }
}

// ─── Helper: Format file size ─────────────────────────────
function formatFileSize($bytes)
{
    if ($bytes == 0)
        return '0 B';
    $units = ['B', 'KB', 'MB', 'GB'];
    $i = floor(log($bytes, 1024));
    return round($bytes / pow(1024, $i), 2) . ' ' . $units[$i];
}
