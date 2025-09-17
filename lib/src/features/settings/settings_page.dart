import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'settings_controller.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final query = await _firestore
        .collection("settings")
        .where("userId", isEqualTo: uid)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      final data = query.docs.first.data();
      ref.read(settingsProvider.notifier).state = SettingsModel(
        darkMode: data["theme"] == "dark",
        notifications: data["notificationsEnabled"] ?? true,
        language: data["language"] ?? "en",
      );
    }
  }

  Future<void> _updateSettings() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    final settings = ref.read(settingsProvider);

    final query = await _firestore
        .collection("settings")
        .where("userId", isEqualTo: uid)
        .limit(1)
        .get();

    final data = {
      "theme": settings.darkMode ? "dark" : "light",
      "notificationsEnabled": settings.notifications,
      "language": settings.language,
      "updatedAt": DateTime.now().toIso8601String(),
    };

    if (query.docs.isNotEmpty) {
      await query.docs.first.reference.update(data);
    } else {
      await _firestore.collection("settings").add({
        "userId": uid,
        ...data,
        "createdAt": DateTime.now().toIso8601String(),
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Settings saved!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _updateSettings,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: SwitchListTile(
              title: const Text("Dark Mode"),
              value: settings.darkMode,
              onChanged: (val) =>
                  ref.read(settingsProvider.notifier).toggleDarkMode(val),
              secondary: const Icon(Icons.dark_mode),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              title: const Text("Notifications"),
              value: settings.notifications,
              onChanged: (val) =>
                  ref.read(settingsProvider.notifier).toggleNotifications(val),
              secondary: const Icon(Icons.notifications),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: const Text("Language"),
              subtitle: Text(settings.language),
              trailing: DropdownButton<String>(
                value: settings.language,
                items: const [
                  DropdownMenuItem(value: "en", child: Text("English")),
                  DropdownMenuItem(value: "hi", child: Text("Hindi")),
                ],
                onChanged: (val) {
                  if (val != null) {
                    ref.read(settingsProvider.notifier).setLanguage(val);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
