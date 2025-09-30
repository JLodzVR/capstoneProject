import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ExportMembersPage extends StatefulWidget {
   const ExportMembersPage({Key? key}) : super(key: key);

  @override
  State<ExportMembersPage> createState() => _ExportMembersPageState();
}

class _ExportMembersPageState extends State<ExportMembersPage> {
  List<dynamic> members = [];

  @override
  void initState() {
    super.initState();
    fetchMembers();
  }

  Future<void> fetchMembers() async {
    final response = await http.get(Uri.parse('http://localhost/pwd_system/view_members.php'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['success'] == true) {
        setState(() {
          members = data['members'];
        });
      }
    }
  }

  Future<void> exportToPDF() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text('PWD Members List', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          pw.Table.fromTextArray(
            context: context,
            data: <List<String>>[
              ['Name', 'Disability Type', 'Phone', 'Barangay ID', 'Address'],
              ...members.map((m) => [
                m['name'] ?? '',
                m['disability_type'] ?? '',
                m['phone_number'] ?? '',
                m['barangay_id'].toString(),
                m['address'] ?? ''
              ])
            ],
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Export Members'),
        backgroundColor: const Color(0xFF2E7D32),
      ),
      body: Center(
        child: ElevatedButton.icon(
          onPressed: exportToPDF,
          icon: const Icon(Icons.picture_as_pdf),
          label: const Text('Export to PDF'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
        ),
      ),
    );
  }
}
