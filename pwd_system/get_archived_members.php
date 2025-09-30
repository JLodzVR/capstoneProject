<?php
// Headers para ma-allow ang requests mula sa Flutter (lalo na kapag web-based)
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header('Content-Type: application/json');

// I-include ang database config
include 'db_config.php';

try {
    // Siguraduhin na may laman ang barangay_name parameter
    if (!isset($_GET['barangay_name']) || empty($_GET['barangay_name'])) {
        throw new Exception("Missing 'barangay_name' in query string.");
    }

    $barangayName = $_GET['barangay_name'];

    // I-prepare ang query: Kunin lang ang archived users para sa barangay na ito
    $stmt = $conn->prepare("
        SELECT id, first_name, middle_name, last_name, email, archived_at
        FROM users
        WHERE is_archived = 1 AND barangay_name = ?
        ORDER BY archived_at DESC
    ");
    $stmt->bind_param("s", $barangayName);
    $stmt->execute();
    $result = $stmt->get_result();

    $archivedMembers = [];
    while ($row = $result->fetch_assoc()) {
        $archivedMembers[] = $row;
    }

    // Ibalik ang JSON response
    echo json_encode([
        'status' => 'success',
        'count' => count($archivedMembers),
        'members' => $archivedMembers
    ]);

} catch (Exception $e) {
    // Error response
    http_response_code(500);
    echo json_encode([
        'status' => 'error',
        'message' => 'Failed to fetch archived members: ' . $e->getMessage()
    ]);
}

// Isara ang connection
$conn->close();
?>
