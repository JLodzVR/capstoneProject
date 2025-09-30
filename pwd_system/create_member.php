<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Content-Type: application/json");

include 'db_config.php';

// Required fields check
$requiredFields = ['email', 'password', 'role', 'barangay_name'];
foreach ($requiredFields as $field) {
    if (!isset($_POST[$field])) {
        echo json_encode(['status' => 'error', 'message' => "Missing required field: $field"]);
        exit();
    }
}

// Optional fields
$last_name = $_POST['last_name'] ?? null;
$first_name = $_POST['first_name'] ?? null;
$middle_name = $_POST['middle_name'] ?? null;
$sex = $_POST['sex'] ?? null;
$birthdate = $_POST['birthdate'] ?? null;
$civil_status = $_POST['civil_status'] ?? null;
$disability_type = $_POST['disability_type'] ?? null;
$disability_cause = $_POST['disability_cause'] ?? null;
$residence_address = $_POST['residence_address'] ?? null;
$contact_details = $_POST['contact_details'] ?? null;
$educational_attainment = $_POST['educational_attainment'] ?? null;
$employment_status = $_POST['employment_status'] ?? null;
$occupation = $_POST['occupation'] ?? null;
$id_reference_number = $_POST['id_reference_number'] ?? null;
$registration_date = $_POST['registration_date'] ?? null;

$email = $conn->real_escape_string($_POST['email']);
$password = password_hash($_POST['password'], PASSWORD_DEFAULT);
$role = $_POST['role'];
$barangay_name = $_POST['barangay_name']; // This should come from Flutter, autofilled

// Insert query
$sql = "INSERT INTO users (
    last_name, first_name, middle_name, sex, birthdate, civil_status,
    disability_type, disability_cause, residence_address, contact_details,
    educational_attainment, employment_status, occupation, id_reference_number,
    registration_date, email, password, role, barangay_name
) VALUES (
    ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?
)";

$stmt = $conn->prepare($sql);
$stmt->bind_param(
    'sssssssssssssssssss',
    $last_name, $first_name, $middle_name, $sex, $birthdate, $civil_status,
    $disability_type, $disability_cause, $residence_address, $contact_details,
    $educational_attainment, $employment_status, $occupation, $id_reference_number,
    $registration_date, $email, $password, $role, $barangay_name
);

if ($stmt->execute()) {
    echo json_encode(['status' => 'success', 'message' => 'Member created successfully']);
} else {
    echo json_encode(['status' => 'error', 'message' => 'Database error: ' . $stmt->error]);
}

$stmt->close();
$conn->close();
?>
