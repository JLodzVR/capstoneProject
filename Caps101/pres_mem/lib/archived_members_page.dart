import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';

class ArchivedMembersPage extends StatefulWidget {
  const ArchivedMembersPage({Key? key}) : super(key: key);

  @override
  _ArchivedMembersPageState createState() => _ArchivedMembersPageState();
}

class _ArchivedMembersPageState extends State<ArchivedMembersPage> {
  List<Map<String, dynamic>> _archivedMembers = [];
  bool _isLoading = true;
  bool _isProcessing = false;
  String _searchQuery = '';
  String? _barangayName;
  final TextEditingController _searchController = TextEditingController();
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBarangayAndFetch();
  }

  Future<void> _loadBarangayAndFetch() async {
    final box = await Hive.openBox('user_session');
    _barangayName = box.get('barangayName');
    if (_barangayName != null && _barangayName!.isNotEmpty) {
      await _fetchArchivedMembers();
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Barangay name not found.';
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchArchivedMembers() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final response = await http.get(
        Uri.parse('http://localhost/pwd_system/get_archived_members.php?barangay_name=${Uri.encodeComponent(_barangayName!)}'),
      ).timeout(const Duration(seconds: 15));

      final data = json.decode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && data['status'] == 'success') {
        setState(() {
          _archivedMembers = List<Map<String, dynamic>>.from(data['members'] ?? []);
          _isLoading = false;
        });
      } else {
        throw Exception(data['message'] ?? 'Failed to load data');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load: ${e.toString().replaceAll('Exception: ', '')}';
      });
    }
  }

  Future<void> _unarchiveMember(int userId, String fullName) async {
    try {
      setState(() => _isProcessing = true);

      final response = await http.post(
        Uri.parse('http://localhost/pwd_system/unarchive_member.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user_id': userId}),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"$fullName" restored successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        await _fetchArchivedMembers();
      } else {
        throw Exception(data['message'] ?? 'Operation failed');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString().replaceAll('Exception: ', '')}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _showUnarchiveConfirmation(int userId, String fullName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Restoration'),
        content: Text('Return "$fullName" to active members?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            onPressed: _isProcessing
                ? null
                : () {
                    Navigator.pop(context);
                    _unarchiveMember(userId, fullName);
                  },
            child: _isProcessing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredMembers {
    return _archivedMembers.where((member) {
      final fullName = '${member['last_name'] ?? ''} ${member['first_name'] ?? ''} ${member['middle_name'] ?? ''}'.toLowerCase();
      final id = member['id']?.toString() ?? '';
      return fullName.contains(_searchQuery.toLowerCase()) || id.contains(_searchQuery);
    }).toList();
  }

  Widget _buildMemberList() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _fetchArchivedMembers,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_filteredMembers.isEmpty) {
      return Center(
        child: Text(
          _searchQuery.isEmpty
              ? 'No archived members found'
              : 'No results for "$_searchQuery"',
          style: TextStyle(color: Colors.grey.shade600),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchArchivedMembers,
      child: ListView.builder(
        itemCount: _filteredMembers.length,
        itemBuilder: (context, index) {
          final member = _filteredMembers[index];
          final fullName =
              '${member['last_name'] ?? ''}, ${member['first_name'] ?? ''} ${member['middle_name'] ?? ''}';

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.orange[100],
                child: Text(
                  (member['last_name']?.toString().substring(0, 1).toUpperCase() ?? '?'),
                  style: const TextStyle(color: Colors.orange),
                ),
              ),
              title: Text(fullName.trim().isEmpty ? 'Unnamed Member' : fullName),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ID: ${member['id']}'),
                  if (member['archived_at'] != null)
                    Text('Archived: ${member['archived_at']}', style: TextStyle(color: Colors.grey[600])),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.unarchive, color: Colors.blue),
                onPressed: () => _showUnarchiveConfirmation(member['id'], fullName),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Archived Members'),
        backgroundColor: const Color(0xFF2E7D32),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name or ID...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          Expanded(child: _buildMemberList()),
        ],
      ),
    );
  }
}
