import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  final int memberId;

  const ProfilePage({Key? key, required this.memberId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // For now, static design muna — pwede mong dagdagan ng API fetch kung gusto mo i-load info ng member
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.green,
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Text(
              "Member ID: $memberId",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Name: Sample Name",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 10),
            const Text(
              "Disability Type: Example Disability",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 10),
            const Text(
              "Address: Example Address",
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
