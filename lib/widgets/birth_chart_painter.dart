import 'package:flutter/material.dart';

class BirthChartPainter extends CustomPainter {
  final int seed;
  BirthChartPainter({required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.deepPurple
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Just draw a placeholder circle (you can replace with real chart logic later)
    canvas.drawCircle(size.center(Offset.zero), size.shortestSide / 2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
