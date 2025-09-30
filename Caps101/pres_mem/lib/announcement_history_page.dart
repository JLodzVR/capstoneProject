import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'check_attendance_page.dart';

class AnnouncementHistoryPage extends StatefulWidget {
  const AnnouncementHistoryPage({Key? key}) : super(key: key);

  @override
  State<AnnouncementHistoryPage> createState() =>
      _AnnouncementHistoryPageState();
}

class _AnnouncementHistoryPageState extends State<AnnouncementHistoryPage> {
  List<dynamic> announcements = [];
  bool isLoading = true;
  bool showAll = false;
  String? barangayName;

  @override
  void initState() {
    super.initState();
    _loadBarangayNameAndFetch();
  }

  Future<void> _loadBarangayNameAndFetch() async {
    var box = await Hive.openBox('user_session');
    setState(() {
      barangayName = box.get('barangayName') ?? '';
    });
    if (barangayName != null && barangayName!.isNotEmpty) {
      await fetchAnnouncements();
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> fetchAnnouncements() async {
    final response = await http.post(
      Uri.parse('http://localhost/pwd_system/get_announcements.php'),
      body: {'barangay_name': barangayName ?? ''},
    );

    if (response.statusCode == 200) {
      try {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          announcements = data;
          isLoading = false;
        });
      } catch (e) {
        setState(() => isLoading = false);
        throw Exception('Invalid JSON format: $e');
      }
    } else {
      setState(() => isLoading = false);
      throw Exception('Failed to load announcements');
    }
  }

  Future<bool> hasAttendance(int announcementId) async {
    final response = await http.get(
      Uri.parse(
          'http://localhost/pwd_system/get_attendance_for_announcement.php?announcement_id=$announcementId'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['attendance'] as List).isNotEmpty;
    } else {
      return false;
    }
  }

  String getStatus(String startTime, String endTime) {
    final now = DateTime.now();
    final start = DateTime.parse(startTime);
    final end = DateTime.parse(endTime);

    if (now.isBefore(start)) return 'Upcoming';
    if (now.isAfter(end)) return 'Ended';
    return 'Ongoing';
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Ongoing':
        return Colors.orange;
      case 'Upcoming':
        return Colors.green;
      case 'Ended':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final sortedAnnouncements = announcements.toList();
    sortedAnnouncements.sort((a, b) =>
        DateTime.parse(b['start_time']).compareTo(DateTime.parse(a['start_time'])));

    final visibleAnnouncements =
        showAll ? sortedAnnouncements : sortedAnnouncements.take(5).toList();

    return Scaffold(
      backgroundColor: Colors.green[50],
      floatingActionButton: FloatingActionButton(
        onPressed: fetchAnnouncements, // Your refresh function
        backgroundColor: Colors.green,
        tooltip: 'Refresh',
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.green))
            : RefreshIndicator(
                onRefresh: fetchAnnouncements,
                color: Colors.green,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (barangayName != null && barangayName!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            "📢 Announcements for Barangay: $barangayName",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.green,
                            ),
                          ),
                        ),
                      ...visibleAnnouncements.map((announcement) {
                        final status = getStatus(
                          announcement['start_time'],
                          announcement['end_time'],
                        );
                        final announcementId =
                            int.tryParse(announcement['id'].toString()) ?? 0;

                        return FutureBuilder<bool>(
                          future: hasAttendance(announcementId),
                          builder: (context, snapshot) {
                            final hasCheckedAttendance = snapshot.data ?? false;

                            return Card(
                              elevation: 4,
                              margin: const EdgeInsets.only(bottom: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.event_note,
                                            color: getStatusColor(status),
                                            size: 28),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            announcement['title'] ?? '',
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        const Icon(Icons.place,
                                            size: 18, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Text(
                                          announcement['place'] ?? '',
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(Icons.calendar_today,
                                            size: 18, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Text(
                                          "Start: ${DateFormat.yMMMd().add_jm().format(DateTime.parse(announcement['start_time']))}",
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        const Icon(Icons.access_time,
                                            size: 18, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Text(
                                          "End: ${DateFormat.yMMMd().add_jm().format(DateTime.parse(announcement['end_time']))}",
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Chip(
                                      label: Text(
                                        status,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      backgroundColor: getStatusColor(status),
                                    ),
                                    const SizedBox(height: 12),
                                    if (status != 'Upcoming' && !hasCheckedAttendance)
                                      ElevatedButton.icon(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  CheckAttendancePage(
                                                announcementId: announcementId,
                                              ),
                                            ),
                                          );
                                        },
                                        icon: const Icon(Icons.check_circle),
                                        label: const Text("Check Attendance"),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 20, vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                      )
                                    else if (hasCheckedAttendance)
                                      const Text(
                                        '✔ Attendance Submitted',
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      }).toList(),
                      if (announcements.length > 5)
                        TextButton(
                          onPressed: () {
                            setState(() {
                              showAll = !showAll;
                            });
                          },
                          child: Text(
                            showAll ? "See Less" : "See More",
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
