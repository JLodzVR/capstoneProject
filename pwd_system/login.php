<?php
// Set headers for CORS and content type
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Content-Type: application/json");

// Handle preflight OPTIONS request
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Include database configuration
include 'db_config.php';

// Decode input
$input = json_decode(file_get_contents("php://input"), true);
$email = isset($input['email']) ? trim($input['email']) : '';
$password = isset($input['password']) ? $input['password'] : '';

// Validate input
if (empty($email) || empty($password)) {
    echo json_encode([
        'status' => 'error',
        'message' => 'Missing email or password'
    ]);
    exit();
}

// Sanitize input
$email_safe = $conn->real_escape_string($email);

// Fetch user
$sql = "SELECT * FROM users WHERE email = '$email_safe' LIMIT 1";
$result = $conn->query($sql);

if ($result && $result->num_rows > 0) {
    $user = $result->fetch_assoc();

    // Verify password
    if (password_verify($password, $user['password'])) {
        echo json_encode([
            'status' => 'success',
            'message' => 'Login successful',
            'role' => $user['role'],
            'id' => $user['id'],
            'email' => $user['email'],
            'name' => isset($user['name']) ? $user['name'] : trim($user['first_name'] . ' ' . $user['last_name']),
            'barangay_name' => isset($user['barangay_name']) ? $user['barangay_name'] : null
        ]);
    } else {
        echo json_encode([
            'status' => 'error',
            'message' => 'Incorrect password'
        ]);
    }
} else {
    echo json_encode([
        'status' => 'error',
        'message' => 'No user found with this email'
    ]);
}
