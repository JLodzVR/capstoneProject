<?php
$servername = "localhost";
$username = "root";
$password = "";
$dbname = "admin";

// Create connection
$conn = mysqli_connect($servername, $username, $password, $dbname);

// Check connection
if (!$conn) {
    // Log error if connection fails
    error_log("Database Connection Failed: " . mysqli_connect_error());
    die("Connection failed: " . mysqli_connect_error());
}
?>
