// lib/src/features/profile/profile_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/profile_model.dart';
import '../../utils/zodiac.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _nameCtrl = TextEditingController();
  DateTime _dob = DateTime(1990, 1, 1);

  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() async {
    final box = Hive.box<ProfileModel>('profiles');
    if (box.isNotEmpty) {
      final p = box.getAt(0)!;
      setState(() {
        _nameCtrl.text = p.fullName;
        _dob = p.birthDateTime;
      });
    }

    // 🔹 Sync Firestore
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      final doc = await _firestore.collection("users").doc(uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          _nameCtrl.text = data["fullName"] ?? _nameCtrl.text;
          _dob = DateTime.tryParse(data["dob"] ?? "") ?? _dob;
        });
      }
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dob,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _dob = d);
  }

  Future<void> _save() async {
    final box = Hive.box<ProfileModel>('profiles');
    final zodiac = computeZodiac(_dob);

    if (box.isEmpty) {
      box.add(ProfileModel(
        fullName: _nameCtrl.text.trim(),
        birthDateTime: _dob,
        birthCity: 'Unknown',
        timezone: DateTime.now().timeZoneName,
        zodiacSign: zodiac.name,
      ));
    } else {
      final p = box.getAt(0)!;
      p
        ..fullName = _nameCtrl.text.trim()
        ..birthDateTime = _dob
        ..birthCity = 'Unknown'
        ..timezone = DateTime.now().timeZoneName
        ..zodiacSign = zodiac.name;
      p.save();
    }

    // 🔹 Sync Firestore
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      await _firestore.collection("users").doc(uid).set({
        "fullName": _nameCtrl.text.trim(),
        "dob": _dob.toIso8601String(),
        "birthCity": "Unknown",
        "timezone": DateTime.now().timeZoneName,
        "zodiacSign": zodiac.name,
        "updatedAt": DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved successfully!')),
    );
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirm Logout"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text("Logout", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // Clear local profile data
    final box = Hive.box<ProfileModel>('profiles');
    await box.clear();

    // Firebase logout
    await _auth.signOut();

    // Redirect to sign-in (GoRouter)
    if (mounted) {
      context.go('/sign-in');
    }
  }


  @override
  Widget build(BuildContext context) {
    final zodiac = computeZodiac(_dob);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Icon(Icons.cake, color: Colors.deepPurple),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "DOB: ${_dob.toLocal().toString().split(' ')[0]}",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    TextButton(
                      onPressed: _pickDate,
                      child: const Text("Change"),
                    ),
                  ],
                ),
                const Divider(height: 32),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber),
                    const SizedBox(width: 8),
                    Text(
                      "Zodiac: ${zodiac.name}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Save Profile',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _logout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.logout),
                    label: const Text(
                      'Logout',
                      style: TextStyle(fontSize: 16, color: Colors.white),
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
