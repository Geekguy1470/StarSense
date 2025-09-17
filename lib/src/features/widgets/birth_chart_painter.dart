// lib/src/widgets/birth_chart_painter.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Draws an astrological birth chart.
/// - Provide [chartAngles] as `{ "Sun": 10.0, "Moon": 142.0, ... }` in degrees.
/// - Falls back to [seed] if no chartAngles.
class MyBirthChartPainter extends CustomPainter {
  final int? seed;
  final Map<String, double>? chartAngles;

  static const List<String> _bodies = [
    'Sun',
    'Moon',
    'Rising',
    'Mercury',
    'Venus',
    'Mars',
    'Jupiter',
    'Saturn',
  ];

  MyBirthChartPainter ({
    this.seed,
    this.chartAngles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    // Background
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Outer circle
    final rimPaint = Paint()
      ..color = Colors.deepPurple
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.04;
    canvas.drawCircle(center, radius - 2, rimPaint);

    // Inner rings
    final ringPaint = Paint()
      ..color = Colors.deepPurple.withOpacity(0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.015;
    canvas.drawCircle(center, radius * 0.7, ringPaint);
    canvas.drawCircle(center, radius * 0.4, ringPaint);

    // 12 house lines
    final housePaint = Paint()
      ..color = Colors.deepPurple.withOpacity(0.4)
      ..strokeWidth = 1.2;
    for (int i = 0; i < 12; i++) {
      final angle = (i / 12) * 2 * math.pi;
      final p = Offset(
        center.dx + math.cos(angle) * (radius - 4),
        center.dy + math.sin(angle) * (radius - 4),
      );
      canvas.drawLine(center, p, housePaint);
    }

    // House numbers
    final textStyle = TextStyle(
      color: Colors.deepPurple.shade700,
      fontSize: radius * 0.07,
      fontWeight: FontWeight.w600,
    );
    for (int i = 0; i < 12; i++) {
      if (i % 3 != 0) continue;
      final angle = (i / 12) * 2 * math.pi;
      final labelPos = Offset(
        center.dx + math.cos(angle) * (radius * 0.85),
        center.dy + math.sin(angle) * (radius * 0.85),
      );
      _drawText(canvas, '${i + 1}', labelPos, textStyle,
          align: Alignment.center);
    }

    // Prepare angles
    final Map<String, double> angles = {};
    if (chartAngles != null && chartAngles!.isNotEmpty) {
      for (final body in _bodies) {
        angles[body] =
            degToRad(chartAngles![body] ?? _seededAngle(body));
      }
    } else {
      for (final body in _bodies) {
        angles[body] = _seededAngle(body);
      }
    }

    // Draw bodies
    final bodyRadius = radius * 0.06;
    for (final body in _bodies) {
      final ang = angles[body]!;
      final pos = Offset(
        center.dx + math.cos(ang) * (radius * 0.55),
        center.dy + math.sin(ang) * (radius * 0.55),
      );

      final color = _bodyColor(body);
      final symbol = _bodySymbol(body);

      // Circle marker
      final bodyPaint = Paint()..color = color;
      canvas.drawCircle(pos, bodyRadius, bodyPaint);

      // Symbol
      final labelStyle = TextStyle(
        color: Colors.white,
        fontSize: bodyRadius * 0.9,
        fontWeight: FontWeight.w700,
      );
      _drawText(canvas, symbol, pos, labelStyle, align: Alignment.center);

      // Connector line
      final outerPoint = Offset(
        center.dx + math.cos(ang) * (radius * 0.9),
        center.dy + math.sin(ang) * (radius * 0.9),
      );
      final connectorPaint = Paint()
        ..color = color.withOpacity(0.4)
        ..strokeWidth = 1;
      canvas.drawLine(pos, outerPoint, connectorPaint);
    }

    // Center label
    final centerTextStyle = TextStyle(
      color: Colors.deepPurple.shade700,
      fontSize: radius * 0.1,
      fontWeight: FontWeight.bold,
    );
    _drawText(canvas, 'Birth Chart', center.translate(0, -radius * 0.08),
        centerTextStyle,
        align: Alignment.center);
  }

  // Helpers
  Color _bodyColor(String body) {
    switch (body) {
      case 'Sun':
        return Colors.orangeAccent;
      case 'Moon':
        return Colors.blueAccent;
      case 'Rising':
        return Colors.purple;
      case 'Venus':
        return Colors.pinkAccent;
      case 'Mars':
        return Colors.redAccent;
      case 'Jupiter':
        return Colors.teal;
      case 'Saturn':
        return Colors.brown;
      case 'Mercury':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _bodySymbol(String body) {
    switch (body) {
      case 'Sun':
        return '☉';
      case 'Moon':
        return '☾';
      case 'Rising':
        return 'Asc';
      case 'Mercury':
        return '☿';
      case 'Venus':
        return '♀';
      case 'Mars':
        return '♂';
      case 'Jupiter':
        return '♃';
      case 'Saturn':
        return '♄';
      default:
        return body.substring(0, 2).toUpperCase();
    }
  }

  double degToRad(double deg) => deg * math.pi / 180;

  double _seededAngle(String body) {
    final s = seed ?? 42;
    final hash = body.codeUnits.fold<int>(s, (acc, v) => acc * 31 + v);
    final rnd = (hash % 360).toDouble();
    return degToRad(rnd);
  }

  void _drawText(Canvas canvas, String text, Offset at, TextStyle style,
      {Alignment align = Alignment.center}) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final offset =
    Offset(at.dx - tp.width / 2, at.dy - tp.height / 2);
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant MyBirthChartPainter  old) =>
      old.seed != seed || old.chartAngles != chartAngles;
}
