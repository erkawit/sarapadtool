<?php
/**
 * SarapadTool - Authentication API
 * Supports: email/username login, registration, Google login, usage tracking,
 *           profile update, change password
 */

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

if (function_exists('session_status') && session_status() === PHP_SESSION_NONE) {
    session_start();
}

require_once __DIR__ . '/db_config.php';


function getClientIP()
{
    $headers = ['HTTP_CLIENT_IP', 'HTTP_X_FORWARDED_FOR', 'HTTP_X_FORWARDED', 'HTTP_FORWARDED_FOR', 'HTTP_FORWARDED', 'REMOTE_ADDR'];
    foreach ($headers as $h) {
        if (!empty($_SERVER[$h]))
            return trim(explode(',', $_SERVER[$h])[0]);
    }
    return '127.0.0.1';
}

$action = $_GET['action'] ?? $_POST['action'] ?? '';
$input = json_decode(file_get_contents('php://input'), true);
if ($input) {
    $action = $action ?: ($input['action'] ?? '');
}

switch ($action) {
    case 'login':
        handleLogin($pdo, $input);
        break;
    case 'register':
        handleRegister($pdo, $input);
        break;
    case 'google_login':
        handleGoogleLogin($pdo, $input);
        break;
    case 'track_usage':
        handleTrackUsage($pdo, $input);
        break;
    case 'check_usage':
        handleCheckUsage($pdo, $input);
        break;
    case 'update_profile':
        handleUpdateProfile($pdo, $input);
        break;
    case 'change_password':
        handleChangePassword($pdo, $input);
        break;
    case 'get_profile':
        handleGetProfile($pdo);
        break;
    default:
        echo json_encode(['success' => false, 'message' => 'Invalid action']);
        break;
}

// ─── Login Handler ────────────────────────────────────────────
function handleLogin($pdo, $input)
{
    $identifier = trim($input['email'] ?? '');
    $password = $input['password'] ?? '';
    $ip = getClientIP();
    $ua = $_SERVER['HTTP_USER_AGENT'] ?? 'unknown';

    if (empty($identifier) || empty($password)) {
        echo json_encode(['success' => false, 'message' => 'กรุณากรอกข้อมูลให้ครบ']);
        return;
    }

    // Find by email OR username (case-insensitive)
    $stmt = $pdo->prepare("SELECT * FROM users WHERE email = :id OR username = :id2 LIMIT 1");
    $stmt->execute([':id' => $identifier, ':id2' => $identifier]);
    $user = $stmt->fetch();

    // Try lowercase
    if (!$user) {
        $stmt->execute([':id' => strtolower($identifier), ':id2' => strtolower($identifier)]);
        $user = $stmt->fetch();
    }

    if (!$user) {
        logLoginHistory($pdo, null, $identifier, $ip, $ua, 'email', 'failed');
        echo json_encode(['success' => false, 'message' => 'ไม่พบบัญชีผู้ใช้นี้ในระบบ']);
        return;
    }

    if (!password_verify($password, $user['password_hash'])) {
        logLoginHistory($pdo, $user['id'], $identifier, $ip, $ua, 'email', 'failed');
        echo json_encode(['success' => false, 'message' => 'รหัสผ่านไม่ถูกต้อง']);
        return;
    }

    $pdo->prepare("UPDATE users SET updated_at = NOW() WHERE id = :id")->execute([':id' => $user['id']]);
    logLoginHistory($pdo, $user['id'], $identifier, $ip, $ua, 'email', 'success');

    $_SESSION['user_id'] = $user['id'];
    $_SESSION['role'] = $user['role'];
    unset($user['password_hash']);

    echo json_encode([
        'success' => true,
        'message' => 'เข้าสู่ระบบสำเร็จ',
        'user' => [
            'id' => (int) $user['id'],
            'email' => $user['email'],
            'username' => $user['username'] ?? null,
            'full_name' => $user['full_name'],
            'avatar' => $user['avatar'] ?? null,
            'role' => $user['role'],
            'provider' => $user['provider'] ?? 'email',
            'storage_used' => (int) $user['storage_used'],
            'max_storage' => (int) $user['max_storage'],
            'can_use_ytdl' => (bool) ($user['can_use_ytdl'] ?? false),
            'created_at' => $user['created_at'],
        ]
    ]);
}

// ─── Register Handler ─────────────────────────────────────────
function handleRegister($pdo, $input)
{
    $name = trim($input['name'] ?? '');
    $email = trim(strtolower($input['email'] ?? ''));
    $username = trim(strtolower($input['username'] ?? ''));
    $password = $input['password'] ?? '';
    $ip = getClientIP();
    $ua = $_SERVER['HTTP_USER_AGENT'] ?? 'unknown';

    if (empty($name) || empty($email) || empty($password)) {
        echo json_encode(['success' => false, 'message' => 'กรุณากรอกข้อมูลให้ครบ']);
        return;
    }
    if (strlen($password) < 6) {
        echo json_encode(['success' => false, 'message' => 'รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร']);
        return;
    }
    if (!empty($username) && !preg_match('/^[a-z0-9_]{3,30}$/', $username)) {
        echo json_encode(['success' => false, 'message' => 'Username ใช้ได้เฉพาะ a-z, 0-9, _ และ 3-30 ตัวอักษร']);
        return;
    }

    // Check email duplicate
    $stmt = $pdo->prepare("SELECT id FROM users WHERE email = :email LIMIT 1");
    $stmt->execute([':email' => $email]);
    if ($stmt->fetch()) {
        echo json_encode(['success' => false, 'message' => 'อีเมลนี้ถูกใช้งานแล้ว']);
        return;
    }

    // Check username duplicate
    if (!empty($username)) {
        $stmt = $pdo->prepare("SELECT id FROM users WHERE username = :u LIMIT 1");
        $stmt->execute([':u' => $username]);
        if ($stmt->fetch()) {
            echo json_encode(['success' => false, 'message' => 'Username นี้ถูกใช้งานแล้ว']);
            return;
        }
    }

    $hash = password_hash($password, PASSWORD_BCRYPT, ['cost' => 12]);
    $stmt = $pdo->prepare("INSERT INTO users (email, username, password_hash, full_name, role, max_storage, provider) VALUES (:email, :username, :hash, :name, 'user', 1073741824, 'email')");
    $stmt->execute([
        ':email' => $email,
        ':username' => $username ?: null,
        ':hash' => $hash,
        ':name' => $name,
    ]);
    $userId = (int) $pdo->lastInsertId();
    logLoginHistory($pdo, $userId, $email, $ip, $ua, 'email', 'success');

    echo json_encode(['success' => true, 'message' => 'สมัครสมาชิกสำเร็จ!', 'user_id' => $userId]);
}

// ─── Google Login Handler ─────────────────────────────────────
function handleGoogleLogin($pdo, $input)
{
    $googleEmail = trim(strtolower($input['email'] ?? ''));
    $googleName = trim($input['name'] ?? '');
    $googleId = trim($input['google_id'] ?? '');
    $avatar = trim($input['avatar'] ?? '');
    $ip = getClientIP();
    $ua = $_SERVER['HTTP_USER_AGENT'] ?? 'unknown';

    if (empty($googleEmail) || empty($googleId)) {
        echo json_encode(['success' => false, 'message' => 'ข้อมูล Google ไม่ครบถ้วน']);
        return;
    }

    $stmt = $pdo->prepare("SELECT * FROM users WHERE email = :email LIMIT 1");
    $stmt->execute([':email' => $googleEmail]);
    $user = $stmt->fetch();

    if ($user) {
        $pdo->prepare("UPDATE users SET social_id = :gid, avatar = :avatar, provider = CASE WHEN provider = 'email' THEN 'email,google' ELSE provider END, updated_at = NOW() WHERE id = :id")
            ->execute([':gid' => $googleId, ':avatar' => $avatar ?: $user['avatar'], ':id' => $user['id']]);
        $stmt = $pdo->prepare("SELECT * FROM users WHERE id = :id");
        $stmt->execute([':id' => $user['id']]);
        $user = $stmt->fetch();
    } else {
        $pdo->prepare("INSERT INTO users (email, full_name, avatar, role, max_storage, provider, social_id) VALUES (:email, :name, :avatar, 'user', 1073741824, 'google', :gid)")
            ->execute([':email' => $googleEmail, ':name' => $googleName ?: $googleEmail, ':avatar' => $avatar, ':gid' => $googleId]);
        $userId = $pdo->lastInsertId();
        $stmt = $pdo->prepare("SELECT * FROM users WHERE id = :id");
        $stmt->execute([':id' => $userId]);
        $user = $stmt->fetch();
    }

    logLoginHistory($pdo, $user['id'], $googleEmail, $ip, $ua, 'google', 'success');
    unset($user['password_hash']);
    $_SESSION['user_id'] = $user['id'];
    $_SESSION['role'] = $user['role'];

    echo json_encode([
        'success' => true,
        'message' => 'เข้าสู่ระบบด้วย Google สำเร็จ',
        'user' => [
            'id' => (int) $user['id'],
            'email' => $user['email'],
            'username' => $user['username'] ?? null,
            'full_name' => $user['full_name'],
            'avatar' => $user['avatar'] ?? null,
            'role' => $user['role'],
            'provider' => $user['provider'] ?? 'google',
            'storage_used' => (int) $user['storage_used'],
            'max_storage' => (int) $user['max_storage'],
            'can_use_ytdl' => (bool) ($user['can_use_ytdl'] ?? false),
            'created_at' => $user['created_at'],
        ]
    ]);
}

// ─── Update Profile ───────────────────────────────────────────
function handleUpdateProfile($pdo, $input)
{
    $userId = (int) ($input['user_id'] ?? 0);
    $fullName = trim($input['full_name'] ?? '');
    $username = trim(strtolower($input['username'] ?? ''));
    $email = trim(strtolower($input['email'] ?? ''));

    if (!$userId || empty($fullName) || empty($email)) {
        echo json_encode(['success' => false, 'message' => 'กรุณากรอกข้อมูลให้ครบ']);
        return;
    }
    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        echo json_encode(['success' => false, 'message' => 'รูปแบบอีเมลไม่ถูกต้อง']);
        return;
    }
    if (!empty($username) && !preg_match('/^[a-z0-9_]{3,30}$/', $username)) {
        echo json_encode(['success' => false, 'message' => 'Username ใช้ได้เฉพาะ a-z, 0-9, _ และ 3-30 ตัวอักษร']);
        return;
    }

    // Check email duplicate (exclude self)
    $stmt = $pdo->prepare("SELECT id FROM users WHERE email = :email AND id != :id LIMIT 1");
    $stmt->execute([':email' => $email, ':id' => $userId]);
    if ($stmt->fetch()) {
        echo json_encode(['success' => false, 'message' => 'อีเมลนี้ถูกใช้งานแล้ว']);
        return;
    }

    // Check username duplicate (exclude self)
    if (!empty($username)) {
        $stmt = $pdo->prepare("SELECT id FROM users WHERE username = :u AND id != :id LIMIT 1");
        $stmt->execute([':u' => $username, ':id' => $userId]);
        if ($stmt->fetch()) {
            echo json_encode(['success' => false, 'message' => 'Username นี้ถูกใช้งานแล้ว']);
            return;
        }
    }

    $stmt = $pdo->prepare("UPDATE users SET full_name = :name, email = :email, username = :username, updated_at = NOW() WHERE id = :id");
    $stmt->execute([':name' => $fullName, ':email' => $email, ':username' => $username ?: null, ':id' => $userId]);

    // Return updated user
    $stmt = $pdo->prepare("SELECT id, email, username, full_name, avatar, role, provider, storage_used, max_storage, can_use_ytdl, created_at FROM users WHERE id = :id");
    $stmt->execute([':id' => $userId]);
    $user = $stmt->fetch();

    echo json_encode(['success' => true, 'message' => 'อัปเดตข้อมูลสำเร็จ', 'user' => $user]);
}

// ─── Change Password ──────────────────────────────────────────
function handleChangePassword($pdo, $input)
{
    $userId = (int) ($input['user_id'] ?? 0);
    $oldPassword = $input['old_password'] ?? '';
    $newPassword = $input['new_password'] ?? '';

    if (!$userId || empty($oldPassword) || empty($newPassword)) {
        echo json_encode(['success' => false, 'message' => 'กรุณากรอกข้อมูลให้ครบ']);
        return;
    }
    if (strlen($newPassword) < 6) {
        echo json_encode(['success' => false, 'message' => 'รหัสผ่านใหม่ต้องมีอย่างน้อย 6 ตัวอักษร']);
        return;
    }

    $stmt = $pdo->prepare("SELECT password_hash FROM users WHERE id = :id LIMIT 1");
    $stmt->execute([':id' => $userId]);
    $user = $stmt->fetch();

    if (!$user) {
        echo json_encode(['success' => false, 'message' => 'ไม่พบผู้ใช้']);
        return;
    }
    if (!password_verify($oldPassword, $user['password_hash'])) {
        echo json_encode(['success' => false, 'message' => 'รหัสผ่านเดิมไม่ถูกต้อง']);
        return;
    }

    $newHash = password_hash($newPassword, PASSWORD_BCRYPT, ['cost' => 12]);
    $pdo->prepare("UPDATE users SET password_hash = :hash, updated_at = NOW() WHERE id = :id")
        ->execute([':hash' => $newHash, ':id' => $userId]);

    echo json_encode(['success' => true, 'message' => 'เปลี่ยนรหัสผ่านสำเร็จ']);
}

// ─── Track Usage ──────────────────────────────────────────────
function handleTrackUsage($pdo, $input)
{
    $toolName = trim($input['tool'] ?? '');
    $userId = isset($input['user_id']) ? (int) $input['user_id'] : null;
    $ip = getClientIP();
    if (empty($toolName)) {
        echo json_encode(['success' => false, 'message' => 'กรุณาระบุชื่อเครื่องมือ']);
        return;
    }
    try {
        $stmt = $pdo->prepare("INSERT INTO usage_tracking (ip_address, user_id, tool_name) VALUES (:ip, :uid, :tool)");
        $stmt->execute([':ip' => $ip, ':uid' => $userId, ':tool' => $toolName]);
        echo json_encode(['success' => true, 'message' => 'บันทึกการใช้งานแล้ว']);
    } catch (PDOException $e) {
        // Silently fail on duplicate or schema issues
        echo json_encode(['success' => false, 'message' => 'Error tracking usage: ' . $e->getMessage()]);
    }
}

// ─── Check Usage ──────────────────────────────────────────────
function handleCheckUsage($pdo, $input)
{
    $toolName = trim($input['tool'] ?? '');
    $ip = getClientIP();
    if (empty($toolName)) {
        echo json_encode(['success' => false, 'message' => 'กรุณาระบุชื่อเครื่องมือ']);
        return;
    }
    $stmt = $pdo->prepare("SELECT COUNT(*) as total FROM usage_tracking WHERE ip_address = :ip AND tool_name = :tool");
    $stmt->execute([':ip' => $ip, ':tool' => $toolName]);
    $result = $stmt->fetch();
    echo json_encode(['success' => true, 'count' => (int) ($result['total'] ?? 0), 'limit' => 10, 'ip' => $ip]);
}

// ─── Log Login History ────────────────────────────────────────
function logLoginHistory($pdo, $userId, $email, $ip, $ua, $method, $status)
{
    try {
        $pdo->prepare("INSERT INTO login_history (user_id, email, ip_address, user_agent, login_method, status) VALUES (:uid, :email, :ip, :ua, :method, :status)")
            ->execute([':uid' => $userId, ':email' => $email, ':ip' => $ip, ':ua' => substr($ua, 0, 500), ':method' => $method, ':status' => $status]);
    } catch (PDOException $e) { /* silent */
    }
}

// ─── Get Profile ──────────────────────────────────────────────
function handleGetProfile($pdo)
{
    if (!isset($_SESSION['user_id'])) {
        echo json_encode(['success' => false, 'message' => 'Not logged in']);
        return;
    }
    $id = $_SESSION['user_id'];
    $stmt = $pdo->prepare("SELECT id, email, username, full_name, avatar, role, provider, storage_used, max_storage, can_use_ytdl, created_at FROM users WHERE id = :id");
    $stmt->execute([':id' => $id]);
    $user = $stmt->fetch();

    if ($user) {
        echo json_encode([
            'success' => true,
            'user' => [
                'id' => (int) $user['id'],
                'email' => $user['email'],
                'username' => $user['username'] ?? null,
                'full_name' => $user['full_name'],
                'avatar' => $user['avatar'] ?? null,
                'role' => $user['role'],
                'provider' => $user['provider'] ?? 'email',
                'storage_used' => (int) $user['storage_used'],
                'max_storage' => (int) $user['max_storage'],
                'can_use_ytdl' => (bool) ($user['can_use_ytdl'] ?? 0),
                'created_at' => $user['created_at'],
            ]
        ]);
    } else {
        echo json_encode(['success' => false, 'message' => 'User not found']);
    }
}
