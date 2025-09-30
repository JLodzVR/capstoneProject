<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=UTF-8");

$dbHost = 'localhost';
$dbUser = 'root';
$dbPass = '';
$dbName = 'admin';

$conn = new mysqli($dbHost, $dbUser, $dbPass, $dbName);
if ($conn->connect_error) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Database connection failed']);
    exit();
}

if (!isset($_GET['announcement_id'])) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'Missing announcement_id']);
    exit();
}

$announcementId = intval($_GET['announcement_id']);

// Exclude president from attendance results
$sql = "
    SELECT 
        a.user_id, 
        CONCAT(u.first_name, ' ', u.middle_name, ' ', u.last_name) AS name,
        a.status 
    FROM attendance a
    JOIN users u ON a.user_id = u.id
    WHERE a.announcement_id = ?
      AND LOWER(u.role) != 'president'
";
$stmt = $conn->prepare($sql);
$stmt->bind_param("i", $announcementId);
$stmt->execute();
$result = $stmt->get_result();

$attendance = [];
while ($row = $result->fetch_assoc()) {
    $attendance[] = [
        'user_id' => $row['user_id'],
        'name' => trim($row['name']),
        'status' => $row['status']
    ];
}

echo json_encode([
    'success' => true,
    'announcement_id' => $announcementId,
    'attendance' => $attendance
]);

$stmt->close();
$conn->close();
?>
