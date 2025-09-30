import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pres_mem/admin_announcements_page.dart';
import 'package:pres_mem/announcement_history_page.dart';
import 'package:pres_mem/archived_members_page.dart';
import 'package:pres_mem/login_page.dart';
import 'package:pres_mem/member_dashboard.dart';
import 'package:pres_mem/upload_report_page.dart';
import 'package:pres_mem/president_dashboard.dart';
import 'package:pres_mem/analytics_details_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  await Hive.openBox('uploaded_files');
  await Hive.openBox('user_session');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  Widget _getInitialPage() {
    final box = Hive.box('user_session');
    final isLoggedIn = box.get('isLoggedIn', defaultValue: false);
    final role = box.get('userRole');
    final lastPage = box.get('lastPage');
    final id = box.get('userId');
    final name = box.get('userName');
    final barangayName = box.get('barangayName');

    if (isLoggedIn == true) {
      // If there's a saved last page, go there
      switch (lastPage) {
        case 'announcement_history':
          return const AnnouncementHistoryPage();
        case 'president_dashboard':
          return PresidentDashboard(
            presidentId: id,
            barangayName: barangayName ?? '',
            name: name ?? '',
          );
        case 'member_dashboard':
          return MemberDashboard(
            memberId: id,
            name: name ?? '',
          );
        // Add more pages as needed
      }

      // Default if no last page
      if (role == 'president') {
        return PresidentDashboard(
          presidentId: id,
          barangayName: barangayName ?? '',
          name: name ?? '',
        );
      } else if (role == 'member') {
        return MemberDashboard(
          memberId: id,
          name: name ?? '',
        );
      }
    }

    return const LoginPage(); // Not logged in
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PWD Portal',
      home: _getInitialPage(),
    );
  }
}
