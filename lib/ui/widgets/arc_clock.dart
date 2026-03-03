import 'dart:math';

import 'package:flutter/material.dart';

class ArcClock extends StatelessWidget {
  const ArcClock({
    super.key,
    required this.progress,
    required this.isDaytime,
    required this.label,
  });

  final double progress;
  final bool isDaytime;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      width: 260,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(260, 140),
            painter: _ArcPainter(
              progress: progress,
              isDaytime: isDaytime,
            ),
          ),
          Positioned(
            top: 50,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({required this.progress, required this.isDaytime});

  final double progress;
  final bool isDaytime;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2.2;
    final basePaint = Paint()
      ..color = Colors.white.withOpacity(0.25)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final activePaint = Paint()
      ..shader = LinearGradient(
        colors: isDaytime
            ? const [Color(0xFFFFD54F), Color(0xFFFF8A65)]
            : const [Color(0xFF90CAF9), Color(0xFFB39DDB)],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    const startAngle = pi;
    const sweepAngle = pi;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      basePaint,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle * progress,
      false,
      activePaint,
    );

    final angle = startAngle + sweepAngle * progress;
    final sun = Offset(
      center.dx + radius * cos(angle),
      center.dy + radius * sin(angle),
    );

    if (isDaytime) {
      final sunPaint = Paint()
        ..color = const Color(0xFFFFD54F)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(sun, 6, sunPaint);
      canvas.drawCircle(
        sun,
        10,
        Paint()
          ..color = const Color(0xFFFFE082).withOpacity(0.25)
          ..style = PaintingStyle.fill,
      );
    } else {
      // Moon: draw two overlapping circles to create a crescent.
      final moonPaint = Paint()
        ..color = const Color(0xFFB3E5FC)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(sun, 6.5, moonPaint);
      canvas.drawCircle(
        Offset(sun.dx + 3, sun.dy - 1),
        6.5,
        Paint()
          ..color = const Color(0xFF1B183A)
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ArcPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDaytime != isDaytime;
  }
}
