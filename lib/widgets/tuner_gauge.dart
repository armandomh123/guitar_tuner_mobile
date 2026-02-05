import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TunerGauge extends StatelessWidget {
  final double value; // -1.0 (flat) to 1.0 (sharp), 0 is in tune

  const TunerGauge({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      height: 160,
      child: CustomPaint(
        painter: _GaugePainter(value: value),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double value;

  _GaugePainter({required this.value});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 20);
    final radius = size.width / 2 - 20;

    // Draw Track
    final trackPaint = Paint()
      ..color = const Color(0xFF28392e)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi, // Start at 180 degrees
      pi, // Sweep 180 degrees
      false,
      trackPaint,
    );

    // Draw Ticks

    _drawTick(canvas, center, radius, pi + pi / 2, 20); // Center
    _drawTick(canvas, center, radius, pi + pi / 4, 15); // Left
    _drawTick(canvas, center, radius, pi + 3 * pi / 4, 15); // Right
    _drawTick(canvas, center, radius, pi + pi / 6, 10); // Far Left
    _drawTick(canvas, center, radius, pi + 5 * pi / 6, 10); // Far Right

    // Draw Needle
    // Map value -1..1 to angle pi..2pi
    // 0 -> 3pi/2 (Up)
    // -1 -> pi (Left)
    // 1 -> 2pi (Right)
    
    // Clamping value
    final clampedValue = value.clamp(-1.0, 1.0);
    final angle = pi + (clampedValue + 1) * pi / 2;

    final needleLength = radius - 20;
    final needleEnd = Offset(
      center.dx + needleLength * cos(angle),
      center.dy + needleLength * sin(angle),
    );

    final needlePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
      
    // Add neon glow
    final glowPaint = Paint()
      ..color = AppColors.primary.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    canvas.drawLine(center, needleEnd, glowPaint);
    canvas.drawLine(center, needleEnd, needlePaint);

    // Draw Center Pivot
    canvas.drawCircle(center, 8, Paint()..color = AppColors.primary);
  }

  void _drawTick(Canvas canvas, Offset center, double radius, double angle, double length) {
    final start = Offset(
      center.dx + (radius - 15) * cos(angle),
      center.dy + (radius - 15) * sin(angle),
    );
    final end = Offset(
      center.dx + (radius - 15 - length) * cos(angle),
      center.dy + (radius - 15 - length) * sin(angle),
    );
    canvas.drawLine(start, end, Paint()..color = const Color(0xFF4b6354)..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
