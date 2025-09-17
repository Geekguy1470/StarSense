// lib/src/features/horoscope/weekly_tab.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WeeklyTab extends StatefulWidget {
  const WeeklyTab({Key? key}) : super(key: key);

  @override
  State<WeeklyTab> createState() => _WeeklyTabState();
}

class _WeeklyTabState extends State<WeeklyTab> {
  String? _userSign;

  @override
  void initState() {
    super.initState();
    _loadUserSign();
  }

  Future<void> _loadUserSign() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final userDoc =
    await FirebaseFirestore.instance.collection("users").doc(uid).get();

    final sign = userDoc.data()?["sign"] ?? "aries";
    setState(() => _userSign = sign.toLowerCase());
  }

  Future<Map<String, dynamic>?> _fetchWeekly() async {
    if (_userSign == null) return null;

    final doc = await FirebaseFirestore.instance
        .collection("horoscopes")
        .doc(_userSign)
        .get();

    return doc.data();
  }

  Widget _buildSection(String title, String? text, IconData icon) {
    if (text == null || text.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          text,
          style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.4),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_userSign == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return FutureBuilder<Map<String, dynamic>?>(
      future: _fetchWeekly(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(child: Text('No weekly horoscope found.'));
        }

        final data = snapshot.data!;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 6,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF5C6BC0), Color(0xFF7986CB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          const Icon(Icons.calendar_month,
                              color: Colors.white, size: 40),
                          const SizedBox(height: 12),
                          Text(
                            '📅 ${_userSign!.toUpperCase()} • ${data['dateRange'] ?? ''}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                    _buildSection("Weekly", data['weekly'], Icons.event_note),
                    _buildSection("Career", data['career'], Icons.work),
                    _buildSection("Love", data['love'], Icons.favorite),
                    _buildSection("Health", data['health'], Icons.health_and_safety),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
