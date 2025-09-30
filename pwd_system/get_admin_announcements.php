<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

// DB credentials
$host = "localhost";
$username = "root";
$password = "";
$database = "admin"; // DB name

// Connect to database
$conn = new mysqli($host, $username, $password, $database);

// Check connection
if ($conn->connect_error) {
    echo json_encode([
        "success" => false,
        "error" => "Connection failed: " . $conn->connect_error
    ]);
    exit();
}

// Prepare query to fetch announcements visible to members
$sql = "SELECT id, title, body, location, place, start_time, end_time, target_audience
        FROM announcements
        WHERE target_audience IN ('all','members')
        ORDER BY id DESC";

$result = $conn->query($sql);

// Check for query error
if (!$result) {
    echo json_encode([
        "success" => false,
        "error" => "Query failed: " . $conn->error
    ]);
    $conn->close();
    exit();
}

// Fetch announcements
$announcements = [];
while ($row = $result->fetch_assoc()) {
    // Optional: convert null start_time or end_time to empty string
    $row['start_time'] = $row['start_time'] ?? '';
    $row['end_time'] = $row['end_time'] ?? '';
    $announcements[] = $row;
}

// Return JSON
echo json_encode([
    "success" => true,
    "count" => count($announcements),
    "data" => $announcements
]);

$conn->close();
?>
