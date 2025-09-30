import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'login_page.dart';
import 'assistances_page.dart';
import 'create_request_page.dart';

class MemberDashboard extends StatefulWidget {
  final int memberId;
  final String name;

  const MemberDashboard({
    Key? key,
    required this.memberId,
    required this.name,
  }) : super(key: key);

  @override
  State<MemberDashboard> createState() => _MemberDashboardState();
}

class _MemberDashboardState extends State<MemberDashboard>
    with SingleTickerProviderStateMixin {
  List<dynamic> presidentAnnouncements = [];
  List<dynamic> adminAnnouncements = [];
  int unviewedPresidentCount = 0;
  int unviewedAdminCount = 0;
  bool isPresidentLoading = true;
  bool isAdminLoading = true;
  bool showProfile = false;
  bool showAllPresident = false;
  bool showAllAdmin = false;
  Map<String, dynamic> userProfile = {};
  bool isUploading = false;
  String? barangayName;
  String? fullName;
  String? fetchError;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;
  dynamic _currentlySpeakingAnnouncement;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();

    // Initialize Hive data for sidebar header
    _loadUserSession();

    // TTS event handlers
    _flutterTts.setCompletionHandler(() {
      setState(() {
        _isSpeaking = false;
        _currentlySpeakingAnnouncement = null;
      });
    });
    _flutterTts.setCancelHandler(() {
      setState(() {
        _isSpeaking = false;
        _currentlySpeakingAnnouncement = null;
      });
    });
    _flutterTts.setErrorHandler((msg) {
      setState(() {
        _isSpeaking = false;
        _currentlySpeakingAnnouncement = null;
      });
    });

    fetchAnnouncements();
    fetchAdminAnnouncements();
    fetchUserProfile();
  }

  Future<void> _loadUserSession() async {
    final box = await Hive.openBox('user_session');
    setState(() {
      barangayName = box.get('barangayName') ?? 'Not provided';
      fullName = userProfile.isNotEmpty
          ? '${userProfile['first_name'] ?? ''} ${userProfile['middle_name'] ?? ''} ${userProfile['last_name'] ?? ''}'.trim()
          : widget.name;
      print('barangayName from Hive: $barangayName');
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  Future<void> fetchAnnouncements() async {
    try {
      final box = await Hive.openBox('user_session');
      String? barangayName = box.get('barangayName');
      Set<int> viewedAnnouncements = (box.get('viewedAnnouncements', defaultValue: []) as List<dynamic>?)?.cast<int>().toSet() ?? {};

      if (barangayName == null || barangayName.isEmpty) {
        print('No barangayName found in Hive');
        setState(() {
          isPresidentLoading = false;
          presidentAnnouncements = [];
          unviewedPresidentCount = 0;
          fetchError = 'No barangay name found. Please log in again.';
        });
        return;
      }

      final response = await http.get(
        Uri.parse('http://192.168.100.236/pwd_system/get_announcements.php?barangay_name=$barangayName'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        print('President announcements response: $data');
        setState(() {
          // Relaxed filtering: show all if no president announcements
          presidentAnnouncements = data.where((ann) => (ann['created_by']?.toString().toLowerCase() ?? '') == 'president').toList();
          if (presidentAnnouncements.isEmpty) {
            print('No president announcements found, showing all.');
            presidentAnnouncements = data;
          }
          unviewedPresidentCount = presidentAnnouncements.where((ann) => !viewedAnnouncements.contains(int.parse(ann['id'].toString()))).length;
          isPresidentLoading = false;
          fetchError = null;
        });
        print('Filtered presidentAnnouncements: $presidentAnnouncements');
      } else {
        print('Failed to fetch president announcements: Status ${response.statusCode}');
        setState(() {
          isPresidentLoading = false;
          presidentAnnouncements = [];
          unviewedPresidentCount = 0;
          fetchError = 'Failed to load president announcements: Status ${response.statusCode}';
        });
      }
    } catch (e) {
      print('Error fetching president announcements: $e');
      setState(() {
        isPresidentLoading = false;
        presidentAnnouncements = [];
        unviewedPresidentCount = 0;
        fetchError = 'Error fetching president announcements: $e';
      });
    }
  }

  Future<void> fetchAdminAnnouncements() async {
    try {
      final box = await Hive.openBox('user_session');
      Set<int> viewedAnnouncements = (box.get('viewedAnnouncements', defaultValue: []) as List<dynamic>?)?.cast<int>().toSet() ?? {};

      final response = await http.get(
        Uri.parse('http://192.168.100.236/pwd_system/admin_get_announcements.php'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> result = json.decode(response.body);
        print('Raw admin announcements response: ${result['data']}');
        final List<dynamic> rawAnnouncements = result['data'] ?? [];
        setState(() {
          adminAnnouncements = rawAnnouncements.where((ann) {
            final targetAudience = (ann['target_audience'] ?? '').toString().trim().toLowerCase();
            final isValid = targetAudience == 'all' || targetAudience == 'members';
            print('Processing announcement ID: ${ann['id']}, Target Audience: "$targetAudience", Included: $isValid');
            return isValid;
          }).toList();
          if (adminAnnouncements.isEmpty) {
            print('No admin announcements found, showing all.');
            adminAnnouncements = rawAnnouncements;
          }
          unviewedAdminCount = adminAnnouncements.where((ann) => !viewedAnnouncements.contains(int.parse(ann['id'].toString()))).length;
          isAdminLoading = false;
          fetchError = null;
        });
        print('Filtered adminAnnouncements: $adminAnnouncements');
        print('Admin announcements count: ${adminAnnouncements.length}');
      } else {
        print('Failed to fetch admin announcements: Status ${response.statusCode}');
        setState(() {
          adminAnnouncements = [];
          unviewedAdminCount = 0;
          isAdminLoading = false;
          fetchError = 'Failed to load admin announcements: Status ${response.statusCode}';
        });
      }
    } catch (e) {
      print('Error fetching admin announcements: $e');
      setState(() {
        adminAnnouncements = [];
        unviewedAdminCount = 0;
        isAdminLoading = false;
        fetchError = 'Error fetching admin announcements: $e';
      });
    }
  }

  Future<void> markAnnouncementAsViewed(int announcementId) async {
    final box = await Hive.openBox('user_session');
    Set<int> viewedAnnouncements = (box.get('viewedAnnouncements', defaultValue: []) as List<dynamic>?)?.cast<int>().toSet() ?? {};
    viewedAnnouncements.add(announcementId);
    await box.put('viewedAnnouncements', viewedAnnouncements.toList());
    setState(() {
      unviewedPresidentCount = presidentAnnouncements.where((ann) => !viewedAnnouncements.contains(int.parse(ann['id'].toString()))).length;
      unviewedAdminCount = adminAnnouncements.where((ann) => !viewedAnnouncements.contains(int.parse(ann['id'].toString()))).length;
    });
  }

  Future<void> fetchUserProfile() async {
    try {
      final box = await Hive.openBox('user_session');
      String? email = box.get('userEmail');
      // Fallback: try to get from widget if Hive is empty
      if (email == null || email.isEmpty) {
        email = widget.name.contains('@') ? widget.name : null;
      }
      if (email == null) {
        print('No email found in Hive or widget');
        setState(() {
          isPresidentLoading = false;
          userProfile = {};
          fetchError = 'No email found. Please log in again.';
        });
        return;
      }

      final response = await http.get(
        Uri.parse('http://192.168.100.236/pwd_system/get_member_profile.php?email=$email'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        print('Profile response: $result');
        if (result['status'] == 'success' && result['data'] != null) {
          setState(() {
            userProfile = result['data'];
            fullName = '${userProfile['first_name'] ?? ''} ${userProfile['middle_name'] ?? ''} ${userProfile['last_name'] ?? ''}'.trim();
            isPresidentLoading = false;
            fetchError = null;
          });
        } else {
          setState(() {
            isPresidentLoading = false;
            userProfile = {};
            fetchError = 'Failed to load profile: ${result['message']}';
          });
        }
      } else {
        print('Failed to fetch profile: Status ${response.statusCode}');
        setState(() {
          isPresidentLoading = false;
          userProfile = {};
          fetchError = 'Server error while fetching profile: Status ${response.statusCode}';
        });
      }
    } catch (e) {
      print('Error fetching profile: $e');
      setState(() {
        isPresidentLoading = false;
        userProfile = {};
        fetchError = 'Error fetching profile: $e';
      });
    }
  }

  Future<void> pickAndUploadImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      bool confirm = await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text(
            'Confirm Upload',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87),
          ),
          content: const Text(
            'Do you want to upload this photo as your profile picture?',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'Cancel',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                'Upload',
                style: TextStyle(fontSize: 14, color: Colors.green.shade600),
              ),
            ),
          ],
        ),
      );

      if (confirm == true) {
        await uploadProfilePicture(pickedFile);
      }
    }
  }

  Future<void> uploadProfilePicture(XFile pickedFile) async {
    setState(() => isUploading = true);
    try {
      final box = await Hive.openBox('user_session');
      String? email = box.get('userEmail');

      var uri = Uri.parse('http://192.168.100.236/pwd_system/upload_profile_picture.php');
      var request = http.MultipartRequest('POST', uri)
        ..fields['email'] = email!;

      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        request.files.add(http.MultipartFile.fromBytes(
          'profile_picture',
          bytes,
          filename: pickedFile.name,
        ));
      } else {
        // MOBILE/DESKTOP: use fromPath
        request.files.add(await http.MultipartFile.fromPath(
          'profile_picture',
          pickedFile.path,
        ));
      }

      var response = await request.send().timeout(const Duration(seconds: 10));
      setState(() => isUploading = false);

      if (response.statusCode == 200) {
        var responseBody = await response.stream.bytesToString();
        var result = json.decode(responseBody);

        if (result['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Profile picture uploaded successfully.'),
              backgroundColor: Colors.green.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              margin: const EdgeInsets.all(12),
            ),
          );
          fetchUserProfile();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Upload failed: ${result['message']}'),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              margin: const EdgeInsets.all(12),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload image: Status ${response.statusCode}'),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            margin: const EdgeInsets.all(12),
          ),
        );
      }
    } catch (e) {
      setState(() => isUploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error uploading image: $e'),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(12),
        ),
      );
    }
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text(
            'Confirm Logout',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87),
          ),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
            ),
            TextButton(
              onPressed: () async {
                var box = await Hive.openBox('user_session');
                await box.clear();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                );
              },
              child: Text(
                'Logout',
                style: TextStyle(fontSize: 14, color: Colors.red.shade600),
              ),
            ),
          ],
        );
      },
    );
  }

  String getStatus(String? startTime, String? endTime) {
    if (startTime == null || startTime.isEmpty || endTime == null || endTime.isEmpty) return 'Unknown';
    try {
      final now = DateTime.now();
      final start = DateTime.parse(startTime);
      final end = DateTime.parse(endTime);

      if (now.isBefore(start)) return 'Upcoming';
      if (now.isAfter(end)) return 'Ended';
      return 'Ongoing';
    } catch (e) {
      print('Error parsing dates: $e');
      return 'Unknown';
    }
  }

  Future<void> _speakAnnouncement(dynamic ann) async {
    if (_isSpeaking && _currentlySpeakingAnnouncement == ann) return;

    if (_isSpeaking) {
      await _flutterTts.stop();
    }

    setState(() {
      _isSpeaking = true;
      _currentlySpeakingAnnouncement = ann;
    });

    await markAnnouncementAsViewed(int.parse(ann['id'].toString()));

    try {
      await _flutterTts.speak("Title: ${ann['title']}");
      await _waitForCompletion();
      await Future.delayed(const Duration(milliseconds: 500));

      await _flutterTts.speak("Place: ${ann['place'] ?? ann['location'] ?? 'Not specified'}");
      await _waitForCompletion();
      await Future.delayed(const Duration(milliseconds: 500));

      if (ann['start_time'] != null && ann['start_time'].isNotEmpty) {
        String startFormatted = DateFormat.yMMMd().add_jm().format(DateTime.parse(ann['start_time']));
        await _flutterTts.speak("Start time: $startFormatted");
        await _waitForCompletion();
        await Future.delayed(const Duration(milliseconds: 500));
      }

      if (ann['end_time'] != null && ann['end_time'].isNotEmpty) {
        String endFormatted = DateFormat.yMMMd().add_jm().format(DateTime.parse(ann['end_time']));
        await _flutterTts.speak("End time: $endFormatted");
        await _waitForCompletion();
      }
    } catch (e) {
      print('Error speaking announcement: $e');
    }

    setState(() {
      _isSpeaking = false;
      _currentlySpeakingAnnouncement = null;
    });
  }

  Future<void> _waitForCompletion() {
    final completer = Completer<void>();
    _flutterTts.setCompletionHandler(() {
      if (!completer.isCompleted) completer.complete();
    });
    _flutterTts.setCancelHandler(() {
      if (!completer.isCompleted) completer.complete();
    });
    _flutterTts.setErrorHandler((_) {
      if (!completer.isCompleted) completer.complete();
    });
    return completer.future;
  }

  Widget profileSection() {
    print('userProfile: $userProfile');

    return SlideTransition(
      position: _slideAnimation,
      child: Card(
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [Colors.white, Colors.grey.shade50],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.shade200.withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          CircleAvatar(
                            radius: 70,
                            backgroundColor: Colors.grey.shade300,
                            backgroundImage: userProfile['profile_picture'] != null &&
                                    userProfile['profile_picture'].toString().isNotEmpty
                                ? NetworkImage(
                                    'http://192.168.100.236/pwd_system/${userProfile['profile_picture']}?v=${DateTime.now().millisecondsSinceEpoch}')
                                : null,
                            child: userProfile['profile_picture'] == null ||
                                    userProfile['profile_picture'].toString().isEmpty
                                ? const Icon(Icons.person, size: 70, color: Colors.white)
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: pickAndUploadImage,
                              child: CircleAvatar(
                                backgroundColor: Colors.green.shade600,
                                radius: 22,
                                child: const Icon(Icons.edit, size: 22, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${userProfile['first_name'] ?? ''} ${userProfile['middle_name'] ?? ''} ${userProfile['last_name'] ?? ''}'.trim(),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      userProfile['role'] ?? 'Member',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                if (isUploading)
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: LinearProgressIndicator(
                      backgroundColor: Colors.green.shade100,
                      color: Colors.green.shade600,
                    ),
                  ),
                const SizedBox(height: 24),
                Divider(color: Colors.grey.shade300, thickness: 2),
                const SizedBox(height: 16),
                if (userProfile.isEmpty)
                  const Text(
                    'No profile data available',
                    style: TextStyle(fontSize: 16, color: Colors.red),
                    textAlign: TextAlign.center,
                  )
                else ...[
                  _buildExpansionSection(
                    title: 'Personal Details',
                    icon: Icons.person,
                    children: [
                      _buildInfoRow(
                        icon: Icons.person,
                        label: 'First Name',
                        value: userProfile['first_name'] ?? 'Not provided',
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        icon: Icons.person,
                        label: 'Middle Name',
                        value: userProfile['middle_name'] ?? 'Not provided',
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        icon: Icons.person,
                        label: 'Last Name',
                        value: userProfile['last_name'] ?? 'Not provided',
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        icon: Icons.person_outline,
                        label: 'Sex',
                        value: userProfile['sex'] ?? 'Not provided',
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        icon: Icons.cake,
                        label: 'Birthdate',
                        value: userProfile['birthdate'] != null
                            ? DateFormat.yMMMd().format(DateTime.parse(userProfile['birthdate']))
                            : 'Not provided',
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        icon: Icons.favorite,
                        label: 'Civil Status',
                        value: userProfile['civil_status'] ?? 'Not provided',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildExpansionSection(
                    title: 'Contact Information',
                    icon: Icons.contact_mail,
                    children: [
                      _buildInfoRow(
                        icon: Icons.email,
                        label: 'Email',
                        value: userProfile['email'] ?? 'Not provided',
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        icon: Icons.phone,
                        label: 'Contact Number',
                        value: userProfile['contact_details'] ?? 'Not provided',
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        icon: Icons.location_on,
                        label: 'Address',
                        value: userProfile['residence_address'] ?? 'Not provided',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildExpansionSection(
                    title: 'Disability Information',
                    icon: Icons.accessibility,
                    children: [
                      _buildInfoRow(
                        icon: Icons.accessibility,
                        label: 'Disability Type',
                        value: userProfile['disability_type'] ?? 'Not provided',
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        icon: Icons.info,
                        label: 'Disability Cause',
                        value: userProfile['disability_cause'] ?? 'Not provided',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildExpansionSection(
                    title: 'Employment Details',
                    icon: Icons.work,
                    children: [
                      _buildInfoRow(
                        icon: Icons.school,
                        label: 'Educational Attainment',
                        value: userProfile['educational_attainment'] ?? 'Not provided',
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        icon: Icons.work,
                        label: 'Employment Status',
                        value: userProfile['employment_status'] ?? 'Not provided',
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        icon: Icons.work_outline,
                        label: 'Occupation',
                        value: userProfile['occupation'] ?? 'Not provided',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildExpansionSection(
                    title: 'Registration Details',
                    icon: Icons.badge,
                    children: [
                      _buildInfoRow(
                        icon: Icons.badge,
                        label: 'ID Reference Number',
                        value: userProfile['id_reference_number'] ?? 'Not provided',
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        icon: Icons.date_range,
                        label: 'Registration Date',
                        value: userProfile['registration_date'] != null
                            ? DateFormat.yMMMd().format(DateTime.parse(userProfile['registration_date']))
                            : 'Not provided',
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpansionSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.green.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ExpansionTile(
          leading: Icon(icon, color: Colors.green.shade600, size: 28),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          iconColor: Colors.green.shade600,
          collapsedIconColor: Colors.grey.shade600,
          childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: children.map((child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: child,
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildInfoRow({required IconData icon, required String label, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.green.shade600, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget announcementCard(dynamic ann, bool isPresidentTab) {
    final status = getStatus(ann['start_time'], ann['end_time']);
    final color = status == 'Ongoing'
        ? Colors.orange.shade600
        : status == 'Ended'
            ? Colors.red.shade600
            : Colors.green.shade600;

    final box = Hive.box('user_session');
    Set<int> viewedAnnouncements = (box.get('viewedAnnouncements', defaultValue: []) as List<dynamic>?)?.cast<int>().toSet() ?? {};
    bool isUnviewed = !viewedAnnouncements.contains(int.parse(ann['id'].toString()));

    return SlideTransition(
      position: _slideAnimation,
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [Colors.white, Colors.grey.shade50],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ann['title'] ?? 'No Title',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 20, color: Colors.grey.shade600),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Place: ${ann['place'] ?? ann['location'] ?? 'Not specified'}",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (ann['start_time'] != null && ann['start_time'].isNotEmpty)
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 20, color: Colors.grey.shade600),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "Start: ${DateFormat.yMMMd().add_jm().format(DateTime.parse(ann['start_time']))}",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (ann['end_time'] != null && ann['end_time'].isNotEmpty)
                      Row(
                        children: [
                          Icon(Icons.access_time_filled, size: 20, color: Colors.grey.shade600),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "End: ${DateFormat.yMMMd().add_jm().format(DateTime.parse(ann['end_time']))}",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: color.withOpacity(0.5)),
                      ),
                      child: Text(
                        "Status: $status",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ),
                    // Debug: Display target_audience for Admin tab
                    if (!isPresidentTab)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Target Audience: ${ann['target_audience'] ?? 'Not specified'}',
                          style: const TextStyle(fontSize: 12, color: Colors.blue),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _speakAnnouncement(ann),
                          icon: Icon(
                            Icons.mic,
                            size: 20,
                            color: (_isSpeaking && _currentlySpeakingAnnouncement == ann)
                                ? Colors.green.shade600
                                : Colors.white,
                          ),
                          label: Text(
                            (_isSpeaking && _currentlySpeakingAnnouncement == ann)
                                ? "Playing..."
                                : "Speak",
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: (_isSpeaking && _currentlySpeakingAnnouncement == ann)
                                ? Colors.green.shade100
                                : Colors.green.shade600,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (isUnviewed)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.red.shade600,
                      shape: BoxShape.circle,
                    ),
                    child: const Text(
                      '1',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget emptyAnnouncementsCard(String message) {
    return SlideTransition(
      position: _slideAnimation,
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [Colors.white, Colors.grey.shade50],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.announcement,
                  size: 40,
                  color: Colors.grey,
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppDrawer() {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green, Colors.green],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade700, Colors.green.shade900],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    fullName ?? widget.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Barangay: ${barangayName ?? 'Not provided'}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            _buildDrawerItem(0, 'Dashboard', Icons.dashboard),
            _buildDrawerItem(1, 'Profile', Icons.person),
            _buildDrawerItem(2, 'Assistance', Icons.support),
            _buildDrawerItem(3, 'Request Charity', Icons.volunteer_activism),
            const Divider(color: Colors.white54, thickness: 1.5),
            _buildDrawerItem(4, 'Log Out', Icons.logout, isLogout: true),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(int index, String title, IconData icon, {bool isLogout = false}) {
    return AnimatedOpacity(
      opacity: (index == 0 && !showProfile) || (index == 1 && showProfile) || (index == 2 && !showProfile) || (index == 3 && !showProfile) ? 1.0 : 0.8,
      duration: const Duration(milliseconds: 200),
      child: ListTile(
        leading: Icon(
          icon,
          color: isLogout ? Colors.white : Colors.white,
          size: 24,
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        selected: (index == 0 && !showProfile) || (index == 1 && showProfile),
        selectedTileColor: Colors.green.shade800.withOpacity(0.3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        onTap: () async {
          if (isLogout) {
            Navigator.pop(context);
            _showLogoutConfirmation();
          } else if (index == 0) {
            setState(() {
              showProfile = false;
              _controller.forward(from: 0);
            });
            Navigator.pop(context);
          } else if (index == 1) {
            setState(() {
              showProfile = true;
              _controller.forward(from: 0);
            });
            Navigator.pop(context);
          } else if (index == 2) {
            setState(() {
              showProfile = false;
              _controller.forward(from: 0);
            });
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AssistancesPage()),
            );
          } else if (index == 3) {
            if (_isSpeaking) {
              await _flutterTts.stop(); // Stop any ongoing TTS
              setState(() {
                _isSpeaking = false;
                _currentlySpeakingAnnouncement = null;
              });
            }
            setState(() {
              showProfile = false;
              _controller.forward(from: 0);
            });
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CreateRequestPage(
                  memberId: widget.memberId.toString(),
                ),
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          title: Text(
            showProfile ? 'Profile' : 'Announcements',
            style: const TextStyle(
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
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Colors.white, size: 26),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          actions: [],
          bottom: !showProfile
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(48.0),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.shade200,
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TabBar(
                      labelColor: Colors.green.shade600,
                      unselectedLabelColor: Colors.grey.shade600,
                      indicator: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.green.shade200, Colors.green.shade400],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      indicatorPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      tabs: [
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'President',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (unviewedPresidentCount > 0)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade600,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      unviewedPresidentCount.toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Admin',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (unviewedAdminCount > 0)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade600,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      unviewedAdminCount.toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
        ),
        drawer: _buildAppDrawer(),
        body: isPresidentLoading || isAdminLoading
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                  strokeWidth: 4,
                ),
              )
            : FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (showProfile) profileSection(),
                            if (!showProfile) ...[
                              // Debug widget to show announcement counts
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  'President count: ${presidentAnnouncements.length}, Admin count: ${adminAnnouncements.length}',
                                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                                ),
                              ),
                              if (fetchError != null)
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    fetchError!,
                                    style: const TextStyle(fontSize: 16, color: Colors.red),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              SizedBox(
                                height: MediaQuery.of(context).size.height - 150,
                                child: TabBarView(
                                  children: [
                                    // President Tab
                                    RefreshIndicator(
                                      onRefresh: fetchAnnouncements,
                                      child: presidentAnnouncements.isNotEmpty
                                          ? Column(
                                              children: [
                                                Expanded(
                                                  child: ListView.builder(
                                                    key: const Key('president_list'),
                                                    itemCount: showAllPresident
                                                        ? presidentAnnouncements.length
                                                        : (presidentAnnouncements.length > 3 ? 3 : presidentAnnouncements.length),
                                                    itemBuilder: (context, index) {
                                                      final ann = presidentAnnouncements[index];
                                                      WidgetsBinding.instance.addPostFrameCallback((_) {
                                                        markAnnouncementAsViewed(int.parse(ann['id'].toString()));
                                                      });
                                                      return announcementCard(ann, true);
                                                    },
                                                  ),
                                                ),
                                                if (presidentAnnouncements.length > 3 && !showAllPresident)
                                                  Padding(
                                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                                    child: Center(
                                                      child: ElevatedButton(
                                                        onPressed: () {
                                                          setState(() {
                                                            showAllPresident = true;
                                                          });
                                                        },
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor: Colors.green.shade600,
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius: BorderRadius.circular(12),
                                                          ),
                                                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                                        ),
                                                        child: const Text(
                                                          'See All',
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 16,
                                                            fontWeight: FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            )
                                          : emptyAnnouncementsCard('No president announcements available'),
                                    ),
                                    // Admin Tab
                                    RefreshIndicator(
                                      onRefresh: fetchAdminAnnouncements,
                                      child: adminAnnouncements.isNotEmpty
                                          ? Column(
                                              children: [
                                                Expanded(
                                                  child: ListView.builder(
                                                    key: const Key('admin_list'),
                                                    itemCount: showAllAdmin
                                                        ? adminAnnouncements.length
                                                        : (adminAnnouncements.length > 3 ? 3 : adminAnnouncements.length),
                                                    itemBuilder: (context, index) {
                                                      final ann = adminAnnouncements[index];
                                                      WidgetsBinding.instance.addPostFrameCallback((_) {
                                                        markAnnouncementAsViewed(int.parse(ann['id'].toString()));
                                                      });
                                                      return announcementCard(ann, false);
                                                    },
                                                  ),
                                                ),
                                                if (adminAnnouncements.length > 3 && !showAllAdmin)
                                                  Padding(
                                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                                    child: Center(
                                                      child: ElevatedButton(
                                                        onPressed: () {
                                                          setState(() {
                                                            showAllAdmin = true;
                                                          });
                                                        },
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor: Colors.green.shade600,
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius: BorderRadius.circular(12),
                                                          ),
                                                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                                        ),
                                                        child: const Text(
                                                          'See All',
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 16,
                                                            fontWeight: FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            )
                                          : emptyAnnouncementsCard('No admin announcements available'),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}