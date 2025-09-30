<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: POST");
header("Content-Type: application/json");

include 'db_config.php';

// Debugging line to log file upload details
file_put_contents('debug_upload.txt', print_r($_FILES, true));

$response = ['status' => 'error', 'message' => 'Something went wrong'];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (empty($_POST['email'])) {
        $response['message'] = 'Missing email';
        echo json_encode($response);
        exit;
    }

    if (isset($_FILES['profile_picture']) && $_FILES['profile_picture']['error'] == 0) {
        $image = $_FILES['profile_picture'];
        $targetPath = 'uploads/' . uniqid('profile_') . '.' . pathinfo($image['name'], PATHINFO_EXTENSION);

        // Try move_uploaded_file, fallback to file_put_contents for web uploads
        if (is_uploaded_file($image['tmp_name'])) {
            $moved = move_uploaded_file($image['tmp_name'], $targetPath);
        } else {
            $moved = file_put_contents($targetPath, file_get_contents($image['tmp_name']));
        }

        if ($moved) {
            $email = $_POST['email'];
            $stmt = $conn->prepare("UPDATE users SET profile_picture = ?, updated_at = NOW() WHERE email = ?");
            $stmt->bind_param("ss", $targetPath, $email);

            if ($stmt->execute()) {
                $response = [
                    'status' => 'success',
                    'message' => 'Profile picture uploaded successfully',
                    'path' => $targetPath
                ];
            } else {
                $response['message'] = 'Failed to update database';
            }
            $stmt->close();
        } else {
            $response['message'] = 'Failed to move uploaded file';
        }
    } else {
        $response['message'] = 'No image uploaded or file error';
    }
} else {
    $response['message'] = 'Invalid request method';
}

echo json_encode($response);
$conn->close();
