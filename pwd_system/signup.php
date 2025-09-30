<?php
header('Content-Type: application/json');
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");


$servername = "localhost";
$username = "root"; 
$password = ""; 
$dbname = "pres_mem_db"; // Tama, hindi pwd_system!

$conn = new mysqli($servername, $username, $password, $dbname);

if ($conn->connect_error) {
    echo json_encode(['status' => 'Error', 'message' => 'Database connection failed']);
    exit();
}

$email = $_POST['email'];
$password = $_POST['password'];
$role = $_POST['role'];

// Optional: Basic validation
if (empty($email) || empty($password) || empty($role)) {
    echo json_encode(['status' => 'Error', 'message' => 'All fields are required']);
    exit();
}

$sql = "INSERT INTO users (email, password, role) VALUES ('$email', '$password', '$role')";

if ($conn->query($sql) === TRUE) {
    echo json_encode(['status' => 'Success', 'message' => 'Signup successful']);
} else {
    echo json_encode(['status' => 'Error', 'message' => 'Signup failed: ' . $conn->error]);
}

$conn->close();
?>
