<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

include 'db_config.php';

$meeting_id = (int)$_GET['meeting_id'];

$query = "SELECT 
            u.id AS user_id,
            u.name,
            ar.status,
            ar.time_recorded
          FROM users u
          LEFT JOIN attendance_records ar ON u.id = ar.user_id AND ar.announcement_id = ?
          ORDER BY u.name";

$stmt = $conn->prepare($query);
$stmt->bind_param("i", $meeting_id);
$stmt->execute();

$result = $stmt->get_result();
$attendees = [];

while ($row = $result->fetch_assoc()) {
    $attendees[] = [
        'user_id' => (int)$row['user_id'],
        'name' => $row['name'],
        'status' => $row['status'] ?? 'absent',
        'time_recorded' => $row['time_recorded']
    ];
}

echo json_encode([
    "success" => true,
    "attendees" => $attendees
]);
?>