import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

class UploadPage extends StatefulWidget {
  const UploadPage({Key? key}) : super(key: key);

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  String filterStatus = 'Present';
  List<MemberAttendance> members = [];
  bool isLoading = true;

  // Idagdag ito:
  String searchQuery = '';
  bool showAll = false;

  // Kunin ang barangay_name ng president mula session (Hive)
  String? presidentBarangayName;

  @override
  void initState() {
    super.initState();
    _initAll();
  }

  Future<void> _initAll() async {
    await _getPresidentBarangayName();
    await fetchAttendanceSummary();
  }

  Future<void> _getPresidentBarangayName() async {
    var box = await Hive.openBox('user_session');
    setState(() {
      presidentBarangayName = box.get('barangayName');
    });
  }

  Future<void> fetchAttendanceSummary() async {
    setState(() => isLoading = true);

    // Hintayin na makuha ang presidentBarangayName bago mag-request
    if (presidentBarangayName == null || presidentBarangayName!.isEmpty) {
      setState(() {
        members = [];
        isLoading = false;
      });
      return;
    }

    final response = await http.get(
      Uri.parse('http://localhost/pwd_system/get_attendance_report.php?barangay_name=${Uri.encodeComponent(presidentBarangayName!)}'),
    );

    print('API URL: http://localhost/pwd_system/get_attendance_report.php?barangay_name=${presidentBarangayName!}');
    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List<MemberAttendance> summary = [];
      if (decoded['status'] == 'success' && decoded['members'] != null) {
        for (var item in decoded['members']) {
          summary.add(MemberAttendance(
            userId: item['user_id'],
            lastName: item['last_name'] ?? '',
            firstName: item['first_name'] ?? '',
            middleName: item['middle_name'] ?? '',
            barangayName: item['barangay_name'] ?? '',
            disabilityType: item['disability_type'] ?? '', // <-- ADD THIS
          )
            ..present = item['present'] ?? 0
            ..late = item['late'] ?? 0
            ..absent = item['absent'] ?? 0
            ..total = item['total'] ?? 0);
        }
        setState(() {
          members = summary;
          isLoading = false;
        });
      } else {
        setState(() {
          members = [];
          isLoading = false;
        });
      }
    } else {
      setState(() {
        members = [];
        isLoading = false;
      });
    }
  }

  List<MemberAttendance> getFilteredMembers() {
    List<MemberAttendance> filtered = members;
    if (filterStatus == 'Present') {
      final presentMembers = filtered.where((m) => m.attendancePercent >= 50).toList();
      presentMembers.sort((a, b) => b.attendancePercent.compareTo(a.attendancePercent));
      return presentMembers;
    } else if (filterStatus == 'Late') {
      final lateMembers = filtered.where((m) => m.late > 0).toList();
      lateMembers.sort((a, b) => b.latePercent.compareTo(a.latePercent));
      return lateMembers;
    } else if (filterStatus == 'Absent') {
      final absentMembers = filtered.where((m) => m.absent > 0).toList();
      absentMembers.sort((a, b) => b.absentPercent.compareTo(a.absentPercent));
      return absentMembers;
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final filteredMembers = getFilteredMembers().where((member) {
      final query = searchQuery.toLowerCase();
      return member.lastName.toLowerCase().contains(query) ||
          member.firstName.toLowerCase().contains(query) ||
          member.middleName.toLowerCase().contains(query) ||
          member.barangayName.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade100, Colors.white, Colors.blue.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [0.1, 0.5, 0.9],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
            child: Column(
              children: [
                // Search bar
                Container(
                  width: 400,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(
                      colors: [Colors.white.withOpacity(0.9), Colors.white.withOpacity(0.4)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search member...',
                      hintStyle: TextStyle(color: Colors.grey.shade600),
                      prefixIcon: Icon(Icons.search, color: Colors.green.shade700),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    ),
                    onChanged: (value) => setState(() => searchQuery = value),
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Filter buttons (left)
                      Column(
                        children: [
                          _buildFilterButton('Present', Icons.check_circle_outline, Colors.green.shade700),
                          const SizedBox(height: 16),
                          _buildFilterButton('Late', Icons.schedule_outlined, Colors.orange.shade700),
                          const SizedBox(height: 16),
                          _buildFilterButton('Absent', Icons.cancel_outlined, Colors.red.shade700),
                        ],
                      ),
                      const SizedBox(width: 32),
                      // Members grid (right)
                      Expanded(
                        child: isLoading
                            ? Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.green.shade700),
                                  strokeWidth: 6,
                                ),
                              )
                            : filteredMembers.isEmpty
                                ? Center(
                                    child: Text(
                                      'No members found.',
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  )
                                : GridView.builder(
                                    padding: const EdgeInsets.only(bottom: 60),
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 24,
                                      crossAxisSpacing: 24,
                                      childAspectRatio: 2.2,
                                    ),
                                    itemCount: showAll ? filteredMembers.length : (filteredMembers.length > 4 ? 4 : filteredMembers.length),
                                    itemBuilder: (context, idx) {
                                      final member = filteredMembers[idx];
                                      return Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [Colors.white, Colors.green.shade100],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius: BorderRadius.circular(18),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.15),
                                              blurRadius: 15,
                                              offset: const Offset(0, 10),
                                            ),
                                          ],
                                        ),
                                        child: Card(
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(18),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(18.0),
                                            child: Row(
                                              children: [
                                                CircleAvatar(
                                                  radius: 24,
                                                  backgroundColor: Colors.green.shade100,
                                                  child: Text(
                                                    '${idx + 1}',
                                                    style: TextStyle(
                                                      color: Colors.green.shade900,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 20,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 16),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      Text(
                                                        '${member.lastName}, ${member.firstName} ${member.middleName}',
                                                        style: const TextStyle(
                                                          fontWeight: FontWeight.bold,
                                                          fontSize: 18,
                                                          color: Colors.black87,
                                                        ),
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        'Barangay: ${member.barangayName}',
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          color: Colors.grey.shade600,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        filterStatus == 'Present'
                                                            ? 'Present: ${member.present}/${member.total} (${member.attendancePercent.toStringAsFixed(0)}%)'
                                                            : filterStatus == 'Late'
                                                                ? 'Late: ${member.late}/${member.total} (${member.latePercent.toStringAsFixed(0)}%)'
                                                                : 'Absent: ${member.absent}/${member.total} (${member.absentPercent.toStringAsFixed(0)}%)',
                                                        style: TextStyle(
                                                          fontWeight: FontWeight.w600,
                                                          color: filterStatus == 'Present'
                                                              ? Colors.green.shade700
                                                              : filterStatus == 'Late'
                                                                  ? Colors.orange.shade700
                                                                  : Colors.red.shade700,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        'Disability type: ${member.disabilityType}',
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          color: Colors.green.shade700,
                                                          fontWeight: FontWeight.w600,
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
                ),
                // See all button
                if (!showAll && filteredMembers.length > 4)
                  Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: ElevatedButton(
                      onPressed: () => setState(() => showAll = true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 6,
                        shadowColor: Colors.green.shade800.withOpacity(0.4),
                      ),
                      child: const Text(
                        'See all',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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

  Widget _buildFilterButton(String label, IconData icon, Color color) {
    final isSelected = filterStatus == label;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: 180,
      height: 70,
      decoration: BoxDecoration(
        gradient: isSelected
            ? LinearGradient(
                colors: [color.withOpacity(0.4), color.withOpacity(0.1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: isSelected ? 2.5 : 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: isSelected ? 10 : 4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? Colors.transparent : Colors.white,
          foregroundColor: color,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        onPressed: () => setState(() => filterStatus = label),
        icon: Icon(icon, size: 30),
        label: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: color,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}

class MemberAttendance {
  final int userId;
  final String lastName;
  final String firstName;
  final String middleName;
  final String barangayName;
  final String disabilityType; // <-- ADD THIS
  int present = 0;
  int late = 0;
  int absent = 0;
  int total = 0;

  MemberAttendance({
    required this.userId,
    required this.lastName,
    required this.firstName,
    required this.middleName,
    required this.barangayName,
    required this.disabilityType, // <-- ADD THIS
  });

  double get attendancePercent => (total > 0) ? (present / total) * 100 : 0;
  double get latePercent => (total > 0) ? (late / total) * 100 : 0;
  double get absentPercent => (total > 0) ? (absent / total) * 100 : 0;
}