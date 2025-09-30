<?php 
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

// Get data (prefer POST, fallback GET for testing in browser)
$member_id     = isset($_POST['user_id']) ? intval($_POST['user_id']) : (isset($_GET['user_id']) ? intval($_GET['user_id']) : null);
$request_type  = isset($_POST['request_type']) ? trim($_POST['request_type']) : (isset($_GET['request_type']) ? trim($_GET['request_type']) : null);
$category      = isset($_POST['category']) ? trim($_POST['category']) : (isset($_GET['category']) ? trim($_GET['category']) : null);
$sub_category  = isset($_POST['sub_category']) ? trim($_POST['sub_category']) : (isset($_GET['sub_category']) ? trim($_GET['sub_category']) : null);
$details       = isset($_POST['details']) ? trim($_POST['details']) : (isset($_GET['details']) ? trim($_GET['details']) : null);

// Validate inputs
if (empty($member_id) || empty($request_type) || empty($category) || empty($sub_category) || empty($details)) {
    echo json_encode([
        "status" => "error", 
        "message" => "All fields are required", 
        "debug" => ["POST" => $_POST, "GET" => $_GET] // makita mo pareho
    ]);
    exit();
}

// LIMIT: Only 1 request per member per 4-month quarter
$now = new DateTime();
$month = (int)$now->format('n');
$quarter_start_month = $month - (($month - 1) % 4);
$quarter_start = new DateTime($now->format('Y') . '-' . str_pad($quarter_start_month, 2, '0', STR_PAD_LEFT) . '-01');
$quarter_start_str = $quarter_start->format('Y-m-d');

$limit_stmt = $conn->prepare("SELECT COUNT(*) as cnt FROM charity_requests WHERE member_id = ? AND created_at >= ?");
$limit_stmt->bind_param("is", $member_id, $quarter_start_str);
$limit_stmt->execute();
$limit_result = $limit_stmt->get_result()->fetch_assoc();
$limit_stmt->close();

if ($limit_result['cnt'] >= 1) {
    // Compute next allowed request date (start of next quarter)
    $next_quarter_month = $quarter_start_month + 4;
    $next_quarter_year = $now->format('Y');
    if ($next_quarter_month > 12) {
        $next_quarter_month -= 12;
        $next_quarter_year = strval(intval($next_quarter_year) + 1);
    }
    $next_quarter_start = $next_quarter_year . '-' . str_pad($next_quarter_month, 2, '0', STR_PAD_LEFT) . '-01';

    echo json_encode([
        "status" => "error",
        "message" => "You can only submit one request per 4-month quarter.",
        "next_allowed_request" => $next_quarter_start
    ]);
    exit();
}

// Get president_id for the member's barangay
$stmt = $conn->prepare("
    SELECT id 
    FROM users 
    WHERE role='president' 
    AND barangay_name = (SELECT barangay_name FROM users WHERE id=?) 
    LIMIT 1
");
$stmt->bind_param("i", $member_id);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows > 0) {
    $row = $result->fetch_assoc();
    $president_id = $row['id'];
} else {
    echo json_encode(["status" => "error", "message" => "President not found for your barangay"]);
    exit();
}
$stmt->close();

// Build description (same format sa frontend display)
$description = "Category: $category\nSub-Category: $sub_category\nDetails: $details";

// Insert request
$stmt = $conn->prepare("
    INSERT INTO charity_requests 
    (member_id, president_id, request_type, category, sub_category, details, description, status, created_at, updated_at) 
    VALUES (?, ?, ?, ?, ?, ?, ?, 'pending', NOW(), NOW())
");
$stmt->bind_param("iisssss", $member_id, $president_id, $request_type, $category, $sub_category, $details, $description);

if ($stmt->execute()) {
    echo json_encode(["status" => "success", "message" => "Request submitted successfully"]);
} else {
    echo json_encode(["status" => "error", "message" => "Failed to submit request", "error" => $stmt->error]);
}

$stmt->close();
$conn->close();
?>
