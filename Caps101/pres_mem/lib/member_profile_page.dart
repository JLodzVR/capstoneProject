import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MemberProfilePage extends StatefulWidget {
  final Map<String, dynamic> member;
  const MemberProfilePage({Key? key, required this.member}) : super(key: key);

  @override
  _MemberProfilePageState createState() => _MemberProfilePageState();
}

class _MemberProfilePageState extends State<MemberProfilePage> {
  bool isEditing = false;
  late Map<String, TextEditingController> controllers;

  @override
  void initState() {
    super.initState();
    controllers = {
      for (var entry in widget.member.entries)
        if (entry.key != 'id' && entry.value != null)
          entry.key: TextEditingController(text: entry.value.toString())
    };
  }

  @override
  void dispose() {
    for (var controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> updateMember() async {
    final url = Uri.parse('http://localhost/pwd_system/update_member_profile.php');

    final response = await http.post(url, body: {
      'id': widget.member['id'].toString(),
      ...controllers.map((key, value) => MapEntry(key, value.text)),
    });

    if (response.statusCode == 200) {
      final result = json.decode(response.body);
      if (result['status'] == 'success') {
        setState(() => isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message']), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message']), backgroundColor: Colors.red),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Server error'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _confirmSave() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save Changes?'),
        content: const Text('Are you sure you want to save your changes?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );

    if (confirmed == true) {
      updateMember();
    }
  }

  @override
  Widget build(BuildContext context) {
    final fullName =
        '${controllers['first_name']?.text ?? ''} ${controllers['middle_name']?.text ?? ''} ${controllers['last_name']?.text ?? ''}';

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Member Profile' : 'Member Profile'),
        backgroundColor: const Color(0xFF2E7D32),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.green[100],
                  child: const Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  fullName.trim(),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          buildSection('👤 Personal Information', [
            'birthdate',
            'sex',
            'civil_status',
            'disability_type',
            'disability_cause',
            'residence_address',
            'contact_details',
          ]),
          buildSection('📘 Additional Information', [
            'educational_attainment',
            'employment_status',
            'occupation',
            'id_reference_number',
            'registration_date',
            'email',
            'role',
          ]),
          const SizedBox(height: 80), // for floating button space
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isEditing ? _confirmSave : () => setState(() => isEditing = true),
        icon: Icon(isEditing ? Icons.check : Icons.edit),
        label: Text(isEditing ? 'Save' : 'Edit'),
        backgroundColor: isEditing ? Colors.green : Colors.blueGrey,
        tooltip: isEditing ? 'Save Changes' : 'Edit Profile',
      ),
    );
  }

  Widget buildSection(String title, List<String> fields) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
          ),
          const SizedBox(height: 10),
          const Divider(thickness: 1),
          const SizedBox(height: 10),
          ...fields.map((key) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: TextFormField(
                  controller: controllers[key],
                  readOnly: !isEditing,
                  maxLines: key.contains('address') ? 2 : 1,
                  decoration: InputDecoration(
                    labelText: toLabel(key),
                    prefixIcon: Icon(_getFieldIcon(key)),
                    filled: true,
                    fillColor: isEditing ? Colors.white : Colors.grey[100],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              )),
        ]),
      ),
    );
  }

  String toLabel(String key) {
    return key
        .split('_')
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ')
        .replaceAll('Id', 'ID')
        .replaceAll('Reference Number', 'Reference #');
  }

  IconData _getFieldIcon(String key) {
    switch (key) {
      case 'birthdate':
        return Icons.calendar_today;
      case 'sex':
        return Icons.person_outline;
      case 'civil_status':
        return Icons.family_restroom;
      case 'disability_type':
        return Icons.accessibility;
      case 'disability_cause':
        return Icons.healing;
      case 'residence_address':
        return Icons.home;
      case 'contact_details':
        return Icons.phone;
      case 'educational_attainment':
        return Icons.school;
      case 'employment_status':
        return Icons.work;
      case 'occupation':
        return Icons.badge;
      case 'id_reference_number':
        return Icons.confirmation_number;
      case 'registration_date':
        return Icons.date_range;
      case 'email':
        return Icons.email;
      case 'role':
        return Icons.admin_panel_settings;
      default:
        return Icons.info_outline;
    }
  }
}
