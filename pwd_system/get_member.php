<?php
error_reporting(E_ALL);
ini_set('display_errors', 1);

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Content-Type: application/json");

include 'db_config.php';

if ($conn->connect_error) {
    http_response_code(500);
    echo json_encode([
        'status' => 'error',
        'message' => 'Database connection failed',
        'details' => $conn->connect_error
    ]);
    exit();
}

// Get barangay_name from either POST or GET
$barangay_name = $_POST['barangay_name'] ?? $_GET['barangay_name'] ?? null;

if (!$barangay_name) {
    http_response_code(400);
    echo json_encode([
        'status' => 'error',
        'message' => 'Missing barangay_name in request.'
    ]);
    exit();
}

$query = "SELECT 
    id,
    email,
    role,
    last_name,
    first_name,
    middle_name,
    sex,
    birthdate,
    civil_status,
    disability_type,
    disability_cause,
    residence_address,
    contact_details,
    educational_attainment,
    employment_status,
    occupation,
    id_reference_number,
    registration_date,
    created_at
FROM users 
WHERE is_archived = 0 
  AND LOWER(barangay_name) = LOWER(?) 
  AND LOWER(role) != 'president'";

$stmt = $conn->prepare($query);

if (!$stmt) {
    http_response_code(500);
    echo json_encode([
        'status' => 'error',
        'message' => 'Statement preparation failed.',
        'details' => $conn->error
    ]);
    exit();
}

$stmt->bind_param("s", $barangay_name);

if (!$stmt->execute()) {
    http_response_code(500);
    echo json_encode([
        'status' => 'error',
        'message' => 'Statement execution failed.',
        'details' => $stmt->error
    ]);
    exit();
}

$result = $stmt->get_result();
$members = [];

while ($row = $result->fetch_assoc()) {
    $members[] = $row;
}

$stmt->close();
$conn->close();

echo json_encode([
    'status' => 'success',
    'barangay_name_used' => $barangay_name,
    'count' => count($members),
    'members' => $members
]);
?>
