<!DOCTYPE html>
<html>
<head>
  <title>Test Post Announcement</title>
</head>
<body>
  <h2>Post Announcement (Manual Test)</h2>
  <form action="http://localhost/pwd_system/add_announcement.php" method="POST">
    <label>Content:</label><br>
    <textarea name="content" rows="4" cols="50" required>Sample announcement</textarea><br><br>

    <label>Place:</label><br>
    <input type="text" name="place" value="Barangay Hall" required><br><br>

    <label>Time:</label><br>
    <input type="text" name="time" value="10:00 AM" required><br><br>

    <label>Barangay ID:</label><br>
    <input type="text" name="barangay_id" value="1" required><br><br>

    <label>Sender ID:</label><br>
    <input type="text" name="sender_id" value="123" required><br><br>

    <button type="submit">Submit Announcement</button>
  </form>
</body>
</html>
