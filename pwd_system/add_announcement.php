<?php
error_reporting(E_ALL);
ini_set('display_errors', 1);

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Content-Type: application/json");

include 'db_config.php';

// Required fields
$requiredFields = ['title', 'place', 'start_time', 'end_time', 'event_date', 'barangay_name'];
foreach ($requiredFields as $field) {
    if (!isset($_POST[$field]) || empty($_POST[$field])) {
        echo json_encode(['status' => 'error', 'message' => "Missing field: $field"]);
        exit();
    }
}

$title = $_POST['title'];
$place = $_POST['place'];
$start_time = $_POST['start_time'];
$end_time = $_POST['end_time'];
$event_date = $_POST['event_date'];
$barangay_name = $_POST['barangay_name']; // ✅ Galing sa Flutter app na Hive session

$posted_on = date('Y-m-d H:i:s');

$sql = "INSERT INTO announcement (title, place, start_time, end_time, event_date, posted_on, barangay_name)
        VALUES (?, ?, ?, ?, ?, ?, ?)";
$stmt = $conn->prepare($sql);
$stmt->bind_param("sssssss", $title, $place, $start_time, $end_time, $event_date, $posted_on, $barangay_name);

if ($stmt->execute()) {
    echo json_encode(['status' => 'success', 'message' => 'Announcement posted successfully']);
} else {
    echo json_encode(['status' => 'error', 'message' => 'Database error: ' . $stmt->error]);
}

$stmt->close();
$conn->close();
?>
