import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;

class CheckAttendancePage extends StatefulWidget {
  final int announcementId;

  const CheckAttendancePage({Key? key, required this.announcementId})
      : super(key: key);

  @override
  _CheckAttendancePageState createState() => _CheckAttendancePageState();
}

class _CheckAttendancePageState extends State<CheckAttendancePage> {
  bool isLoading = true;
  bool isSaving = false;
  List<Map<String, dynamic>> members = [];
  Map<int, String> existingAttendance = {};
  String searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> statusOptions = ['pending', 'present', 'late', 'absent'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);

    try {
      // Kunin barangay_name at president ID mula sa Hive session
      var box = await Hive.openBox('user_session');
      String? barangayName = box.get('barangayName');
      int? presidentId = box.get('user_id');

      if (barangayName == null || barangayName.isEmpty) {
        throw Exception('No barangay name found in session');
      }

      // Get members ng barangay
      final memberRes = await http.post(
        Uri.parse('http://localhost/pwd_system/get_member.php'),
        body: {'barangay_name': barangayName},
      );

      final memberData = json.decode(memberRes.body);

      if (memberData['status'] != 'success') {
        throw Exception(memberData['message'] ?? 'Failed to fetch members');
      }

      List<Map<String, dynamic>> fetchedMembers =
          List<Map<String, dynamic>>.from(memberData['members']);

      // Tanggalin si president sa list
      fetchedMembers = fetchedMembers
          .where((member) =>
              int.tryParse(member['id'].toString()) != presidentId)
          .toList();

      // Get existing attendance
      final attendanceRes = await http.get(
        Uri.parse(
            'http://localhost/pwd_system/get_attendance_for_announcement.php?announcement_id=${widget.announcementId}'),
      );

      final attendanceData = json.decode(attendanceRes.body);
      final List<dynamic> attendanceList = attendanceData['attendance'];

      existingAttendance = {
        for (var record in attendanceList)
          if (int.tryParse(record['user_id'].toString()) != presidentId)
            int.parse(record['user_id'].toString()): record['status']
      };

      // Combine members + existing attendance status
      setState(() {
        members = fetchedMembers.map((member) {
          int userId = int.parse(member['id'].toString());
          return {
            ...member,
            'status': existingAttendance[userId] ?? 'pending',
            'time_in': null, // <-- add this
          };
        }).toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _saveAttendance() async {
    // Validation: Check all present/late have time_in
    for (final m in members) {
      if ((m['status'] == 'present' || m['status'] == 'late') &&
          (m['time_in'] == null || m['time_in'].toString().isEmpty)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Please set the time in for ${m['last_name']}, ${m['first_name']} (${m['status']})')),
        );
        return;
      }
    }

    setState(() => isSaving = true);

    try {
      final attendanceData = members
          .map((m) => {
                'user_id': int.parse(m['id'].toString()),
                'status': m['status'],
                'time_in': (m['status'] == 'present' || m['status'] == 'late')
                    ? m['time_in']
                    : null,
              })
          .toList();

      final response = await http.post(
        Uri.parse('http://localhost/pwd_system/save_attendance.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'announcement_id': widget.announcementId,
          'recorded_by': 1, // static user_id for now
          'attendance': attendanceData,
        }),
      );

      final data = json.decode(response.body);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'Attendance saved')),
        );
        if (data['success'] == true) {
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  List<Map<String, dynamic>> get _filteredMembers {
    return members.where((member) {
      final name = member['first_name']?.toString().toLowerCase() ?? '';
      final lastName = member['last_name']?.toString().toLowerCase() ?? '';
      final fullName = '$name $lastName';
      return fullName.contains(searchQuery.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Check Attendance'),
        backgroundColor: Colors.green.shade700,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green.shade900, Colors.green.shade400], // <-- green only
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade50, Colors.white70], // <-- green only
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  gradient: LinearGradient(
                    colors: [Colors.white, Colors.green.shade100], // <-- green only
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.shade300.withOpacity(0.8), // <-- green only
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search members...',
                    hintStyle: TextStyle(color: Colors.grey.shade800),
                    prefixIcon: Icon(Icons.search, color: Colors.green.shade700), // <-- green only
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, color: Colors.green.shade700), // <-- green only
                            onPressed: () {
                              _searchController.clear();
                              setState(() => searchQuery = '');
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) => setState(() => searchQuery = value),
                ),
              ),
            ),
            Expanded(
              child: isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: Colors.green.shade700, // <-- green only
                        strokeWidth: 5,
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadData,
                      color: Colors.green.shade700, // <-- green only
                      child: _filteredMembers.isEmpty
                          ? Center(
                              child: Text(
                                searchQuery.isEmpty
                                    ? 'No members available'
                                    : 'No results for "$searchQuery"',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey.shade800,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 4.2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                              itemCount: _filteredMembers.length,
                              itemBuilder: (context, index) {
                                final member = _filteredMembers[index];
                                final status = member['status'];
                                return Card(
                                  elevation: 8,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  color: Colors.white,
                                  shadowColor: Colors.green.shade300.withOpacity(0.6),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        CircleAvatar(
                                          radius: 22,
                                          backgroundColor: Colors.green.shade100,
                                          child: Text(
                                            (index + 1).toString(),
                                            style: TextStyle(
                                              color: Colors.green.shade900,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              // Name
                                              Text(
                                                '${member['last_name'] ?? ''}, ${member['first_name'] ?? ''} ${member['middle_name'] ?? ''}',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 19,
                                                  color: Colors.green.shade800,
                                                  letterSpacing: 0.2,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                                maxLines: 2,
                                              ),
                                              const SizedBox(height: 6),
                                              // Disability type
                                              Row(
                                                children: [
                                                  Icon(Icons.accessibility_new, color: Colors.green.shade400, size: 18),
                                                  const SizedBox(width: 5),
                                                  Expanded(
                                                    child: Text(
                                                      'Disability type: ${member['disability_type'] ?? ''}',
                                                      style: TextStyle(
                                                        fontSize: 15,
                                                        color: Colors.green.shade700,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              // Time in
                                              if ((member['status'] == 'present' || member['status'] == 'late') && member['time_in'] != null)
                                                Padding(
                                                  padding: const EdgeInsets.only(top: 6.0),
                                                  child: Row(
                                                    children: [
                                                      Icon(Icons.access_time, color: Colors.green.shade400, size: 18),
                                                      const SizedBox(width: 5),
                                                      Text(
                                                        'Time in: ',
                                                        style: TextStyle(
                                                          fontSize: 15,
                                                          color: Colors.green.shade700,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                      Text(
                                                        member['time_in'],
                                                        style: TextStyle(
                                                          fontSize: 15,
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
                                        // Status dropdown and set time button
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            DropdownButton<String>(
                                              value: status,
                                              icon: Icon(Icons.arrow_drop_down, color: Colors.green.shade800),
                                              underline: Container(
                                                height: 1,
                                                color: Colors.green.shade300,
                                              ),
                                              items: statusOptions.map((status) {
                                                return DropdownMenuItem<String>(
                                                  value: status,
                                                  child: Text(
                                                    status[0].toUpperCase() + status.substring(1),
                                                    style: TextStyle(
                                                      color: status == 'present'
                                                          ? Colors.green
                                                          : status == 'late'
                                                              ? Colors.orange
                                                              : status == 'absent'
                                                                  ? Colors.red
                                                                  : Colors.grey,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                              onChanged: (value) {
                                                setState(() {
                                                  member['status'] = value!;
                                                  if (value == 'absent' || value == 'pending') {
                                                    member['time_in'] = null;
                                                  }
                                                });
                                              },
                                            ),
                                            if (member['status'] == 'present' || member['status'] == 'late')
                                              Padding(
                                                padding: const EdgeInsets.only(top: 6.0),
                                                child: ElevatedButton(
                                                  onPressed: () async {
                                                    final now = TimeOfDay.now();
                                                    final picked = await showTimePicker(
                                                      context: context,
                                                      initialTime: now,
                                                      builder: (context, child) {
                                                        return Theme(
                                                          data: ThemeData.light().copyWith(
                                                            colorScheme: const ColorScheme.light(
                                                              primary: Colors.green,
                                                              onPrimary: Colors.white,
                                                              onSurface: Colors.black87,
                                                              surface: Colors.white,
                                                            ),
                                                            dialogBackgroundColor: Colors.white,
                                                            textButtonTheme: TextButtonThemeData(
                                                              style: TextButton.styleFrom(
                                                                foregroundColor: Colors.green.shade700,
                                                              ),
                                                            ),
                                                            inputDecorationTheme: InputDecorationTheme(
                                                              border: OutlineInputBorder(
                                                                borderRadius: BorderRadius.circular(10),
                                                                borderSide: BorderSide(color: Colors.green.shade300),
                                                              ),
                                                            ),
                                                          ),
                                                          child: child!,
                                                        );
                                                      },
                                                    );
                                                    if (picked != null) {
                                                      setState(() {
                                                        member['time_in'] = picked.format(context);
                                                      });
                                                    }
                                                  },
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: Colors.green.shade50,
                                                    foregroundColor: Colors.green.shade800,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    elevation: 1,
                                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                    side: BorderSide(color: Colors.green.shade300, width: 1),
                                                    minimumSize: const Size(0, 30),
                                                  ),
                                                  child: Text(
                                                    member['time_in'] == null ? 'Set Time' : 'Change',
                                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isSaving ? null : _saveAttendance,
        icon: isSaving
            ? const CircularProgressIndicator(color: Colors.white)
            : const Icon(Icons.save, size: 22),
        label: const Text('Save', style: TextStyle(fontSize: 17)),
        backgroundColor: Colors.green.shade700, // <-- green only
        elevation: 12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}