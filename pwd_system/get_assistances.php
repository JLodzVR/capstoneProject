<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

$servername = "localhost"; 
$username   = "root"; 
$password   = ""; 
$dbname     = "admin"; // adjust kung iba ang DB name mo

$conn = new mysqli($servername, $username, $password, $dbname);

if ($conn->connect_error) {
    die(json_encode([
        "success" => false,
        "message" => "Connection failed: " . $conn->connect_error
    ]));
}

// Kunin lahat ng assistances
$sql = "SELECT * FROM assistances";
$result = $conn->query($sql);

$response = [
    "success" => true,
    "benefits" => [],
    "privileges" => [],
    "discounts" => []
];

if ($result->num_rows > 0) {
    while ($row = $result->fetch_assoc()) {
        if ($row['type'] === 'benefit') {
            $response["benefits"][] = [
                "id" => $row["id"],
                "name" => $row["benefit_name"],
                "program" => $row["program"],
                "date_granted" => $row["date_granted"],
                "date_expiry" => $row["date_expiry"],
                "status" => $row["status"]
            ];
        } elseif ($row['type'] === 'privilege') {
            $response["privileges"][] = [
                "id" => $row["id"],
                "name" => $row["privilege_name"],
                "description" => $row["privilege_description"],
                "validity_period" => $row["validity_period"],
                "status" => $row["status"]
            ];
        } elseif ($row['type'] === 'discount') {
            $response["discounts"][] = [
                "id" => $row["id"],
                "name" => $row["discount_name"],
                "rate" => $row["discount_rate"],
                "date_of_transaction" => $row["date_of_transaction"],
                "establishment" => $row["establishment"],
                "status" => $row["status"]
            ];
        }
    }
}

echo json_encode($response, JSON_PRETTY_PRINT);

$conn->close();
