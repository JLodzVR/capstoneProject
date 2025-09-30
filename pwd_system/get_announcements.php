<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

// Database connection
$host = "localhost";
$username = "root";
$password = "";
$database = "admin";

$conn = new mysqli($host, $username, $password, $database);

if ($conn->connect_error) {
    echo json_encode(["success" => false, "error" => "Connection failed."]);
    exit;
}

// Get barangay_name from POST or GET
$barangay_name = $_POST['barangay_name'] ?? $_GET['barangay_name'] ?? '';

if (empty($barangay_name)) {
    echo json_encode([]);
    exit;
}

// Get announcements only for the specific barangay
$sql = "SELECT * FROM announcement WHERE barangay_name = ? ORDER BY posted_on DESC";
$stmt = $conn->prepare($sql);
$stmt->bind_param("s", $barangay_name);
$stmt->execute();
$result = $stmt->get_result();

$announcement = [];

while ($row = $result->fetch_assoc()) {
    $announcementId = $row['id'];

    // Check if attendance records exist for this announcement
    $attendanceQuery = "SELECT COUNT(*) AS total FROM attendance WHERE announcement_id = ?";
    $attStmt = $conn->prepare($attendanceQuery);
    $attStmt->bind_param("i", $announcementId);
    $attStmt->execute();
    $attendanceResult = $attStmt->get_result();
    $attendanceData = $attendanceResult->fetch_assoc();

    $row['attendance_checked'] = ($attendanceData['total'] > 0);
    $announcement[] = $row;

    $attStmt->close();
}

echo json_encode($announcement);

$stmt->close();
$conn->close();
?>
