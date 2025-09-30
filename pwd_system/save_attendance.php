<?php
// =============================================
// 1. CORS CONFIGURATION (REQUIRED FOR FLUTTER WEB/API)
// =============================================
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    http_response_code(200);
    exit();
}

// =============================================
// 2. ERROR REPORTING AND LOGGING
// =============================================
ini_set('display_errors', 1);
ini_set('display_startup_errors', 1);
error_reporting(E_ALL);

$logFile = 'attendance_debug_' . date('Y-m-d') . '.log';
file_put_contents($logFile, "\n\n===== " . date('Y-m-d H:i:s') . " =====\n", FILE_APPEND);

// =============================================
// 3. DATABASE CONNECTION
// =============================================
$dbHost = 'localhost';
$dbUser = 'root';  // CHANGE IF NEEDED
$dbPass = '';      // CHANGE IF NEEDED
$dbName = 'admin';

$conn = new mysqli($dbHost, $dbUser, $dbPass, $dbName);

if ($conn->connect_error) {
    $errorMsg = "DB Connection Failed: " . $conn->connect_error;
    file_put_contents($logFile, $errorMsg . "\n", FILE_APPEND);
    http_response_code(500);
    die(json_encode(['success' => false, 'message' => $errorMsg]));
}

// =============================================
// 4. PROCESS ATTENDANCE DATA (UPDATED FORMAT)
// =============================================
try {
    $jsonInput = file_get_contents('php://input');
    file_put_contents($logFile, "Raw Input: " . $jsonInput . "\n", FILE_APPEND);

    $data = json_decode($jsonInput, true);

    if (json_last_error() !== JSON_ERROR_NONE) {
        throw new Exception("Invalid JSON: " . json_last_error_msg());
    }

    if (empty($data['announcement_id']) || !isset($data['attendance']) || !is_array($data['attendance']) || count($data['attendance']) == 0) {
        throw new Exception("Missing or invalid announcement_id or attendance data.");
    }

    $announcementId = (int)$data['announcement_id'];
    $recordedBy = isset($data['recorded_by']) ? (int)$data['recorded_by'] : null;
    $attendanceList = $data['attendance'];

    $conn->begin_transaction();

    // Clear existing attendance records for the announcement
    $deleteQuery = "DELETE FROM attendance WHERE announcement_id = ?";
    $stmt = $conn->prepare($deleteQuery);
    $stmt->bind_param("i", $announcementId);
    $stmt->execute();
    $stmt->close();

    // Insert new attendance records (with time_in)
    $insertQuery = "INSERT INTO attendance (
        announcement_id, user_id, last_name, first_name, middle_name, barangay_name, status, time_in, attended_at, recorded_by
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
    $stmt = $conn->prepare($insertQuery);

    $now = date('Y-m-d H:i:s');
    $inserted = 0;

    foreach ($attendanceList as $att) {
        if (!isset($att['user_id']) || !isset($att['status'])) {
            throw new Exception("Missing user_id or status in attendance data.");
        }
        $userId = (int)$att['user_id'];
        $status = strtolower(trim($att['status']));
        $timeIn = isset($att['time_in']) && !empty($att['time_in']) ? $att['time_in'] : null;

        // Get member info from users table
        $userRes = $conn->query("SELECT last_name, first_name, middle_name, barangay_name FROM users WHERE id = $userId LIMIT 1");
        $userRow = $userRes->fetch_assoc();
        $lastName = $userRow ? $userRow['last_name'] : '';
        $firstName = $userRow ? $userRow['first_name'] : '';
        $middleName = $userRow ? $userRow['middle_name'] : '';
        $barangayName = $userRow ? $userRow['barangay_name'] : '';

        if (!in_array($status, ['present', 'late', 'absent', 'pending'])) {
            throw new Exception("Invalid status '$status' for user $userId");
        }

        $stmt->bind_param(
            "iisssssssi",
            $announcementId,
            $userId,
            $lastName,
            $firstName,
            $middleName,
            $barangayName,
            $status,
            $timeIn,
            $now,
            $recordedBy
        );
        $stmt->execute();
        $inserted++;
        file_put_contents(
            $logFile,
            "Inserted: announcement_id=$announcementId, user_id=$userId, last_name=$lastName, first_name=$firstName, middle_name=$middleName, barangay_name=$barangayName, status=$status, time_in=$timeIn, attended_at=$now, recorded_by=$recordedBy\n",
            FILE_APPEND
        );
    }

    $stmt->close();
    $conn->commit();

    $response = [
        'success' => true,
        'message' => 'Attendance saved successfully',
        'announcement_id' => $announcementId,
        'count' => $inserted
    ];
    echo json_encode($response);
    file_put_contents($logFile, "Success: " . json_encode($response) . "\n", FILE_APPEND);

} catch (Exception $e) {
    $conn->rollback();

    $errorResponse = [
        'success' => false,
        'message' => $e->getMessage(),
        'timestamp' => date('Y-m-d H:i:s')
    ];
    http_response_code(400);
    echo json_encode($errorResponse);
    file_put_contents($logFile, "Error: " . json_encode($errorResponse) . "\n", FILE_APPEND);
}

// =============================================
// 5. CLOSE CONNECTION AND END
// =============================================
$conn->close();
file_put_contents($logFile, "===== END =====\n", FILE_APPEND);
?>
