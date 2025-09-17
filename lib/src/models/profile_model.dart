// lib/src/models/profile_model.dart
import 'package:hive/hive.dart';

part 'profile_model.g.dart';

/// Stores a user profile with birth details for generating charts.
@HiveType(typeId: 0)
class ProfileModel extends HiveObject {
  @HiveField(0)
  String fullName;

  @HiveField(1)
  DateTime birthDateTime;

  @HiveField(2)
  String birthCity;

  @HiveField(3)
  String timezone;

  @HiveField(4)
  String zodiacSign;

  @HiveField(5, defaultValue: false)
  bool isPremium; // for subscription / feature unlock

  ProfileModel({
    required this.fullName,
    required this.birthDateTime,
    required this.birthCity,
    required this.timezone,
    required this.zodiacSign,
    this.isPremium = false,
  });

  /// Create from a Map (useful for JSON or Firestore sync).
  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      fullName: map['fullName'] ?? '',
      birthDateTime: DateTime.tryParse(map['birthDateTime'] ?? '') ?? DateTime.now(),
      birthCity: map['birthCity'] ?? '',
      timezone: map['timezone'] ?? 'UTC',
      zodiacSign: map['zodiacSign'] ?? '',
      isPremium: map['isPremium'] ?? false,
    );
  }

  /// Convert to a Map (for APIs, debugging, syncing).
  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'birthDateTime': birthDateTime.toIso8601String(),
      'birthCity': birthCity,
      'timezone': timezone,
      'zodiacSign': zodiacSign,
      'isPremium': isPremium,
    };
  }

  /// Clone with modifications (immutability helper).
  ProfileModel copyWith({
    String? fullName,
    DateTime? birthDateTime,
    String? birthCity,
    String? timezone,
    String? zodiacSign,
    bool? isPremium,
  }) {
    return ProfileModel(
      fullName: fullName ?? this.fullName,
      birthDateTime: birthDateTime ?? this.birthDateTime,
      birthCity: birthCity ?? this.birthCity,
      timezone: timezone ?? this.timezone,
      zodiacSign: zodiacSign ?? this.zodiacSign,
      isPremium: isPremium ?? this.isPremium,
    );
  }

  @override
  String toString() {
    return 'ProfileModel(fullName: $fullName, '
        'birthDateTime: $birthDateTime, '
        'birthCity: $birthCity, '
        'timezone: $timezone, '
        'zodiacSign: $zodiacSign, '
        'isPremium: $isPremium)';
  }
}
