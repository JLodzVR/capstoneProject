<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0); // Preflight response for CORS
}

include 'db_config.php';

$input = json_decode(file_get_contents("php://input"), true);

$email = isset($input['email']) ? $conn->real_escape_string($input['email']) : null;
$password = isset($input['password']) ? $input['password'] : null;

if (!$email || !$password) {
    echo json_encode(['status' => 'error', 'message' => 'Missing email or password']);
    exit();
}

$sql = "SELECT * FROM president WHERE email = '$email' LIMIT 1";
$result = $conn->query($sql);

if ($result->num_rows > 0) {
    $row = $result->fetch_assoc();
    
    if (password_verify($password, $row['password'])) {
        echo json_encode([
            'status' => 'success',
            'message' => 'Login successful',
            'role' => 'president',
            'name' => $row['name'],
            'id' => $row['id']
        ]);
    } else {
        echo json_encode(['status' => 'error', 'message' => 'Incorrect password']);
    }
} else {
    echo json_encode(['status' => 'error', 'message' => 'User not found']);
}

$conn->close();
?>
