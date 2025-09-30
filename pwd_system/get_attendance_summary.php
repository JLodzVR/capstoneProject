<?php
// Enable CORS and set content headers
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
    die(json_encode(["success" => false, "error" => "Connection failed."]));
}

// Query to get attendance summary per announcement
$sql = "
SELECT 
    a.id AS announcement_id,
    a.title,
    a.place,
    DATE(a.posted_on) AS date,
    (
        SELECT COUNT(*) FROM attendance WHERE announcement_id = a.id
    ) AS present_count,
    (
        SELECT COUNT(*) FROM users 
        WHERE id NOT IN (
            SELECT user_id FROM attendance WHERE announcement_id = a.id
        )
    ) AS absent_count
FROM announcement a
ORDER BY a.posted_on DESC
";

$result = $conn->query($sql);

$summary = [];

if ($result) {
    while ($row = $result->fetch_assoc()) {
        $summary[] = $row;
    }
}

// Return as JSON array
echo json_encode($summary);
$conn->close();
?>
