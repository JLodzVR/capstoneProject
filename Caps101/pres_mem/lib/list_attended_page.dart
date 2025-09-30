import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AttendedListPage extends StatefulWidget {
  final int announcementId;
  final String title;

  const AttendedListPage({
    Key? key,
    required this.announcementId,
    required this.title,
  }) : super(key: key);

  @override
  _AttendedListPageState createState() => _AttendedListPageState();
}

class _AttendedListPageState extends State<AttendedListPage> {
  List<dynamic> present = [];
  List<dynamic> late = [];
  List<dynamic> absent = [];
  bool isLoading = true;
  String selectedStatus = 'present'; // default tab

  @override
  void initState() {
    super.initState();
    fetchAttendees();
  }

  Future<void> fetchAttendees() async {
    try {
      final response = await http.get(Uri.parse(
          'http://localhost/pwd_system/get_attendees.php?announcement_id=${widget.announcementId}'));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          present = data.where((e) => e['status'] == 'present').toList();
          late = data.where((e) => e['status'] == 'late').toList();
          absent = data.where((e) => e['status'] == 'absent').toList();
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load attendees');
      }
    } catch (error) {
      print('Error fetching attendees: $error');
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget buildTabButton(String label, String value, Color color) {
    final isSelected = selectedStatus == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedStatus = value;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border(
              bottom: BorderSide(
                color: isSelected ? color : Colors.grey.shade300,
                width: 2.5,
              ),
            ),
          ),
          child: Center(
            child: Text(
              '$label (${_getListByStatus(value).length})',
              style: TextStyle(
                color: isSelected ? color : Colors.grey.shade700,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<dynamic> _getListByStatus(String status) {
    switch (status) {
      case 'late':
        return late;
      case 'absent':
        return absent;
      default:
        return present;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _getListByStatus(selectedStatus);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          'Attendees - ${widget.title}',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green.shade800, Colors.green.shade400],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 4,
        shadowColor: Colors.green.shade200.withOpacity(0.5),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: fetchAttendees,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                strokeWidth: 6,
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      buildTabButton('Present', 'present', Colors.green.shade600),
                      buildTabButton('Late', 'late', Colors.orange.shade600),
                      buildTabButton('Absent', 'absent', Colors.red.shade600),
                    ],
                  ),
                ),
                const Divider(height: 1, thickness: 1.5, color: Colors.grey),
                Expanded(
                  child: filteredList.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Text(
                              '📭 No attendees found.',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 5.2, // Mas mataas = mas pahaba, mas maliit ang height
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 10,
                          ),
                          itemCount: filteredList.length,
                          itemBuilder: (context, index) {
                            final member = filteredList[index];
                            final name = member['name']?.toString() ?? 'Unknown';
                            final statusColor = selectedStatus == 'present'
                                ? Colors.green.shade600
                                : selectedStatus == 'late'
                                    ? Colors.orange.shade600
                                    : Colors.red.shade600;

                            return Card(
                              elevation: 4,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                              color: Colors.white,
                              shadowColor: statusColor.withOpacity(0.2),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(13),
                                  gradient: LinearGradient(
                                    colors: [Colors.white, statusColor.withOpacity(0.04)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), // Mas maliit na vertical padding
                                  leading: CircleAvatar(
                                    backgroundColor: statusColor.withOpacity(0.1),
                                    child: Icon(
                                      Icons.person,
                                      color: statusColor,
                                      size: 22,
                                    ),
                                  ),
                                  title: Text(
                                    name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.green.shade800,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 2),
                                      Text(
                                        'Status: ${selectedStatus.capitalize()}',
                                        style: TextStyle(
                                          color: statusColor,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (member['time_in'] != null && member['time_in'].toString().isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 2.0),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.access_time,
                                                size: 14,
                                                color: Colors.green.shade900,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Time In: ${member['time_in']}',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: Colors.green.shade900,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

// Extension to capitalize status for display
extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}