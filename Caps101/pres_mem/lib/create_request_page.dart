import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CreateRequestPage extends StatefulWidget {
  final String memberId; // Member ID from dashboard

  const CreateRequestPage({Key? key, required this.memberId}) : super(key: key);

  @override
  State<CreateRequestPage> createState() => _CreateRequestPageState();
}

class _CreateRequestPageState extends State<CreateRequestPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  String? requestType = "Medical Assistance";
  String? selectedCategory;
  String? selectedSubCategory;
  String? details;

  bool _isLoading = false;
  bool _isFetching = false;
  List<dynamic> _myRequests = [];
  final Map<int, bool> _expandedStates = {}; // Track expanded state for each request

  // ✅ Base URL (localhost for Chrome)
  final String baseUrl = "http://localhost/pwd_system";

  // Options
  final List<String> requestTypes = [
    "Medical Assistance",
    "Educational Assistance",
    "Equipment Support",
  ];

  final Map<String, List<String>> categoryOptions = {
    "Medical Assistance": ["Medicine", "Hospitalization", "Check-up", "Therapy"],
    "Educational Assistance": ["Tuition Fee", "School Supplies", "Allowance"],
    "Equipment Support": [
      "Wheelchair",
      "Crutches",
      "Hearing Aid",
      "Prosthesis",
      "Walker",
      "Cane"
    ],
  };

  final Map<String, List<String>> subCategoryOptions = {
    "Medical Assistance": [
      "Hypertension",
      "Diabetes",
      "Asthma",
      "Arthritis",
      "Cancer",
      "Heart Disease",
      "Others"
    ],
    "Educational Assistance": [
      "Elementary",
      "High School / Junior HS",
      "Senior High School",
      "College / University",
      "Vocational"
    ],
    "Equipment Support": [
      "Mobility Assistance",
      "Daily Living Support",
      "Hearing Support",
      "Vision Support",
      "Others"
    ],
  };

  final Map<String, List<String>> requirementsMap = {
    "Medical Assistance": [
      "Valid ID",
      "Doctor's Prescription (reseta)",
      "Medical Certificate (optional, depende sa case)",
    ],
    "Educational Assistance": [
      "Valid ID",
      "School ID",
      "Enrollment Form or Certificate of Registration (optional)",
    ],
    "Equipment Support": [
      "Valid ID",
      "Barangay Certificate (optional, para sa proof of residency/need)",
    ],
  };

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.forward();
    _fetchMyRequests();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _fetchMyRequests() async {
    setState(() {
      _isFetching = true;
    });

    try {
      var url = Uri.parse("$baseUrl/get_my_requests.php?user_id=${widget.memberId}");
      var response = await http.get(url);

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        print('API response:');
        print(data); // Debug print to check received data
        if (data["status"] == "success") {
          setState(() {
            _myRequests = data["data"];
            // Initialize expanded states
            for (int i = 0; i < _myRequests.length; i++) {
              _expandedStates[i] = false;
            }
          });
        } else {
          setState(() {
            _myRequests = [];
            _expandedStates.clear();
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching requests: $e");
    }

    setState(() {
      _isFetching = false;
    });
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    // Confirmation dialog
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Confirm Submission",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.black87),
        ),
        content: const Text(
          "Are you sure you want to submit this request?",
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              "Cancel",
              style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              "Confirm",
              style: TextStyle(fontSize: 16, color: Colors.green.shade700),
            ),
          ),
        ],
      ),
    );

    if (!confirm) return;

    setState(() {
      _isLoading = true;
    });

    try {
      var url = Uri.parse("$baseUrl/add_charity_request.php");
      var response = await http.post(url, body: {
        "user_id": widget.memberId,
        "request_type": requestType ?? "",
        "category": selectedCategory ?? "",
        "sub_category": selectedSubCategory ?? "",
        "details": details ?? "",
      });

      var data = json.decode(response.body);

      if (data["status"] == "error" && data["message"] != null) {
        String message = data["message"];
        // If limit reached, add next quarter info
        if (message.contains("one request per 4-month quarter")) {
          DateTime now = DateTime.now();
          int month = now.month;
          int year = now.year;
          int quarterStartMonth = month - ((month - 1) % 4);
          int nextQuarterMonth = quarterStartMonth + 4;
          int nextQuarterYear = year;
          if (nextQuarterMonth > 12) {
            nextQuarterMonth -= 12;
            nextQuarterYear += 1;
          }
          DateTime nextQuarterStart = DateTime(nextQuarterYear, nextQuarterMonth, 1);
          String nextQuarterStr = "${nextQuarterStart.year}-${nextQuarterStart.month.toString().padLeft(2, '0')}-01";
          message = "Sorry, you have already submitted a request for this quarter (4 months). You can only submit one request per quarter.\n\nYou may submit your next request starting: $nextQuarterStr.";
        }
        await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text(
              "Request Error",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.black87),
            ),
            content: Text(
              message,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  "OK",
                  style: TextStyle(fontSize: 16, color: Colors.green.shade700),
                ),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"] ?? "Unknown error"),
            backgroundColor: data["status"] == "success" ? Colors.green.shade700 : Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 3),
            elevation: 8,
          ),
        );
        if (data["status"] == "success") {
          setState(() {
            requestType = null;
            selectedCategory = null;
            selectedSubCategory = null;
            details = null;
          });
          _formKey.currentState!.reset();
          _fetchMyRequests(); // refresh list agad
        }
      }
    } catch (e) {
      debugPrint("Error submitting request: $e");
    }

    setState(() {
      _isLoading = false;
    });
  }

  Widget _buildAutocompleteField({
    required String label,
    required String? initialValue,
    required List<String> options,
    required Function(String) onSelected,
    required String? Function(String?) validator,
  }) {
    return AnimatedOpacity(
      opacity: 1.0,
      duration: const Duration(milliseconds: 500),
      child: AnimatedScale(
        scale: 1.0,
        duration: const Duration(milliseconds: 300),
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [Colors.white, Colors.grey.shade50],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Autocomplete<String>(
              initialValue: TextEditingValue(text: initialValue ?? ""),
              optionsBuilder: (TextEditingValue textEditingValue) {
                return options;
              },
              onSelected: onSelected,
              fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
                if (label == "Request Type" && (controller.text.isEmpty || controller.text != initialValue)) {
                  controller.text = initialValue ?? "";
                }
                return TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: InputDecoration(
                    labelText: label,
                    labelStyle: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600),
                    prefixIcon: Icon(
                      label == "Request Type"
                          ? Icons.category
                          : label == "Category"
                              ? Icons.list_alt
                              : Icons.details,
                      color: Colors.green.shade700,
                      size: 20,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.green.shade700, width: 2),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.red.shade700),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.red.shade700, width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  style: const TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.w500),
                  validator: validator,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRequestList() {
    if (_isFetching) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
          strokeWidth: 6,
          backgroundColor: Colors.grey,
        ),
      );
    }

    if (_myRequests.isEmpty) {
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [Colors.white, Colors.grey.shade50],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: const Center(
            child: Text(
              "No requests yet. Submit a new request above!",
              style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _myRequests.length,
      itemBuilder: (context, index) {
        var req = _myRequests[index];
        Color statusColor;
        IconData statusIcon;
        switch (req["status"]) {
          case "approved":
            statusColor = Colors.green.shade700;
            statusIcon = Icons.check_circle;
            break;
          case "rejected":
            statusColor = Colors.red.shade700;
            statusIcon = Icons.cancel;
            break;
          default:
            statusColor = Colors.orange.shade700;
            statusIcon = Icons.hourglass_empty;
        }
        bool isExpanded = _expandedStates[index] ?? false;

        return AnimatedOpacity(
          opacity: 1.0,
          duration: Duration(milliseconds: 500 + (index * 150)), // Staggered animation
          child: AnimatedSlide(
            offset: isExpanded ? Offset.zero : const Offset(0, 0.05),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: Card(
              margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 0),
              elevation: isExpanded ? 10 : 5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    colors: [
                      Colors.white,
                      statusColor.withOpacity(0.15),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: statusColor.withOpacity(0.3), width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: statusColor.withOpacity(0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () {
                      setState(() {
                        _expandedStates[index] = !isExpanded;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  req["request_type"],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 20,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: statusColor.withOpacity(0.5)),
                                ),
                                child: Row(
                                  children: [
                                    Icon(statusIcon, size: 18, color: statusColor),
                                    const SizedBox(width: 8),
                                    Text(
                                      req["status"].toUpperCase(),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: statusColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          AnimatedCrossFade(
                            duration: const Duration(milliseconds: 400),
                            crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                            firstChild: Row(
                              children: [
                                Text(
                                  "Tap to ${isExpanded ? 'collapse' : 'view'} details",
                                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  isExpanded ? Icons.expand_less : Icons.expand_more,
                                  color: Colors.grey.shade600,
                                  size: 20,
                                ),
                              ],
                            ),
                            secondChild: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.category, size: 18, color: Colors.grey.shade700),
                                    const SizedBox(width: 8),
                                    Text(
                                      "Category: ${req["category"]}",
                                      style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.details, size: 18, color: Colors.grey.shade700),
                                    const SizedBox(width: 8),
                                    Text(
                                      "Sub-Category: ${req["sub_category"]}",
                                      style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(Icons.description, size: 18, color: Colors.grey.shade700),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        "Details: ${req["details"]}",
                                        style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.calendar_today, size: 18, color: Colors.grey.shade700),
                                    const SizedBox(width: 8),
                                    Text(
                                      "Date: ${req["created_at"]}",
                                      style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
                                    ),
                                  ],
                                ),
                                if (req["status_detail"] != null) ...[
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Icon(Icons.info, size: 18, color: Colors.grey.shade700),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          "Status Details: ${req["status_detail"]}",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                if (req["status"] == "approved") ...[
                                  const SizedBox(height: 16),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade50,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: Colors.green.shade700, width: 2),
                                    ),
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(Icons.check_circle, color: Colors.green.shade700, size: 24),
                                            const SizedBox(width: 10),
                                            Text(
                                              "Approved! Please bring the following:",
                                              style: TextStyle(
                                                fontWeight: FontWeight.w700,
                                                color: Colors.green.shade700,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        if (req["remarks"] != null && req["remarks"].toString().isNotEmpty)
                                          Text(
                                            req["remarks"],
                                            style: const TextStyle(color: Colors.black87, fontSize: 15),
                                          ),
                                        if ((req["remarks"] == null || req["remarks"].toString().isEmpty) &&
                                            requirementsMap.containsKey(req["request_type"]))
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: requirementsMap[req["request_type"]]!
                                                .map((r) => Padding(
                                                      padding: const EdgeInsets.symmetric(vertical: 6),
                                                      child: Row(
                                                        children: [
                                                          Icon(Icons.circle, size: 10, color: Colors.green.shade700),
                                                          const SizedBox(width: 10),
                                                          Expanded(
                                                            child: Text(
                                                              r,
                                                              style: const TextStyle(fontSize: 15, color: Colors.black87),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ))
                                                .toList(),
                                          ),
                                        if (req["pickup_date"] != null && req["pickup_date"].toString().isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.only(top: 12),
                                            child: Row(
                                              children: [
                                                Icon(Icons.event, size: 18, color: Colors.blue.shade700),
                                                const SizedBox(width: 10),
                                                Text(
                                                  "Pickup Date: ${req["pickup_date"]}",
                                                  style: TextStyle(
                                                    color: Colors.blue.shade700,
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                                if (req["status"] == "rejected") ...[
                                  const SizedBox(height: 16),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade50,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: Colors.red.shade700, width: 2),
                                    ),
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        Icon(Icons.cancel, color: Colors.red.shade700, size: 24),
                                        const SizedBox(width: 10),
                                        Text(
                                          "Rejected by Admin",
                                          style: TextStyle(
                                            color: Colors.red.shade700,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          "Create Request",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green.shade700, Colors.green.shade900],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 8,
        shadowColor: Colors.green.shade400.withOpacity(0.5),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchMyRequests,
        color: Colors.green.shade700,
        backgroundColor: Colors.white,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24.0),
          child: SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          colors: [Colors.white, Colors.grey.shade100],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Submit a New Request",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 20),
                              _buildAutocompleteField(
                                label: "Request Type",
                                initialValue: requestType,
                                options: requestTypes,
                                onSelected: (val) {
                                  setState(() {
                                    requestType = val;
                                    selectedCategory = null;
                                    selectedSubCategory = null;
                                  });
                                },
                                validator: (val) => val == null || val.isEmpty ? "Please select a request type" : null,
                              ),
                              const SizedBox(height: 20),
                              if (requestType != null)
                                _buildAutocompleteField(
                                  label: "Category",
                                  initialValue: selectedCategory,
                                  options: categoryOptions[requestType!] ?? [],
                                  onSelected: (val) {
                                    setState(() {
                                      selectedCategory = val;
                                    });
                                  },
                                  validator: (val) => val == null || val.isEmpty ? "Please select a category" : null,
                                ),
                              const SizedBox(height: 20),
                              if (requestType != null)
                                _buildAutocompleteField(
                                  label: "Sub-Category / Details Type",
                                  initialValue: selectedSubCategory,
                                  options: subCategoryOptions[requestType!] ?? [],
                                  onSelected: (val) {
                                    setState(() {
                                      selectedSubCategory = val;
                                    });
                                  },
                                  validator: (val) => val == null || val.isEmpty ? "Please select a sub-category" : null,
                                ),
                              const SizedBox(height: 20),
                              Card(
                                elevation: 5,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    gradient: LinearGradient(
                                      colors: [Colors.white, Colors.grey.shade50],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                  child: TextFormField(
                                    decoration: InputDecoration(
                                      labelText: "Details / Notes",
                                      labelStyle: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600),
                                      prefixIcon: Icon(Icons.notes, color: Colors.green.shade700, size: 20),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide(color: Colors.grey.shade300),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide(color: Colors.grey.shade300),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide(color: Colors.green.shade700, width: 2),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide(color: Colors.red.shade700),
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide(color: Colors.red.shade700, width: 2),
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                      filled: true,
                                      fillColor: Colors.white,
                                    ),
                                    maxLines: 4,
                                    style: const TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.w500),
                                    onSaved: (value) => details = value,
                                    validator: (value) => value == null || value.isEmpty ? "Please enter details" : null,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: GestureDetector(
                                  onTap: _isLoading ? null : _submitRequest,
                                  child: AnimatedScale(
                                    scale: _isLoading ? 0.95 : 1.0,
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeInOut,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [Colors.green.shade700, Colors.green.shade900],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.green.shade400.withOpacity(0.5),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: ElevatedButton(
                                        onPressed: null,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          elevation: 0,
                                        ),
                                        child: _isLoading
                                            ? const CircularProgressIndicator(
                                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                                strokeWidth: 4,
                                              )
                                            : Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: const [
                                                  Icon(Icons.send, size: 20, color: Colors.white),
                                                  SizedBox(width: 8),
                                                  Text(
                                                    "Submit Request",
                                                    style: TextStyle(
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.w700,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ],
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
                  const SizedBox(height: 32),
                  Divider(color: Colors.grey.shade400, thickness: 2, indent: 20, endIndent: 20),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "My Requests",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.refresh, color: Colors.green.shade700),
                        onPressed: _fetchMyRequests,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildRequestList(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}