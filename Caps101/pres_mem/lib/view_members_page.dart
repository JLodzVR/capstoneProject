import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';

import 'archived_members_page.dart';
import 'member_profile_page.dart';

class ViewMembersPage extends StatefulWidget {
  const ViewMembersPage({Key? key}) : super(key: key);

  @override
  _ViewMembersPageState createState() => _ViewMembersPageState();
}

class _ViewMembersPageState extends State<ViewMembersPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> users = [];
  String searchQuery = '';
  String? barangayName;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadBarangayAndFetch();
  }

  Future<void> _loadBarangayAndFetch() async {
    var box = await Hive.openBox('user_session');
    barangayName = box.get('barangayName') ?? '';

    debugPrint('Loaded barangayName from Hive: $barangayName');
    await _fetchUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchUsers() async {
    if (barangayName == null || barangayName!.isEmpty) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(
          'http://localhost/pwd_system/get_member.php?barangay_name=${Uri.encodeComponent(barangayName!)}',
        ),
      );

      final data = json.decode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && data['status'] == 'success') {
        List<Map<String, dynamic>> allUsers =
            List<Map<String, dynamic>>.from(data['members'] ?? []);

        final filtered = allUsers
            .where((user) => (user['role'] ?? '').toString().toLowerCase() == 'member')
            .toList();

        setState(() {
          users = filtered;
          isLoading = false;
        });
      } else {
        throw Exception(data['message'] ?? 'Failed to load users.');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        users = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  List<Map<String, dynamic>> get _filteredUsers {
    return users.where((user) {
      final name = '${user['last_name'] ?? ''} ${user['first_name'] ?? ''} ${user['middle_name'] ?? ''}'.toLowerCase();
      return name.contains(searchQuery.toLowerCase());
    }).toList();
  }

  Future<void> _archiveUser(int userId) async {
    try {
      final response = await http.post(
        Uri.parse('http://localhost/pwd_system/archive_member.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user_id': userId}),
      );

      final data = json.decode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'User archived successfully')),
        );
        await _fetchUsers();
      } else {
        throw Exception(data['message'] ?? 'Archive failed');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Archive Error: ${e.toString()}')),
      );
    }
  }

  void _showConfirmationDialog(int userId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Archive'),
        content: const Text('Are you sure you want to archive this user?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
              _archiveUser(userId);
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.archive, size: 18),
                SizedBox(width: 6),
                Text('Archive'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Members'),
        backgroundColor: const Color(0xFF2E7D32),
        actions: [
          IconButton(
            icon: const Icon(Icons.archive_outlined),
            tooltip: 'Archived Members',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ArchivedMembersPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _fetchUsers,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search members...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => searchQuery = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: (value) => setState(() => searchQuery = value),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredUsers.isEmpty
                      ? Center(
                          child: Text(
                            searchQuery.isEmpty
                                ? 'No members available'
                                : 'No results for "$searchQuery"',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchUsers,
                          child: ListView.builder(
                            itemCount: _filteredUsers.length,
                            itemBuilder: (context, index) {
                              final user = _filteredUsers[index];
                              final fullName =
                                  '${user['last_name'] ?? ''}, ${user['first_name'] ?? ''} ${user['middle_name'] ?? ''}';

                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  leading: const CircleAvatar(child: Icon(Icons.person)),
                                  title: Text(fullName),
                                  subtitle: Text('ID: ${user['id']}'),
                                  trailing: Wrap(
                                    spacing: 8,
                                    children: [
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green.shade600,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 12),
                                        ),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => MemberProfilePage(member: user),
                                            ),
                                          );
                                        },
                                        child: const Text('Visit Profile'),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.archive),
                                        color: Colors.redAccent,
                                        onPressed: () => _showConfirmationDialog(user['id']),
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
      floatingActionButton: FloatingActionButton(
        onPressed: _fetchUsers,
        backgroundColor: Colors.green,
        tooltip: 'Refresh',
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }
}
