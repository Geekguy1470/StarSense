// lib/providers/profile_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../models/profile_model.dart';

/// StateNotifier for managing the ProfileModel stored in Hive.
class ProfileNotifier extends StateNotifier<ProfileModel?> {
  ProfileNotifier() : super(null) {
    _loadProfile();
  }

  /// Load profile from Hive box (if it exists)
  Future<void> _loadProfile() async {
    final box = Hive.box<ProfileModel>('profiles'); // ✅ reuse already opened
    if (box.isNotEmpty) {
      state = box.getAt(0);
    }
  }

  /// Save or update profile in Hive
  Future<void> updateProfile(ProfileModel profile) async {
    final box = Hive.box<ProfileModel>('profiles'); // ✅ reuse already opened

    if (box.isEmpty) {
      await box.add(profile);
    } else {
      final existing = box.getAt(0);
      if (existing != null) {
        // overwrite existing
        await box.putAt(0, profile);
      } else {
        await box.add(profile);
      }
    }

    state = profile; // update provider state
  }

  /// Clear profile (optional)
  Future<void> clearProfile() async {
    final box = Hive.box<ProfileModel>('profiles'); // ✅ reuse already opened
    await box.clear();
    state = null;
  }
}

/// Global provider
final profileNotifierProvider =
StateNotifierProvider<ProfileNotifier, ProfileModel?>((ref) {
  return ProfileNotifier();
});
