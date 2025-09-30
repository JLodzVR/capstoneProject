<?php
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');

$host = "localhost";
$db_name = "admin";
$username = "root";
$password = "";

$conn = new mysqli($host, $username, $password, $db_name);
if ($conn->connect_error) {
    echo json_encode(["status" => "error", "message" => "Database connection failed"]);
    exit();
}

$president_id = isset($_GET['president_id']) ? intval($_GET['president_id']) : null;

if (empty($president_id)) {
    echo json_encode(["status" => "error", "message" => "Missing president_id"]);
    exit();
}

// Get president's barangay
$stmt = $conn->prepare("SELECT barangay_name FROM users WHERE id = ? AND role = 'president' LIMIT 1");
$stmt->bind_param("i", $president_id);
$stmt->execute();
$res = $stmt->get_result();
if ($res->num_rows == 0) {
    echo json_encode(["status" => "error", "message" => "President not found"]);
    exit();
}
$barangay_row = $res->fetch_assoc();
$barangay_name = $barangay_row['barangay_name'];
$stmt->close();

// Get all requests for this barangay (not just pending)
$sql = "
SELECT 
    cr.*,
    u.first_name,
    u.middle_name,
    u.last_name,
    u.sex,
    u.birthdate,
    u.civil_status,
    u.disability_type,
    u.disability_cause,
    u.residence_address,
    u.contact_details,
    u.educational_attainment,
    u.employment_status,
    u.occupation,
    u.barangay_name,
    CONCAT(u.first_name, ' ', u.middle_name, ' ', u.last_name) AS full_name,
    CONCAT(u.first_name, ' ', u.last_name) AS member_name
FROM charity_requests cr
JOIN users u ON cr.member_id = u.id
WHERE u.barangay_name = ?
ORDER BY 
    CASE 
        WHEN cr.status = 'pending' THEN 0
        WHEN cr.status = 'endorsed' THEN 1
        WHEN cr.status = 'rejected' THEN 2
        ELSE 3
    END,
    cr.created_at DESC
";

$stmt = $conn->prepare($sql);
$stmt->bind_param("s", $barangay_name);
$stmt->execute();
$result = $stmt->get_result();

$data = [];
while ($row = $result->fetch_assoc()) {
    // Ensure status is always lowercase for frontend consistency
    $row['status'] = strtolower($row['status']);
    $data[] = $row;
}

echo json_encode([
    "status" => "success",
    "data" => $data
]);

$stmt->close();
$conn->close();
?>
