import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';
import 'list_attended_page.dart';

class AnalyticsDetailsPage extends StatefulWidget {
  final int presidentId;
  final String barangayName;

  const AnalyticsDetailsPage({
    Key? key,
    required this.presidentId,
    required this.barangayName,
  }) : super(key: key);

  @override
  _AnalyticsDetailsPageState createState() => _AnalyticsDetailsPageState();
}

class _AnalyticsDetailsPageState extends State<AnalyticsDetailsPage> {
  Future<List<dynamic>> fetchAttendanceRecords() async {
    try {
      final response = await http.get(
        Uri.parse(
          'http://localhost/pwd_system/get_attendance_record.php?president_id=${widget.presidentId}&barangay_name=${Uri.encodeComponent(widget.barangayName)}',
        ),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load data');
      }
    } catch (e) {
      throw Exception('Error fetching data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Analytics Details',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green.shade600, Colors.green.shade900],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 6,
        shadowColor: Colors.green.shade300.withOpacity(0.4),
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: fetchAttendanceRecords(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                strokeWidth: 5,
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                '❌ Failed to load data\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                '📭 No records found.',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }

          final records = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: records.length,
            itemBuilder: (context, index) {
              final record = records[index];
              final int presentCount =
                  int.tryParse(record['present_count'].toString()) ?? 0;
              final int lateCount =
                  int.tryParse(record['late_count'].toString()) ?? 0;
              final int absentCount =
                  int.tryParse(record['absent_count'].toString()) ?? 0;
              final int total = presentCount + lateCount + absentCount;

              final presentPercent = total > 0 ? (presentCount / total) * 100 : 0.0;
              final latePercent = total > 0 ? (lateCount / total) * 100 : 0.0;
              final absentPercent = total > 0 ? (absentCount / total) * 100 : 0.0;

              return AnimatedScale(
                scale: 1.0,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOut,
                child: AnimatedOpacity(
                  opacity: 1.0,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeIn,
                  child: Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: LinearGradient(
                          colors: [Colors.white, Colors.grey.shade100],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              record['title'] ?? 'Untitled',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '📍 Place: ${record['place'] ?? 'N/A'}',
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '📅 Date: ${record['date'] ?? 'N/A'}',
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildStatRow(
                                      Icons.check_circle,
                                      Colors.green.shade600,
                                      "Present",
                                      presentCount,
                                      presentPercent,
                                    ),
                                    _buildStatRow(
                                      Icons.access_time,
                                      Colors.orange.shade600,
                                      "Late",
                                      lateCount,
                                      latePercent,
                                    ),
                                    _buildStatRow(
                                      Icons.cancel,
                                      Colors.red.shade600,
                                      "Absent",
                                      absentCount,
                                      absentPercent,
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  width: 150,
                                  height: 150,
                                  child: PieChart(
                                    PieChartData(
                                      sectionsSpace: 4,
                                      centerSpaceRadius: 35,
                                      sections: [
                                        PieChartSectionData(
                                          color: Colors.green.shade600,
                                          value: presentCount.toDouble(),
                                          title:
                                              "${presentPercent.toStringAsFixed(0)}%",
                                          radius: 55,
                                          titleStyle: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                          badgeWidget: _buildBadge("Present", Colors.green.shade600),
                                          badgePositionPercentageOffset: 1.2,
                                        ),
                                        PieChartSectionData(
                                          color: Colors.orange.shade600,
                                          value: lateCount.toDouble(),
                                          title:
                                              "${latePercent.toStringAsFixed(0)}%",
                                          radius: 55,
                                          titleStyle: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                          badgeWidget: _buildBadge("Late", Colors.orange.shade600),
                                          badgePositionPercentageOffset: 1.2,
                                        ),
                                        PieChartSectionData(
                                          color: Colors.red.shade600,
                                          value: absentCount.toDouble(),
                                          title:
                                              "${absentPercent.toStringAsFixed(0)}%",
                                          radius: 55,
                                          titleStyle: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                          badgeWidget: _buildBadge("Absent", Colors.red.shade600),
                                          badgePositionPercentageOffset: 1.2,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Align(
                              alignment: Alignment.centerRight,
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AttendedListPage(
                                        announcementId: int.parse(
                                            record['announcement_id'].toString()),
                                        title: record['title'],
                                      ),
                                    ),
                                  );
                                },
                                child: AnimatedScale(
                                  scale: 1.0,
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeInOut,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [Colors.green.shade600, Colors.green.shade900],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.green.shade300.withOpacity(0.4),
                                          blurRadius: 6,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 12,
                                        ),
                                        elevation: 0,
                                      ),
                                      onPressed: null, // Handled by GestureDetector
                                      icon: const Icon(Icons.visibility, size: 22),
                                      label: const Text(
                                        'View Attendance',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatRow(
      IconData icon, Color color, String label, int count, double percent) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.4)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            '$label: $count (${percent.toStringAsFixed(0)}%)',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}