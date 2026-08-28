<?php
/**
 * SarapadTool - Admin User Management API
 * Actions: list, update (full edit), delete, reset_password
 */

header('Content-Type: application/json; charset=utf-8');
session_start();

require_once __DIR__ . '/db_config.php';


// Check Admin
if (!isset($_SESSION['user_id']) || !isset($_SESSION['role']) || $_SESSION['role'] !== 'admin') {
    http_response_code(403);
    echo json_encode(['success' => false, 'message' => 'Unauthorized Access']);
    exit;
}

$input = json_decode(file_get_contents('php://input'), true);
$action = $_GET['action'] ?? $input['action'] ?? '';

// ─── 1. List Users ────────────────────────────────────────────
if ($action === 'list') {
    try {
        $stmt = $pdo->query("SELECT id, full_name, username, email, role, provider, storage_used, max_storage, can_use_ytdl, ytdl_limits, created_at FROM users ORDER BY created_at DESC");
        echo json_encode(['success' => true, 'data' => $stmt->fetchAll()]);
    } catch (Exception $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
    exit;
}

// ─── 2. Update User (full edit: name, username, email, role, storage) ────
// ─── 2. Update User (Partial Supported) ──────────────────────
if ($action === 'update') {
    $id = (int) ($input['id'] ?? 0);
    if (!$id) {
        echo json_encode(['success' => false, 'message' => 'User ID required']);
        exit;
    }

    try {
        $sets = ['updated_at = NOW()'];
        $params = [':id' => $id];

        // 1. Role
        if (array_key_exists('role', $input)) {
            $role = $input['role'];
            if ($id == $_SESSION['user_id'] && $role !== 'admin') {
                echo json_encode(['success' => false, 'message' => 'Cannot demote yourself']);
                exit;
            }
            $sets[] = 'role = :role';
            $params[':role'] = $role;
        }

        // 2. Max Storage
        if (array_key_exists('max_storage', $input)) {
            $sets[] = 'max_storage = :max';
            $params[':max'] = (int) $input['max_storage'];
        }

        // 3. YTDL Permission
        if (array_key_exists('can_use_ytdl', $input)) {
            $sets[] = 'can_use_ytdl = :can';
            $params[':can'] = (int) $input['can_use_ytdl'];
        }

        // 4. Full Name
        if (array_key_exists('full_name', $input)) {
            $sets[] = 'full_name = :name';
            $params[':name'] = trim($input['full_name']);
        }

        // 5. Email
        if (array_key_exists('email', $input)) {
            $email = trim(strtolower($input['email']));
            if (!empty($email) && !filter_var($email, FILTER_VALIDATE_EMAIL)) {
                echo json_encode(['success' => false, 'message' => 'รูปแบบอีเมลไม่ถูกต้อง']);
                exit;
            }
            if (!empty($email)) {
                $stmt = $pdo->prepare("SELECT id FROM users WHERE email = :email AND id != :id LIMIT 1");
                $stmt->execute([':email' => $email, ':id' => $id]);
                if ($stmt->fetch()) {
                    echo json_encode(['success' => false, 'message' => 'อีเมลนี้ถูกใช้งานแล้ว']);
                    exit;
                }
            }
            $sets[] = 'email = :email';
            $params[':email'] = $email;
        }

        // 6. Username
        if (array_key_exists('username', $input)) {
            $username = trim(strtolower($input['username']));
            if (!empty($username)) {
                if (!preg_match('/^[a-z0-9_]{3,30}$/', $username)) {
                    echo json_encode(['success' => false, 'message' => 'Username ใช้ได้เฉพาะ a-z, 0-9, _ และ 3-30 ตัวอักษร']);
                    exit;
                }
                $stmt = $pdo->prepare("SELECT id FROM users WHERE username = :u AND id != :id LIMIT 1");
                $stmt->execute([':u' => $username, ':id' => $id]);
                if ($stmt->fetch()) {
                    echo json_encode(['success' => false, 'message' => 'Username นี้ถูกใช้งานแล้ว']);
                    exit;
                }
            }
            $sets[] = 'username = :username';
            $params[':username'] = $username ?: null;
        }

        // 7. YTDL Limits
        if (array_key_exists('ytdl_limits', $input)) {
            $limits = $input['ytdl_limits'];
            if (is_array($limits)) {
                $limits = json_encode($limits);
            }
            $sets[] = 'ytdl_limits = :ytdl_limits';
            $params[':ytdl_limits'] = $limits;
        }

        if (count($sets) === 1) {
            echo json_encode(['success' => true, 'message' => 'No changes made']);
            exit;
        }

        $sql = "UPDATE users SET " . implode(', ', $sets) . " WHERE id = :id";
        $pdo->prepare($sql)->execute($params);

        echo json_encode(['success' => true, 'message' => 'อัปเดตข้อมูลแล้ว']);
    } catch (Exception $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
    exit;
}

// ─── 3. Reset Password (admin generates random password) ──────
if ($action === 'reset_password') {
    $id = (int) ($input['id'] ?? 0);
    if (!$id) {
        echo json_encode(['success' => false, 'message' => 'User ID required']);
        exit;
    }

    try {
        // Generate random 12-char password
        $chars = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789!@#$';
        $newPass = '';
        for ($i = 0; $i < 12; $i++)
            $newPass .= $chars[random_int(0, strlen($chars) - 1)];

        $hash = password_hash($newPass, PASSWORD_BCRYPT, ['cost' => 12]);
        $pdo->prepare("UPDATE users SET password_hash = :hash, updated_at = NOW() WHERE id = :id")
            ->execute([':hash' => $hash, ':id' => $id]);

        echo json_encode(['success' => true, 'message' => 'รีเซ็ตรหัสผ่านสำเร็จ', 'new_password' => $newPass]);
    } catch (Exception $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
    exit;
}

// ─── 4. Delete User ───────────────────────────────────────────
if ($action === 'delete') {
    $id = (int) ($input['id'] ?? 0);
    if (!$id) {
        echo json_encode(['success' => false, 'message' => 'User ID required']);
        exit;
    }
    if ($id == $_SESSION['user_id']) {
        echo json_encode(['success' => false, 'message' => 'Cannot delete yourself']);
        exit;
    }

    try {
        $pdo->prepare("DELETE FROM users WHERE id = :id")->execute([':id' => $id]);
        echo json_encode(['success' => true, 'message' => 'ลบผู้ใช้เรียบร้อยแล้ว']);
    } catch (Exception $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
    exit;
}

echo json_encode(['success' => false, 'message' => 'Invalid action']);
