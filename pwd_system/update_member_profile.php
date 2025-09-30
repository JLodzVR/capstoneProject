<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Content-Type: application/json");

include 'db_config.php';

// Check if ID is present
if (!isset($_POST['id'])) {
    echo json_encode(['status' => 'error', 'message' => 'Missing member ID']);
    exit();
}

$id = $_POST['id'];

// List of fields to update
$fields = [
    'first_name',
    'middle_name',
    'last_name',
    'birthdate',
    'sex',
    'civil_status',
    'disability_type',
    'disability_cause',
    'residence_address',
    'contact_details',
    'educational_attainment',
    'employment_status',
    'occupation',
    'id_reference_number',
    'registration_date',
    'email',
    'role'
];

// Validate all fields are present
foreach ($fields as $field) {
    if (!isset($_POST[$field])) {
        echo json_encode(['status' => 'error', 'message' => "Missing field: $field"]);
        exit();
    }
}

// Prepare query
$sql = "UPDATE users SET 
            first_name = ?, middle_name = ?, last_name = ?, birthdate = ?, sex = ?, civil_status = ?,
            disability_type = ?, disability_cause = ?, residence_address = ?, contact_details = ?,
            educational_attainment = ?, employment_status = ?, occupation = ?, id_reference_number = ?,
            registration_date = ?, email = ?, role = ?
        WHERE id = ?";

$stmt = $conn->prepare($sql);

if (!$stmt) {
    echo json_encode(['status' => 'error', 'message' => 'Prepare failed: ' . $conn->error]);
    exit();
}

// Bind values
$stmt->bind_param(
    'sssssssssssssssssi',
    $_POST['first_name'],
    $_POST['middle_name'],
    $_POST['last_name'],
    $_POST['birthdate'],
    $_POST['sex'],
    $_POST['civil_status'],
    $_POST['disability_type'],
    $_POST['disability_cause'],
    $_POST['residence_address'],
    $_POST['contact_details'],
    $_POST['educational_attainment'],
    $_POST['employment_status'],
    $_POST['occupation'],
    $_POST['id_reference_number'],
    $_POST['registration_date'],
    $_POST['email'],
    $_POST['role'],
    $id
);

// Execute and respond
if ($stmt->execute()) {
    echo json_encode(['status' => 'success', 'message' => 'Member profile updated successfully']);
} else {
    echo json_encode(['status' => 'error', 'message' => 'Update failed: ' . $stmt->error]);
}

$stmt->close();
$conn->close();
