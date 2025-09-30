<?php
// Make sure the uploads directory exists and is writable
$target_dir = "uploads/";

if (!file_exists($target_dir)) {
    mkdir($target_dir, 0777, true);
}

// Check if file is sent
if (isset($_FILES["report"])) {
    $file_name = basename($_FILES["report"]["name"]);
    $target_file = $target_dir . $file_name;

    if (move_uploaded_file($_FILES["report"]["tmp_name"], $target_file)) {
        echo "File uploaded successfully.";
    } else {
        http_response_code(500);
        echo "Failed to upload file.";
    }
} else {
    http_response_code(400);
    echo "No file uploaded.";
}
?>
