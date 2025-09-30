<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header('Content-Type: application/json');

include 'db_config.php';

// Enable error reporting for debugging
error_reporting(E_ALL);
ini_set('display_errors', 1);

// Read JSON input
$input = json_decode(file_get_contents("php://input"), true);

if (!isset($input['user_id'])) {
    echo json_encode(['status' => 'error', 'message' => 'User ID not provided']);
    exit();
}

$userId = intval($input['user_id']);

// First check if user exists
$checkSql = "SELECT id FROM users WHERE id = ?";
$checkStmt = $conn->prepare($checkSql);
$checkStmt->bind_param("i", $userId);
$checkStmt->execute();
$checkStmt->store_result();

if ($checkStmt->num_rows == 0) {
    echo json_encode(['status' => 'error', 'message' => 'User not found']);
    exit();
}
$checkStmt->close();

// Update user to be archived
$sql = "UPDATE users SET is_archived = 1, archived_at = NOW() WHERE id = ?";
$stmt = $conn->prepare($sql);
$stmt->bind_param("i", $userId);

if ($stmt->execute()) {
    $affectedRows = $stmt->affected_rows;
    
    if ($affectedRows > 0) {
        echo json_encode([
            'status' => 'success', 
            'message' => 'User archived successfully',
            'affected_rows' => $affectedRows
        ]);
    } else {
        echo json_encode([
            'status' => 'error', 
            'message' => 'No changes made - user might already be archived'
        ]);
    }
} else {
    echo json_encode([
        'status' => 'error', 
        'message' => 'Failed to archive user: ' . $conn->error
    ]);
}

$stmt->close();
$conn->close();
?>