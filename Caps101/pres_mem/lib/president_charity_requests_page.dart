import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PresidentCharityRequestsPage extends StatefulWidget {
  final int presidentId;
  final String barangayName;

  const PresidentCharityRequestsPage({
    Key? key,
    required this.presidentId,
    required this.barangayName,
  }) : super(key: key);

  @override
  State<PresidentCharityRequestsPage> createState() => _PresidentCharityRequestsPageState();
}

class _PresidentCharityRequestsPageState extends State<PresidentCharityRequestsPage> {
  bool _isLoading = false;
  String? _errorMessage;
  List<dynamic> _requests = [];
  int _selectedTab = 0; // 0 = New, 1 = Approved, 2 = Rejected

  final String baseUrl = "http://localhost/pwd_system";

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      var url = Uri.parse("$baseUrl/get_president_charity_requests.php?president_id=${widget.presidentId}");
      var response = await http.get(url);
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        if (data["status"] == "success") {
          setState(() {
            _requests = data["data"];
          });
        } else {
          setState(() {
            _requests = [];
            _errorMessage = data["message"] ?? "Unknown error";
          });
        }
      } else {
        setState(() {
          _requests = [];
          _errorMessage = "Server error: ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        _requests = [];
        _errorMessage = "Error: $e";
      });
    }
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _endorseRequest(int requestId) async {
    setState(() {
      _isLoading = true;
    });
    try {
      var url = Uri.parse("$baseUrl/endorse_charity_request.php");
      var response = await http.post(url, body: {
        "request_id": requestId.toString(),
        "president_id": widget.presidentId.toString(),
      });
      var data = json.decode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(data["message"] ?? "Unknown error"),
          backgroundColor: data["status"] == "success" ? Colors.green : Colors.red,
        ),
      );
      if (data["status"] == "success") {
        _fetchRequests();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _rejectRequest(int requestId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirm Rejection"),
        content: const Text("Are you sure you want to reject this request?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Reject"),
          ),
        ],
      ),
    );
    if (!confirm) return;

    setState(() {
      _isLoading = true;
    });
    try {
      var url = Uri.parse("$baseUrl/reject_charity_request.php");
      var response = await http.post(url, body: {
        "request_id": requestId.toString(),
        "president_id": widget.presidentId.toString(),
      });
      var data = json.decode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(data["message"] ?? "Unknown error"),
          backgroundColor: data["status"] == "success" ? Colors.green : Colors.red,
        ),
      );
      if (data["status"] == "success") {
        _fetchRequests();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final newRequests = _requests.where((req) => req["status"] == "pending").toList();

    // Show ALL requests that were ever processed by president (endorsed or rejected_by_president or approved or rejected by admin)
    final processedByPresident = _requests.where((req) =>
      req["status"] == "endorsed" ||
      req["status"] == "rejected_by_president" ||
      req["status"] == "approved" ||
      req["status"] == "rejected"
    ).toList();

    final approvedRequests = _requests.where((req) => req["status"] == "approved").toList();
    final rejectedRequests = _requests.where((req) => req["status"] == "rejected").toList();

    return Scaffold(
      backgroundColor: Colors.green[50],
      floatingActionButton: FloatingActionButton(
        onPressed: _fetchRequests,
        backgroundColor: Colors.green,
        tooltip: 'Refresh',
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : _errorMessage != null
              ? Center(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                )
              : _requests.isEmpty
                  ? const Center(child: Text("No requests.", style: TextStyle(fontSize: 18, color: Colors.grey)))
                  : RefreshIndicator(
                      onRefresh: _fetchRequests,
                      color: Colors.green,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          // --- CUSTOM TABS (New, Approved, Rejected) ---
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.green.withOpacity(0.07),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                _summaryTab(
                                  label: "New Requests",
                                  count: newRequests.length,
                                  icon: Icons.fiber_new,
                                  selected: _selectedTab == 0,
                                  onTap: () => setState(() => _selectedTab = 0),
                                ),
                                const SizedBox(width: 16),
                                _summaryTab(
                                  label: "Approved by Admin",
                                  count: approvedRequests.length,
                                  icon: Icons.check_circle,
                                  selected: _selectedTab == 1,
                                  onTap: () => setState(() => _selectedTab = 1),
                                ),
                                const SizedBox(width: 16),
                                _summaryTab(
                                  label: "Rejected by Admin",
                                  count: rejectedRequests.length,
                                  icon: Icons.cancel,
                                  selected: _selectedTab == 2,
                                  onTap: () => setState(() => _selectedTab = 2),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // --- TAB CONTENTS ---
                          if (_selectedTab == 0) ...[
                            // NEW REQUESTS
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.withOpacity(0.06),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "New Requests",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: Colors.green,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (newRequests.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 32),
                                      child: Center(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.inbox, size: 60, color: Colors.green[200]),
                                            const SizedBox(height: 12),
                                            Text(
                                              "No new requests",
                                              style: TextStyle(
                                                color: Colors.green[700],
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            const Text(
                                              "New requests will appear here once available.",
                                              style: TextStyle(color: Colors.grey),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  else
                                    ...newRequests.map((req) => _buildRequestCard(req, true)).toList(),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),
                            // PROCESSED REQUESTS BY PRESIDENT (including those processed by admin)
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.withOpacity(0.06),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Processed Requests",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: Colors.green,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (processedByPresident.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      child: Center(
                                        child: Text(
                                          "No processed requests yet.",
                                          style: TextStyle(color: Colors.grey, fontSize: 16),
                                        ),
                                      ),
                                    )
                                  else
                                    ...processedByPresident.map((req) => _buildRequestCard(req, false)).toList(),
                                ],
                              ),
                            ),
                          ] else if (_selectedTab == 1) ...[
                            // APPROVED BY ADMIN
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.withOpacity(0.06),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Approved by Admin",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: Colors.green,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (approvedRequests.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 32),
                                      child: Center(
                                        child: Text(
                                          "No requests approved by admin.",
                                          style: TextStyle(color: Colors.grey[700], fontSize: 16),
                                        ),
                                      ),
                                    )
                                  else
                                    ...approvedRequests.map((req) => _buildRequestCard(req, false)).toList(),
                                ],
                              ),
                            ),
                          ] else ...[
                            // REJECTED BY ADMIN
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.withOpacity(0.06),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Rejected by Admin",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: Colors.green,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (rejectedRequests.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 32),
                                      child: Center(
                                        child: Text(
                                          "No requests rejected by admin.",
                                          style: TextStyle(color: Colors.grey[700], fontSize: 16),
                                        ),
                                      ),
                                    )
                                  else
                                    ...rejectedRequests.map((req) => _buildRequestCard(req, false)).toList(),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
    );
  }

  // --- Custom Summary Tab Widget (with count and icon) ---
  Widget _summaryTab({
    required String label,
    required int count,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 170,
        height: 110,
        margin: const EdgeInsets.only(right: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? Colors.green : Colors.grey.shade300,
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(selected ? 0.12 : 0.05),
              blurRadius: selected ? 16 : 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.green,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Icon(icon, color: Colors.green, size: 32),
            const SizedBox(height: 6),
            Text(
              "$count Requests",
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard(dynamic req, bool isPending) {
    Color statusColor;
    String statusLabel;
    if (req["status"] == "pending") {
      statusColor = Colors.orange;
      statusLabel = "Pending";
    } else if (req["status"] == "endorsed") {
      statusColor = Colors.blue;
      statusLabel = "Endorsed by President";
    } else if (req["status"] == "rejected_by_president") {
      statusColor = Colors.red;
      statusLabel = "Rejected by President";
    } else if (req["status"] == "approved") {
      statusColor = Colors.green;
      statusLabel = "Approved by Admin";
    } else if (req["status"] == "rejected") {
      statusColor = Colors.red;
      statusLabel = "Rejected by Admin";
    } else {
      statusColor = Colors.grey;
      statusLabel = req["status"].toString().toUpperCase();
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        color: Colors.green[50],
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: statusColor.withOpacity(0.15),
                    child: Icon(Icons.assignment, color: statusColor, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "${req["request_type"]} - ${req["category"]}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 19,
                        color: Colors.green[900],
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Divider(color: Colors.green[100], thickness: 1),
              const SizedBox(height: 8),
              // Info
              Row(
                children: [
                  const Icon(Icons.person, color: Colors.green, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      "Requested by: ${req["member_name"] ?? "Unknown"}",
                      style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.green, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      "Details: ${req["details"]}",
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.calendar_today, color: Colors.green, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    "Date: ${req["created_at"]}",
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
              if (req["status_detail"] != null && req["status_detail"].toString().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(req["status_detail"], style: const TextStyle(color: Colors.blueGrey)),
                ),
              if (req["remarks"] != null && req["remarks"].toString().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text("Remarks: ${req["remarks"]}", style: const TextStyle(color: Colors.deepPurple)),
                ),
              const SizedBox(height: 10),
              // Member Info Expansion
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade100, width: 1),
                ),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                  title: Row(
                    children: [
                      Icon(Icons.info, color: Colors.green[700]),
                      const SizedBox(width: 8),
                      const Text("Member Information", style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _infoRow("Full Name", req["full_name"]),
                          _infoRow("Sex", req["sex"]),
                          _infoRow("Birthdate", req["birthdate"]),
                          _infoRow("Civil Status", req["civil_status"]),
                          _infoRow("Disability Type", req["disability_type"]),
                          _infoRow("Disability Cause", req["disability_cause"]),
                          _infoRow("Residence Address", req["residence_address"]),
                          _infoRow("Contact Details", req["contact_details"]),
                          _infoRow("Educational Attainment", req["educational_attainment"]),
                          _infoRow("Employment Status", req["employment_status"]),
                          _infoRow("Occupation", req["occupation"]),
                          _infoRow("Barangay", req["barangay_name"]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (isPending)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _endorseRequest(req["id"]),
                          icon: const Icon(Icons.check_circle),
                          label: const Text("Endorse"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _rejectRequest(req["id"]),
                          icon: const Icon(Icons.cancel),
                          label: const Text("Reject"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                          ),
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
  }

  Widget _infoRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text("$label:", style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.green, fontSize: 15)),
          ),
          Expanded(
            child: Text(
              value?.toString() ?? "",
              style: const TextStyle(color: Colors.black87, fontSize: 15, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }
}