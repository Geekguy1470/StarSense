// lib/src/features/settings/settings_controller.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsModel {
  final bool darkMode;
  final bool notifications;
  final String language;

  SettingsModel({
    required this.darkMode,
    required this.notifications,
    required this.language,
  });

  SettingsModel copyWith({
    bool? darkMode,
    bool? notifications,
    String? language,
  }) {
    return SettingsModel(
      darkMode: darkMode ?? this.darkMode,
      notifications: notifications ?? this.notifications,
      language: language ?? this.language,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsModel> {
  SettingsNotifier()
      : super(SettingsModel(
    darkMode: false,
    notifications: true,
    language: "en",
  ));

  void toggleDarkMode(bool value) {
    state = state.copyWith(darkMode: value);
  }

  void toggleNotifications(bool value) {
    state = state.copyWith(notifications: value);
  }

  void setLanguage(String value) {
    state = state.copyWith(language: value);
  }
}

final settingsProvider =
StateNotifierProvider<SettingsNotifier, SettingsModel>(
      (ref) => SettingsNotifier(),
);
