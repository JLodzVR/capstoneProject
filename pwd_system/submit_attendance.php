<?php
// submit_attendance.php

include 'db_config.php'; // Database connection file

$announcement_id = $_POST['announcement_id'];
$user_id = $_POST['user_id'];
$status = $_POST['status']; // 'present' or 'absent'

// Insert attendance record into the database
$query = "INSERT INTO attendance (announcement_id, user_id, status) 
          VALUES ('$announcement_id', '$user_id', '$status')";

if (mysqli_query($conn, $query)) {
    echo "Attendance recorded!";
} else {
    echo "Error: " . mysqli_error($conn);
}
?>
