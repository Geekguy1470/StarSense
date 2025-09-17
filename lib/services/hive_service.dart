// lib/services/hive_service.dart
import 'package:hive/hive.dart';
import 'package:starsense/src/models/profile_model.dart';

class HiveService {
  static Future<Box<ProfileModel>> openProfilesBox() async {
    if (Hive.isBoxOpen('profiles')) {
      //  If already open, just return it
      return Hive.box<ProfileModel>('profiles');
    } else {
      //  Open only once
      return await Hive.openBox<ProfileModel>('profiles');
    }
  }
}
