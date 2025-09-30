<?php 
// Enable CORS and set content headers
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

include 'db_config.php';

// Kunin ang inputs
$president_id = $_GET['president_id'] ?? $_POST['president_id'] ?? '';
$barangay_name = $_GET['barangay_name'] ?? $_POST['barangay_name'] ?? '';

if (empty($barangay_name) && empty($president_id)) {
    echo json_encode([
        'success' => false,
        'message' => 'Missing barangay_name or president_id'
    ]);
    exit;
}

// Kung president_id lang ang pinasa, kunin ang barangay_name mula sa database
if (!empty($president_id) && empty($barangay_name)) {
    $stmt = $conn->prepare("SELECT barangay_name FROM users WHERE id = ? LIMIT 1");
    $stmt->bind_param("i", $president_id);
    $stmt->execute();
    $stmt->bind_result($found_barangay);
    if ($stmt->fetch()) {
        $barangay_name = $found_barangay;
    }
    $stmt->close();
}

// Query to get attendance summary per announcement for this barangay
$sql = "
SELECT 
    a.id AS announcement_id,
    a.title,
    a.place,
    DATE(a.posted_on) AS date,
    (
        SELECT COUNT(*) 
        FROM attendance 
        WHERE announcement_id = a.id 
        AND status = 'present'
    ) AS present_count,
    (
        SELECT COUNT(*) 
        FROM attendance 
        WHERE announcement_id = a.id 
        AND status = 'late'
    ) AS late_count,
    (
        SELECT COUNT(*) 
        FROM attendance 
        WHERE announcement_id = a.id 
        AND status = 'absent'
    ) AS absent_count
FROM announcement a
WHERE LOWER(a.barangay_name) = LOWER(?)
ORDER BY a.posted_on DESC
";

$stmt = $conn->prepare($sql);
$stmt->bind_param("s", $barangay_name);
$stmt->execute();
$result = $stmt->get_result();

$data = [];
while ($row = $result->fetch_assoc()) {
    $data[] = $row;
}

echo json_encode($data);

$stmt->close();
$conn->close();
?>
