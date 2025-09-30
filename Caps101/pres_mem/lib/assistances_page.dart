import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';

class AssistancesPage extends StatefulWidget {
  const AssistancesPage({Key? key}) : super(key: key);

  @override
  State<AssistancesPage> createState() => _AssistancesPageState();
}

class _AssistancesPageState extends State<AssistancesPage>
    with SingleTickerProviderStateMixin {
  List<dynamic> benefits = [];
  List<dynamic> privileges = [];
  List<dynamic> discounts = [];
  bool isLoading = true;
  String errorMessage = '';
  late TabController _tabController;

  // Show all flags
  bool showAllBenefits = false;
  bool showAllPrivileges = false;
  bool showAllDiscounts = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    fetchAssistances();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> fetchAssistances() async {
    try {
      final response = await http.get(
          Uri.parse('http://localhost/pwd_system/get_assistances.php'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          benefits = data['benefits'] ?? [];
          privileges = data['privileges'] ?? [];
          discounts = data['discounts'] ?? [];
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load data: ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: $e';
        isLoading = false;
      });
    }
  }

  Widget _buildCard(Map<String, dynamic> item, String type) {
    IconData icon;
    Color iconColor;
    String title = '';
    List<Widget> details = [];

    switch (type) {
      case 'benefit':
        icon = Icons.card_giftcard;
        iconColor = Colors.blue.shade700;
        title = item['name'] ?? 'Benefit';
        details = [
          if (item['program'] != null)
            _infoRow(Icons.business, "Program", item['program']),
          if (item['date_granted'] != null || item['date_expiry'] != null)
            _infoRow(Icons.date_range, "Coverage",
                "${item['date_granted'] ?? '-'} to ${item['date_expiry'] ?? '-'}"),
        ];
        break;
      case 'privilege':
        icon = Icons.star;
        iconColor = Colors.orange.shade700;
        title = item['name'] ?? 'Privilege';
        details = [
          if (item['description'] != null)
            _infoRow(Icons.info_outline, "Description", item['description']),
          if (item['validity_period'] != null)
            _infoRow(Icons.timelapse, "Validity", item['validity_period']),
        ];
        break;
      case 'discount':
        icon = Icons.local_offer;
        iconColor = Colors.green.shade700;
        title = item['name'] ?? 'Discount';
        details = [
          if (item['rate'] != null)
            _infoRow(Icons.percent, "Discount Rate", item['rate']),
          if (item['establishment'] != null)
            _infoRow(Icons.store, "Establishment", item['establishment']),
          if (item['date_of_transaction'] != null)
            _infoRow(Icons.calendar_today, "Date Availed", item['date_of_transaction']),
        ];
        break;
      default:
        icon = Icons.info;
        iconColor = Colors.grey;
        title = item['name'] ?? '';
    }

    String status = (item['status'] ?? 'inactive').toString();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.13),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      width: (MediaQuery.of(context).size.width - 56) / 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: iconColor.withOpacity(0.12),
                child: Icon(icon, color: iconColor, size: 26),
                radius: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...details,
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.bottomRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: status.toLowerCase() == 'active'
                    ? Colors.green.shade600
                    : Colors.red.shade400,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                status.toUpperCase(),
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade700),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.inter(fontSize: 14, color: Colors.black87),
                children: [
                  TextSpan(
                    text: "$label: ",
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(
                    text: value,
                    style: const TextStyle(fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardGrid(
      List<dynamic> items, String type, bool showAll, VoidCallback onSeeAll) {
    List<dynamic> displayedItems =
        showAll ? items : items.take(2).toList(); // show only first 2

    return Column(
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children:
              displayedItems.map((item) => _buildCard(item, type)).toList(),
        ),
        if (!showAll && items.length > 2) const SizedBox(height: 16),
        if (!showAll && items.length > 2)
          Center(
            child: ElevatedButton(
              onPressed: onSeeAll,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              ),
              child: Text('See All',
                  style: GoogleFonts.inter(
                      fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ),
      ],
    );
  }

  Widget _buildTabContent(List<dynamic> data, String type) {
    List<dynamic> activeItems = data
        .where(
            (e) => (e['status'] ?? '').toString().toLowerCase() == 'active')
        .toList();
    List<dynamic> inactiveItems = data
        .where(
            (e) => (e['status'] ?? '').toString().toLowerCase() != 'active')
        .toList();

    bool showAll = false;
    VoidCallback onSeeAll;

    switch (type) {
      case 'benefit':
        showAll = showAllBenefits;
        onSeeAll = () => setState(() => showAllBenefits = true);
        break;
      case 'privilege':
        showAll = showAllPrivileges;
        onSeeAll = () => setState(() => showAllPrivileges = true);
        break;
      case 'discount':
        showAll = showAllDiscounts;
        onSeeAll = () => setState(() => showAllDiscounts = true);
        break;
      default:
        onSeeAll = () {};
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (activeItems.isNotEmpty) ...[
            Text('Active',
                style: GoogleFonts.inter(
                    fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            _buildCardGrid(activeItems, type, showAll, onSeeAll),
          ],
          if (inactiveItems.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Inactive',
                style: GoogleFonts.inter(
                    fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            _buildCardGrid(inactiveItems, type, showAll, onSeeAll),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                strokeWidth: 5,
              ),
            )
          : errorMessage.isNotEmpty
              ? Center(
                  child: Text(
                    errorMessage,
                    style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.redAccent),
                  ),
                )
              : Column(
                  children: [
                    // Tabs
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: TabBar(
                        controller: _tabController,
                        labelColor: Colors.green.shade900,
                        unselectedLabelColor: Colors.grey.shade600,
                        indicatorColor: Colors.green.shade600,
                        indicatorWeight: 4,
                        labelStyle: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        tabs: const [
                          Tab(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.card_giftcard, size: 20),
                                SizedBox(width: 8),
                                Text('Benefits'),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.star, size: 20),
                                SizedBox(width: 8),
                                Text('Privileges'),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.local_offer, size: 20),
                                SizedBox(width: 8),
                                Text('Discounts'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildTabContent(benefits, 'benefit'),
                          _buildTabContent(privileges, 'privilege'),
                          _buildTabContent(discounts, 'discount'),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}
