import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreUploader {
  static Future<void> uploadS() async {
    try {
      final settings = [
        {
          "id": "setting_001",
          "userId": "user_001",
          "notificationsEnabled": true,
          "theme": "light",
          "language": "en",
          "createdAt": "2025-09-14T11:10:00Z"
        },
        {
          "id": "setting_002",
          "userId": "user_002",
          "notificationsEnabled": false,
          "theme": "dark",
          "language": "en",
          "createdAt": "2025-09-14T11:12:00Z"
        },
      ];

      final col = FirebaseFirestore.instance.collection('settings');
      for (final setting in settings) {
        await col.doc(setting["id"] as String).set(setting);
      }
      print(" Settings uploaded successfully!");
    } catch (e) {
      print("Error uploading compatibility: $e");
    }
  }
}
