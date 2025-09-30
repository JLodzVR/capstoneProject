<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

include 'db_config.php';

$barangayName = isset($_GET['barangay_name']) ? trim($_GET['barangay_name']) : '';
$announcementId = isset($_GET['announcement_id']) ? intval($_GET['announcement_id']) : 0;

if (!empty($barangayName)) {
    $sql = "
        SELECT 
            u.id AS user_id,
            u.last_name,
            u.first_name,
            u.middle_name,
            u.barangay_name,
            u.disability_type
        FROM users u
        WHERE u.barangay_name = ?
          AND LOWER(u.role) != 'president'
    ";
    $stmt = $conn->prepare($sql);
    $stmt->bind_param('s', $barangayName);
    $stmt->execute();
    $result = $stmt->get_result();
} else {
    // Walang barangay_name, wag maglabas ng members
    echo json_encode([
        "status" => "success",
        "members" => []
    ]);
    $conn->close();
    exit;
}

$members = [];
while ($row = $result->fetch_assoc()) {
    $members[$row['user_id']] = [
        "user_id" => $row['user_id'],
        "last_name" => $row['last_name'],
        "first_name" => $row['first_name'],
        "middle_name" => $row['middle_name'],
        "barangay_name" => $row['barangay_name'],
        "disability_type" => $row['disability_type'],
        "present" => 0,
        "late" => 0,
        "absent" => 0,
        "total" => 0
    ];
}
$stmt->close();

// Get all attendance records for these members (per announcement kung may announcement_id)
if (count($members) > 0) {
    $userIds = implode(',', array_map('intval', array_keys($members)));
    $sql2 = "SELECT user_id, status FROM attendance WHERE user_id IN ($userIds)";
    if ($announcementId > 0) {
        $sql2 .= " AND announcement_id = $announcementId";
    }
    $result2 = $conn->query($sql2);

    while ($row = $result2->fetch_assoc()) {
        $uid = $row['user_id'];
        $status = strtolower($row['status']);
        if (isset($members[$uid])) {
            $members[$uid]['total'] += 1;
            if ($status == 'present') $members[$uid]['present'] += 1;
            if ($status == 'late') $members[$uid]['late'] += 1;
            if ($status == 'absent') $members[$uid]['absent'] += 1;
        }
    }
}

echo json_encode([
    "status" => "success",
    "members" => array_values($members)
]);
$conn->close();