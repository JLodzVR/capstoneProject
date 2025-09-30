
<?php
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');

$host = "localhost";
$db_name = "admin";
$username = "root";
$password = "";

// Connect to DB
$conn = new mysqli($host, $username, $password, $db_name);
if ($conn->connect_error) {
    echo json_encode(["status" => "error", "message" => "Database connection failed"]);
    exit();
}

$user_id = $_GET['user_id'] ?? null;
if (!$user_id) {
    echo json_encode(["status" => "error", "message" => "User ID is required"]);
    exit();
}


// Fetch requests with user info, endorsement, and rejection details
$sql = "
    SELECT 
        r.id, 
        r.request_type,
        r.category, 
        r.sub_category, 
        r.details, 
        r.status, 
        r.created_at,
        r.endorsed_by_president,
        r.rejected_by_president,
        r.endorsed_by_admin,
        r.rejected_by_admin,
        r.remarks,
        u.first_name,
        u.middle_name,
        u.last_name
    FROM charity_requests r
    JOIN users u ON r.member_id = u.id
    WHERE r.member_id = ?
    ORDER BY r.created_at DESC
";

$stmt = $conn->prepare($sql);
$stmt->bind_param("i", $user_id);
$stmt->execute();
$result = $stmt->get_result();

$requests = [];
while ($row = $result->fetch_assoc()) {
    // Combine name properly
    $row['full_name'] = trim($row['first_name'] . ' ' . ($row['middle_name'] ?? '') . ' ' . $row['last_name']);
    // Status details for frontend
    if ($row['status'] === 'pending') {
        if (!empty($row['endorsed_by_president'])) {
            $row['status_detail'] = 'Endorsed by President';
        } elseif (!empty($row['rejected_by_president'])) {
            $row['status_detail'] = 'Rejected by President';
        } else {
            $row['status_detail'] = 'Pending President Action';
        }
    } elseif ($row['status'] === 'endorsed') {
        if (!empty($row['endorsed_by_admin'])) {
            $row['status_detail'] = 'Endorsed by Admin';
        } elseif (!empty($row['rejected_by_admin'])) {
            $row['status_detail'] = 'Rejected by Admin';
        } else {
            $row['status_detail'] = 'Pending Admin Action';
        }
    } elseif ($row['status'] === 'approved') {
        $row['status_detail'] = 'Approved';
    } elseif ($row['status'] === 'rejected') {
        $row['status_detail'] = 'Rejected';
    } else {
        $row['status_detail'] = ucfirst($row['status']);
    }
    $requests[] = $row;
}

echo json_encode([
    "status" => "success",
    "data" => $requests
]);

$stmt->close();
$conn->close();
