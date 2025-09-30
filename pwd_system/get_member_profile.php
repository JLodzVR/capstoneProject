<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Content-Type: application/json");

include 'db_config.php';

// Check if email is provided
if (!isset($_GET['email'])) {
    echo json_encode(['status' => 'error', 'message' => 'Missing email parameter']);
    exit();
}

$email = $_GET['email'];

// Prepare and execute the SQL query
$sql = "SELECT 
            id, last_name, first_name, middle_name, sex, birthdate,
            civil_status, disability_type, disability_cause, residence_address,
            contact_details, educational_attainment, employment_status, occupation,
            id_reference_number, registration_date, email, role,
            profile_picture
        FROM users
        WHERE email = ? AND is_archived = 0
        LIMIT 1";

$stmt = $conn->prepare($sql);
$stmt->bind_param("s", $email);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 1) {
    $user = $result->fetch_assoc();
    // Do NOT modify the profile_picture path, just return as is from the database
    echo json_encode(['status' => 'success', 'data' => $user]);
} else {
    echo json_encode(['status' => 'error', 'message' => 'User not found']);
}

$stmt->close();
$conn->close();
?>
