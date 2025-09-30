<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

include 'db_config.php';

$announcement_id = isset($_GET['announcement_id']) ? $_GET['announcement_id'] : '';

if (empty($announcement_id)) {
    echo json_encode(['error' => 'No announcement_id provided']);
    exit;
}

$announcement_id = intval($announcement_id);

// Use prepared statement with role filter
$sql = "
    SELECT 
        u.id AS user_id,
        CONCAT(u.first_name, ' ', IFNULL(u.middle_name, ''), ' ', u.last_name) AS name,
        u.disability_type,  -- <--- Idagdag ito!
        a.status,
        a.time_in,
        a.attended_at,
        u.role
    FROM attendance a
    INNER JOIN users u ON a.user_id = u.id
    WHERE a.announcement_id = ?
      AND LOWER(u.role) != 'president'
    ORDER BY u.first_name ASC
";

$stmt = $conn->prepare($sql);
$stmt->bind_param("i", $announcement_id);
$stmt->execute();
$result = $stmt->get_result();

$data = [];
while ($row = $result->fetch_assoc()) {
    $data[] = $row;
}

echo json_encode($data);
$stmt->close();
$conn->close();
