<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

// DB credentials
$host = "localhost";
$username = "root";
$password = "";
$database = "admin"; // Siguraduhing tama ang DB name

$conn = new mysqli($host, $username, $password, $database);

if ($conn->connect_error) {
    die(json_encode(["success" => false, "error" => "Connection failed."]));
}

// Fetch announcements visible to presidents
$sql = "SELECT id, title, body, location, event_date, start_time, end_time, target_audience 
        FROM announcements 
        WHERE target_audience IN ('all', 'presidents') 
        ORDER BY id DESC";

$result = $conn->query($sql);

$announcements = [];

date_default_timezone_set('Asia/Manila'); // Set timezone

while ($row = $result->fetch_assoc()) {
    $status = 'Unknown';
    $now = new DateTime();

    if (!empty($row['start_time'])) {
        $start = new DateTime($row['start_time']);
        $end = !empty($row['end_time']) ? new DateTime($row['end_time']) : null;

        if ($now < $start) {
            $status = 'Upcoming';
        } elseif ($end !== null && $now > $end) {
            $status = 'Ended';
        } else {
            $status = 'Ongoing';
        }
    }

    $row['status'] = $status;
    $announcements[] = $row;
}

echo json_encode([
    'success' => true,
    'count' => count($announcements),
    'data' => $announcements
]);

$conn->close();
?>
