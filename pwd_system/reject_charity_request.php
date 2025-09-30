<?php

header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');

$host = "localhost";
$db_name = "admin";
$username = "root";
$password = "";

$conn = new mysqli($host, $username, $password, $db_name);
if ($conn->connect_error) {
    echo json_encode(["status" => "error", "message" => "Database connection failed"]);
    exit();
}

// Get request ID and president ID from POST
$request_id = isset($_POST['request_id']) ? intval($_POST['request_id']) : null;
$president_id = isset($_POST['president_id']) ? intval($_POST['president_id']) : null;

if (empty($request_id) || empty($president_id)) {
    echo json_encode(["status" => "error", "message" => "Missing request_id or president_id"]);
    exit();
}

// Get president's name
$stmt = $conn->prepare("SELECT first_name, middle_name, last_name FROM users WHERE id = ? AND role = 'president' LIMIT 1");
$stmt->bind_param("i", $president_id);
$stmt->execute();
$result = $stmt->get_result();
if ($result->num_rows > 0) {
    $pres = $result->fetch_assoc();
    $president_name = trim($pres['first_name'] . ' ' . $pres['middle_name'] . ' ' . $pres['last_name']);
} else {
    $president_name = "Unknown";
}
$stmt->close();

// Update request status to rejected and add status_detail
$stmt = $conn->prepare("UPDATE charity_requests SET status = 'rejected', status_detail = ? , rejected_by_president = ?, updated_at = NOW() WHERE id = ?");
$status_detail = "Rejected by President: $president_name";
$stmt->bind_param("sii", $status_detail, $president_id, $request_id);

if ($stmt->execute()) {
    echo json_encode(["status" => "success", "message" => "Request rejected successfully"]);
} else {
    echo json_encode(["status" => "error", "message" => "Failed to reject request"]);
}

$stmt->close();
$conn->close();