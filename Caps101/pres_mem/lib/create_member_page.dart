import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart'; // ✅ ADD THIS

class CreateMemberPage extends StatefulWidget {
  const CreateMemberPage({super.key});

  @override
  State<CreateMemberPage> createState() => _CreateMemberPageState();
}

class _CreateMemberPageState extends State<CreateMemberPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _roleController = TextEditingController(text: 'member');

  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _middleNameController = TextEditingController();
  final TextEditingController _sexController = TextEditingController();
  final TextEditingController _birthdateController = TextEditingController();
  final TextEditingController _civilStatusController = TextEditingController();
  final TextEditingController _disabilityTypeController = TextEditingController();
  final TextEditingController _disabilityCauseController = TextEditingController();
  final TextEditingController _residenceAddressController = TextEditingController();
  final TextEditingController _contactDetailsController = TextEditingController();
  final TextEditingController _educationController = TextEditingController();
  final TextEditingController _employmentStatusController = TextEditingController();
  final TextEditingController _occupationController = TextEditingController();
  final TextEditingController _idRefController = TextEditingController();
  final TextEditingController _registrationDateController = TextEditingController();

  bool isLoading = false;
  String message = '';

  final List<String> sexOptions = ['Male', 'Female'];
  final List<String> civilStatusOptions = [
    'Single', 'Married', 'Widow/er', 'Separated', 'Cohabitation (Live-in)'
  ];
  final List<String> educationOptions = [
    'None', 'Kindergarten', 'Elementary', 'Junior High School', 'Senior High School',
    'College', 'Vocational', 'Post Graduate'
  ];
  final List<String> employmentOptions = ['Employed', 'Self-employed', 'Unemployed'];
  final List<String> disabilityTypeOptions = [
    'Deaf or Hard of Hearing', 'Intellectual Disability', 'Learning Disability',
    'Mental Disability', 'Physical Disability (Orthopedic)', 'Psychosocial Disability',
    'Speech and Language Impairment', 'Visual Disability', 'Cancer (RA11215)',
    'Rare Disease (RA10747)'
  ];
  final List<String> disabilityCauseOptions = [
    'Congenital / Inborn', 'Autism', 'ADHD', 'Cerebral Palsy', 'Down Syndrome',
    'Acquired', 'Chronic Illness', 'Injury'
  ];
  final List<String> occupationOptions = [
    'Managers', 'Professionals', 'Technicians and Associate Professionals',
    'Clerical Support Workers', 'Service and Sales Workers',
    'Skilled Agricultural, Forestry and Fishery Workers',
    'Craft and Related Trade Workers', 'Plant and Machine Operators and Assemblers',
    'Elementary Occupations', 'Armed Forces Occupations'
  ];

  Future<void> createMember() async {
    setState(() {
      isLoading = true;
      message = '';
    });

    var url = Uri.parse('http://localhost/pwd_system/create_member.php');

    try {
      // ✅ Get barangayName from Hive
      var box = await Hive.openBox('user_session');
      String barangayName = box.get('barangayName', defaultValue: '');

      final response = await http.post(url, body: {
        'email': _emailController.text,
        'password': _passwordController.text,
        'role': _roleController.text,
        'last_name': _lastNameController.text,
        'first_name': _firstNameController.text,
        'middle_name': _middleNameController.text,
        'sex': _sexController.text,
        'birthdate': _birthdateController.text,
        'civil_status': _civilStatusController.text,
        'disability_type': _disabilityTypeController.text,
        'disability_cause': _disabilityCauseController.text,
        'residence_address': _residenceAddressController.text,
        'contact_details': _contactDetailsController.text,
        'educational_attainment': _educationController.text,
        'employment_status': _employmentStatusController.text,
        'occupation': _occupationController.text,
        'id_reference_number': _idRefController.text,
        'registration_date': _registrationDateController.text,
        'barangay_name': barangayName, // ✅ ADDED THIS
      });

      final data = json.decode(response.body);
      setState(() {
        message = data['message'] ?? 'Something went wrong';
      });

      if (data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Member created successfully!'),
          backgroundColor: Colors.green,
        ));
        clearFields();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ));
      }
    } catch (e) {
      setState(() {
        message = 'Error: $e';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void clearFields() {
    _emailController.clear();
    _passwordController.clear();
    _lastNameController.clear();
    _firstNameController.clear();
    _middleNameController.clear();
    _sexController.clear();
    _birthdateController.clear();
    _civilStatusController.clear();
    _disabilityTypeController.clear();
    _disabilityCauseController.clear();
    _residenceAddressController.clear();
    _contactDetailsController.clear();
    _educationController.clear();
    _employmentStatusController.clear();
    _occupationController.clear();
    _idRefController.clear();
    _registrationDateController.clear();
  }

  void pickDate(TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      controller.text = picked.toIso8601String().split('T').first;
    }
  }

  Widget buildDropdownInput(String label, TextEditingController controller, List<String> options) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        suffixIcon: PopupMenuButton<String>(
          icon: const Icon(Icons.arrow_drop_down),
          onSelected: (String value) {
            controller.text = value;
          },
          itemBuilder: (BuildContext context) {
            return options.map<PopupMenuItem<String>>((String value) {
              return PopupMenuItem(child: Text(value), value: value);
            }).toList();
          },
        ),
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      ),
    );
  }

  Widget buildDateInput(String label, TextEditingController controller) {
    return GestureDetector(
      onTap: () => pickDate(controller),
      child: AbsorbPointer(
        child: buildInput(label, controller),
      ),
    );
  }

  Widget buildInput(String label, TextEditingController controller,
      {bool obscureText = false, bool readOnly = false}) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      readOnly: readOnly,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Container(
            width: 700,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black12)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Login Information', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                buildInput('Email', _emailController),
                const SizedBox(height: 12),
                buildInput('Password', _passwordController, obscureText: true),
                const SizedBox(height: 12),
                buildInput('Role', _roleController, readOnly: true),
                const SizedBox(height: 24),
                const Text('Personal Information', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: buildInput('Last Name', _lastNameController)),
                    const SizedBox(width: 16),
                    Expanded(child: buildInput('First Name', _firstNameController)),
                    const SizedBox(width: 16),
                    Expanded(child: buildInput('Middle Name', _middleNameController)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: buildDropdownInput('Sex', _sexController, sexOptions)),
                    const SizedBox(width: 16),
                    Expanded(child: buildDropdownInput('Civil Status', _civilStatusController, civilStatusOptions)),
                    const SizedBox(width: 16),
                    Expanded(child: buildDateInput('Birthdate (YYYY-MM-DD)', _birthdateController)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: buildDropdownInput('Type of Disability', _disabilityTypeController, disabilityTypeOptions)),
                    const SizedBox(width: 16),
                    Expanded(child: buildDropdownInput('Cause of Disability', _disabilityCauseController, disabilityCauseOptions)),
                  ],
                ),
                const SizedBox(height: 12),
                buildInput('Residence Address', _residenceAddressController),
                const SizedBox(height: 12),
                buildInput('Contact Details', _contactDetailsController),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: buildDropdownInput('Educational Attainment', _educationController, educationOptions)),
                    const SizedBox(width: 16),
                    Expanded(child: buildDropdownInput('Employment Status', _employmentStatusController, employmentOptions)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: buildDropdownInput('Occupation', _occupationController, occupationOptions)),
                    const SizedBox(width: 16),
                    Expanded(child: buildInput('ID Reference Number', _idRefController)),
                  ],
                ),
                const SizedBox(height: 12),
                buildDateInput('Date of Registration (YYYY-MM-DD)', _registrationDateController),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: isLoading ? null : createMember,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Create Member Account'),
                ),
                if (message.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      message,
                      style: TextStyle(
                        color: message.contains('success') ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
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
}
