import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:cloud_firestore/cloud_firestore.dart';

/// Repository for horoscopes (daily & weekly).
/// Loads from Firestore if available, otherwise falls back to local mock JSON.
class HoroscopeRepository {
  static final _fire = FirebaseFirestore.instance;

  /// Load today's daily horoscope for a zodiac sign
  static Future<Map<String, dynamic>> loadDaily(String sign) async {
    try {
      final doc = await _fire.collection('horoscopes_daily').doc(sign).get();
      if (doc.exists) {
        final data = doc.data()!;
        return {
          'text': data['text'] ?? '',
          'dateRange': data['dateRange'] ?? '',
          'luckyNumber': data['luckyNumber'] ?? '',
          'mood': data['mood'] ?? '',
        };
      }
    } catch (_) {
      // continue to fallback
    }

    // fallback → mock JSON
    final raw = await rootBundle.loadString('assets/mock_horoscopes/daily.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final s = json[sign];
    return {...(s['daily'] as Map<String, dynamic>), 'dateRange': s['dateRange']};
  }

  /// Load weekly horoscope for a zodiac sign
  static Future<Map<String, dynamic>> loadWeekly(String sign) async {
    try {
      final doc = await _fire.collection('horoscopes_weekly').doc(sign).get();
      if (doc.exists) {
        final data = doc.data()!;
        return {
          'text': data['text'] ?? '',
          'dateRange': data['dateRange'] ?? '',
          'theme': data['theme'] ?? '',
        };
      }
    } catch (_) {
      // continue to fallback
    }

    // fallback → mock JSON
    final raw = await rootBundle.loadString('assets/mock_horoscopes/weekly.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final s = json[sign];
    return {...(s['weekly'] as Map<String, dynamic>), 'dateRange': s['dateRange']};
  }
}
