import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:flutter_tts/flutter_tts.dart';

class AdminAnnouncementsPage extends StatefulWidget {
  @override
  _AdminAnnouncementsPageState createState() => _AdminAnnouncementsPageState();
}

class _AdminAnnouncementsPageState extends State<AdminAnnouncementsPage> {
  List<dynamic> announcements = [];
  bool isLoading = true;
  bool showAll = false;

  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;
  dynamic _currentlySpeakingAnnouncement;

  @override
  void initState() {
    super.initState();
    fetchAnnouncements();

    // TTS handlers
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
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  Future<void> fetchAnnouncements() async {
    final response = await http.get(
      Uri.parse('http://localhost/pwd_system/admin_get_announcements.php'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> result = json.decode(response.body);
      setState(() {
        announcements = (result['data'] as List)
            .where((a) => a['target_audience'] == 'all' || a['target_audience'] == 'presidents')
            .toList();
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
      throw Exception('Failed to load announcements');
    }
  }

  String getStatus(String? startTime, String? endTime) {
    if (startTime == null || startTime.isEmpty) return 'Unknown';
    final now = DateTime.now();
    final start = DateTime.parse(startTime);
    final end = (endTime != null && endTime.isNotEmpty) ? DateTime.parse(endTime) : start;

    if (now.isBefore(start)) return 'Upcoming';
    if (now.isAfter(end)) return 'Ended';
    return 'Ongoing';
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

    try {
      await _flutterTts.speak("Title: ${ann['title'] ?? 'No title'}");
      await _waitForCompletion();
      await Future.delayed(const Duration(milliseconds: 500));

      await _flutterTts.speak(
          "Place: ${ann['place'] ?? ann['location'] ?? 'Not specified'}");
      await _waitForCompletion();
      await Future.delayed(const Duration(milliseconds: 500));

      if (ann['start_time'] != null && ann['start_time'].isNotEmpty) {
        String startFormatted = DateFormat.yMMMd()
            .add_jm()
            .format(DateTime.parse(ann['start_time']));
        await _flutterTts.speak("Start time: $startFormatted");
        await _waitForCompletion();
        await Future.delayed(const Duration(milliseconds: 500));
      }

      if (ann['end_time'] != null && ann['end_time'].isNotEmpty) {
        String endFormatted = DateFormat.yMMMd()
            .add_jm()
            .format(DateTime.parse(ann['end_time']));
        await _flutterTts.speak("End time: $endFormatted");
        await _waitForCompletion();
      }
    } catch (e) {}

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

  Widget announcementCard(dynamic ann) {
    final status = getStatus(ann['start_time'], ann['end_time']);
    final color = status == 'Ongoing'
        ? Colors.orange.shade600
        : status == 'Ended'
            ? Colors.red.shade600
            : Colors.green.shade600;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [Colors.white, Colors.grey.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ann['title'] ?? 'No Title',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            if (ann['body'] != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  ann['body'],
                  style: const TextStyle(height: 1.4),
                ),
              ),
            Text(
              "Place: ${ann['place'] ?? ann['location'] ?? 'Not specified'}",
            ),
            if (ann['start_time'] != null && ann['start_time'].isNotEmpty)
              Text(
                "Start: ${DateFormat.yMMMd().add_jm().format(DateTime.parse(ann['start_time']))}",
              ),
            if (ann['end_time'] != null && ann['end_time'].isNotEmpty)
              Text(
                "End: ${DateFormat.yMMMd().add_jm().format(DateTime.parse(ann['end_time']))}",
              ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withOpacity(0.4)),
              ),
              child: Text(
                "Status: $status",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _speakAnnouncement(ann),
                  icon: Icon(
                    Icons.mic,
                    color: (_isSpeaking && _currentlySpeakingAnnouncement == ann)
                        ? Colors.green.shade600
                        : Colors.white,
                  ),
                  label: (_isSpeaking && _currentlySpeakingAnnouncement == ann)
                      ? const Text("Playing...", style: TextStyle(fontWeight: FontWeight.w700))
                      : const Text("Speak", style: TextStyle(fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: (_isSpeaking && _currentlySpeakingAnnouncement == ann)
                        ? Colors.green.shade100
                        : Colors.green.shade600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleAnnouncements = showAll ? announcements : announcements.take(4).toList();

    return Scaffold(
      appBar: AppBar(
        /*title: const Text('Admin Announcements'),
        backgroundColor: Colors.green.shade700,
        centerTitle: true,*/
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Removed any additional header here
                  ...visibleAnnouncements.map((ann) => announcementCard(ann)).toList(),
                  if (announcements.length > 4)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          showAll = !showAll;
                        });
                      },
                      child: Text(
                        showAll ? "See Less" : "See All",
                        style: const TextStyle(
                          color: Color(0xFF2E7D32),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
