<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header('Content-Type: application/json');

error_reporting(E_ALL);
ini_set('display_errors', 1);

require_once 'db_config.php';

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

$json = file_get_contents('php://input');
$data = json_decode($json, true);

if (!$data || !isset($data['user_id']) || !is_numeric($data['user_id'])) {
    http_response_code(400);
    echo json_encode([
        'status' => 'error',
        'code' => 'INVALID_INPUT',
        'message' => 'Valid user ID is required'
    ]);
    exit();
}

$userId = (int)$data['user_id'];

try {
    // Check if user exists and is archived
    $checkStmt = $conn->prepare("SELECT id, first_name, middle_name, last_name FROM users WHERE id = ? AND is_archived = 1");
    $checkStmt->bind_param("i", $userId);
    $checkStmt->execute();
    $result = $checkStmt->get_result();
    $user = $result->fetch_assoc();
    $checkStmt->close();

    if (!$user) {
        http_response_code(404);
        echo json_encode([
            'status' => 'error',
            'code' => 'USER_NOT_FOUND',
            'message' => 'User not found or already active'
        ]);
        exit();
    }

    // Perform unarchive
    $updateStmt = $conn->prepare("UPDATE users SET is_archived = 0, archived_at = NULL WHERE id = ?");
    $updateStmt->bind_param("i", $userId);
    $updateStmt->execute();

    if ($updateStmt->affected_rows > 0) {
        echo json_encode([
            'status' => 'success',
            'message' => 'User unarchived successfully',
            'user_id' => $userId,
            'full_name' => "{$user['last_name']}, {$user['first_name']} {$user['middle_name']}"
        ]);
    } else {
        throw new Exception("No rows affected");
    }

    $updateStmt->close();
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'status' => 'error',
        'code' => 'SERVER_ERROR',
        'message' => 'Database operation failed',
        'error' => $e->getMessage()
    ]);
} finally {
    $conn->close();
}
?>
