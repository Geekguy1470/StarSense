import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive/hive.dart';
import 'package:starsense/src/features/widgets/birth_chart_painter.dart';
import '../../models/profile_model.dart';


class ChartPage extends StatelessWidget {
  const ChartPage({Key? key}) : super(key: key);

  /// Convert sign to base angle (simple zodiac wheel logic)
  double _signToAngle(String sign) {
    final zodiacOrder = [
      "Aries",
      "Taurus",
      "Gemini",
      "Cancer",
      "Leo",
      "Virgo",
      "Libra",
      "Scorpio",
      "Sagittarius",
      "Capricorn",
      "Aquarius",
      "Pisces",
    ];

    final index = zodiacOrder.indexWhere(
          (z) => z.toLowerCase() == sign.toLowerCase(),
    );
    if (index == -1) return 0.0;
    return index * 30.0; // Each sign = 30°
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return const Scaffold(
        body: Center(
          child: Text("⚠️ Please sign in to view your birth chart"),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Birth Chart', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection("birth_chart")
            .doc("chart_$uid") // each user chart by uid
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text("❌ Error loading chart"));
          }

          Map<String, dynamic>? data;
          if (snapshot.hasData && snapshot.data!.exists) {
            data = snapshot.data!.data() as Map<String, dynamic>;
          }

          // Fallback: Hive
          if (data == null || data.isEmpty) {
            final box = Hive.box<ProfileModel>('profiles');
            if (box.isNotEmpty) {
              final profile = box.getAt(0);
              data = {
                "sunSign": profile?.zodiacSign ?? "Aries",
                "moonSign": "Leo",
                "risingSign": "Sagittarius",
              };
            }
          }

          if (data == null || data.isEmpty) {
            return const Center(child: Text("No birth chart data found."));
          }

          // Convert Firestore/Hive data into angles
          final chartAngles = <String, double>{
            "Sun": _signToAngle(data["sunSign"] ?? "Aries"),
            "Moon": _signToAngle(data["moonSign"] ?? "Leo"),
            "Rising": _signToAngle(data["risingSign"] ?? "Sagittarius"),
            "Mercury": _signToAngle(data["Mercury"] ?? "Gemini"),
            "Venus": _signToAngle(data["Venus"] ?? "Taurus"),
            "Mars": _signToAngle(data["Mars"] ?? "Aries"),
            "Jupiter": _signToAngle(data["Jupiter"] ?? "Pisces"),
            "Saturn": _signToAngle(data["Saturn"] ?? "Capricorn"),
          };

          return Center(
            child: SizedBox(
              width: 340,
              height: 340,
              child: CustomPaint(
                painter: MyBirthChartPainter (
                  chartAngles: chartAngles,
                  seed: 42, // fallback seed
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
