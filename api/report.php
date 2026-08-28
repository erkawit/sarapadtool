<?php
require_once __DIR__ . '/db_config.php';
header('Content-Type: application/json; charset=utf-8');

// For CORS if needed
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

$action = $_REQUEST['action'] ?? '';

// Check admin
function isAdmin($pdo, $user_id)
{
    if (!$user_id)
        return false;
    $stmt = $pdo->prepare("SELECT role FROM users WHERE id = ?");
    $stmt->execute([$user_id]);
    $user = $stmt->fetch();
    return $user && $user['role'] === 'admin';
}

if ($action === 'submit_report') {
    $subject = $_POST['subject'] ?? '';
    $problem_type = $_POST['problem_type'] ?? '';
    $details = $_POST['details'] ?? '';
    $user_id = $_POST['user_id'] ?? null;

    if (empty($subject)) {
        echo json_encode(['success' => false, 'message' => 'กรุณาระบุหัวข้อปัญหา']);
        exit;
    }
    if (empty($problem_type)) {
        echo json_encode(['success' => false, 'message' => 'กรุณาระบุประเภทปัญหา']);
        exit;
    }
    if (empty($details)) {
        echo json_encode(['success' => false, 'message' => 'กรุณาระบุรายละเอียดปัญหา']);
        exit;
    }

    $image_path = null;
    if (isset($_FILES['image']) && $_FILES['image']['error'] === UPLOAD_ERR_OK) {
        $upload_dir = __DIR__ . '/uploads/bugs/';
        if (!is_dir($upload_dir)) {
            mkdir($upload_dir, 0777, true);
        }
        $filename = uniqid('bug_') . '_' . basename($_FILES['image']['name']);
        $target_file = $upload_dir . $filename;
        if (move_uploaded_file($_FILES['image']['tmp_name'], $target_file)) {
            $image_path = 'api/uploads/bugs/' . $filename;
        }
    }

    try {
        $stmt = $pdo->prepare("INSERT INTO bug_reports (user_id, subject, problem_type, details, image_path, status) VALUES (?, ?, ?, ?, ?, 'pending')");
        $stmt->execute([$user_id, $subject, $problem_type, $details, $image_path]);
        $report_id = $pdo->lastInsertId();

        // Send Email Notification
        $to = "erkawit.2099@gmail.com";
        $email_subject = "มีการแจ้งปัญหาการใช้งานใหม่ (ID: {$report_id}): {$subject}";

        $protocol = isset($_SERVER['HTTPS']) && $_SERVER['HTTPS'] === 'on' ? "https" : "http";
        $domain = $_SERVER['HTTP_HOST'];

        $request_uri = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
        $base_dir = str_replace('/api/report.php', '', $request_uri);
        $admin_url = "{$protocol}://{$domain}{$base_dir}/admin_reports.html";

        $message = "เรียนแอดมิน,\n\n";
        $message .= "พบการแจ้งปัญหาเกี่ยวกับระบบใหม่จากฟอร์มรายงานปัญหา โดยมีรายละเอียดดังนี้:\n\n";
        $message .= "- หัวข้อปัญหา: {$subject}\n";
        $message .= "- ประเภทและระบบ: {$problem_type}\n";
        $message .= "- รายละเอียด: {$details}\n\n";
        $message .= "กรุณาเปิดลิงก์ด้านล่าง (ต้องเข้าสู่ระบบแอดมินก่อน) เพื่อตรวจสอบและจัดการปัญหาดังกล่าว:\n";
        $message .= "👉 {$admin_url}\n\n";
        $message .= "จากระบบแจ้งเตือนอัตโนมัติ SarapadTool\n";

        $headers = "From: noreply@example.com\r\n";
        $headers .= "Reply-To: noreply@example.com\r\n";
        $headers .= "Content-Type: text/plain; charset=UTF-8\r\n";
        $headers .= "X-Mailer: PHP/" . phpversion();

        @mail($to, $email_subject, $message, $headers);

        echo json_encode(['success' => true, 'message' => 'ส่งข้อความสำเร็จ ขอบคุณที่แจ้งปัญหาครับ']);
    } catch (Exception $e) {
        echo json_encode(['success' => false, 'message' => 'เกิดข้อผิดพลาด: ' . $e->getMessage()]);
    }
    exit;
}

if ($action === 'get_reports') {
    // Only admin can get reports
    $user_id = $_GET['user_id'] ?? null;
    if (!isAdmin($pdo, $user_id)) {
        echo json_encode(['success' => false, 'message' => 'Unauthorized']);
        exit;
    }

    try {
        $stmt = $pdo->prepare("SELECT r.*, u.full_name, u.username FROM bug_reports r LEFT JOIN users u ON r.user_id = u.id ORDER BY r.created_at DESC");
        $stmt->execute();
        $reports = $stmt->fetchAll();
        echo json_encode(['success' => true, 'data' => $reports]);
    } catch (Exception $e) {
        echo json_encode(['success' => false, 'message' => 'เกิดข้อผิดพลาด: ' . $e->getMessage()]);
    }
    exit;
}

if ($action === 'update_status') {
    $user_id = $_POST['user_id'] ?? null;
    if (!isAdmin($pdo, $user_id)) {
        echo json_encode(['success' => false, 'message' => 'Unauthorized']);
        exit;
    }

    $report_id = $_POST['report_id'] ?? null;
    $status = $_POST['status'] ?? 'pending';

    if (!$report_id) {
        echo json_encode(['success' => false, 'message' => 'Missing report_id']);
        exit;
    }

    try {
        $stmt = $pdo->prepare("UPDATE bug_reports SET status = ? WHERE id = ?");
        $stmt->execute([$status, $report_id]);
        echo json_encode(['success' => true, 'message' => 'อัปเดตสถานะสำเร็จ']);
    } catch (Exception $e) {
        echo json_encode(['success' => false, 'message' => 'เกิดข้อผิดพลาด: ' . $e->getMessage()]);
    }
    exit;
}
