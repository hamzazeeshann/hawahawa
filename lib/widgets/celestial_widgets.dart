import 'package:flutter/material.dart';
import 'dart:math';

/// Celestial position calculator
class CelestialPosition {
  final double x;
  final double y;
  final double radius;

  CelestialPosition({
    required this.x,
    required this.y,
    this.radius = 30.0,
  });

  /// Calculate sun position based on time
  static CelestialPosition sunFromTime({
    required DateTime time,
    required DateTime sunrise,
    required DateTime sunset,
    double canvasWidth = 320.0,
    double canvasHeight = 426.0,
  }) {
    final totalDaylight = sunset.difference(sunrise).inMinutes;
    final elapsed = time.difference(sunrise).inMinutes;
    final progress = (elapsed / totalDaylight).clamp(0.0, 1.0);

    // Arc across the sky
    final angle = pi * progress;
    final x = canvasWidth * 0.2 + (canvasWidth * 0.6) * progress;
    final y = canvasHeight * 0.4 - (canvasHeight * 0.3) * sin(angle);

    return CelestialPosition(x: x, y: y, radius: 30.0);
  }

  /// Calculate moon position based on time
  static CelestialPosition moonFromTime({
    required DateTime time,
    required DateTime sunrise,
    required DateTime sunset,
    double canvasWidth = 320.0,
    double canvasHeight = 426.0,
  }) {
    final totalNight = 24 * 60 - sunset.difference(sunrise).inMinutes;
    final elapsed = time.hour < sunrise.hour
        ? (24 - sunset.hour) * 60 + time.hour * 60 + time.minute
        : (time.hour - sunset.hour) * 60 + time.minute;
    final progress = (elapsed / totalNight).clamp(0.0, 1.0);

    // Arc across the sky
    final angle = pi * progress;
    final x = canvasWidth * 0.2 + (canvasWidth * 0.6) * progress;
    final y = canvasHeight * 0.3 - (canvasHeight * 0.2) * sin(angle);

    return CelestialPosition(x: x, y: y, radius: 25.0);
  }
}

/// Sun widget with glow effect
class SunWidget extends StatelessWidget {
  final Offset position;
  final double radius;
  final Color color;

  const SunWidget({
    super.key,
    required this.position,
    this.radius = 30.0,
    this.color = const Color(0xFFFDB813),
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: position.dx - radius,
      top: position.dy - radius,
      child: Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.5),
              blurRadius: 30,
              spreadRadius: 10,
            ),
          ],
        ),
      ),
    );
  }
}

/// Moon widget with craters
class MoonWidget extends StatelessWidget {
  final Offset position;
  final double radius;
  final double phase; // 0.0 to 1.0

  const MoonWidget({
    super.key,
    required this.position,
    this.radius = 25.0,
    this.phase = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: position.dx - radius,
      top: position.dy - radius,
      child: CustomPaint(
        size: Size(radius * 2, radius * 2),
        painter: MoonPainter(phase: phase),
      ),
    );
  }
}

class MoonPainter extends CustomPainter {
  final double phase;

  MoonPainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE8E8E8)
      ..style = PaintingStyle.fill;

    // Draw moon circle
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width / 2,
      paint,
    );

    // Draw shadow for phase
    if (phase < 0.5) {
      final shadowPaint = Paint()
        ..color = const Color(0xFF1A2030)
        ..style = PaintingStyle.fill;

      final shadowWidth = size.width * (0.5 - phase) * 2;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width / 2, size.height / 2),
          width: shadowWidth,
          height: size.height,
        ),
        shadowPaint,
      );
    }

    // Draw craters
    final craterPaint = Paint()
      ..color = const Color(0xFFD0D0D0)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width * 0.3, size.height * 0.4),
      size.width * 0.1,
      craterPaint,
    );

    canvas.drawCircle(
      Offset(size.width * 0.6, size.height * 0.3),
      size.width * 0.08,
      craterPaint,
    );

    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.65),
      size.width * 0.12,
      craterPaint,
    );
  }

  @override
  bool shouldRepaint(MoonPainter oldDelegate) => phase != oldDelegate.phase;
}

/// Stars widget
class StarsWidget extends StatelessWidget {
  final int starCount;
  final double canvasWidth;
  final double canvasHeight;

  const StarsWidget({
    super.key,
    this.starCount = 100,
    required this.canvasWidth,
    required this.canvasHeight,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(canvasWidth, canvasHeight),
      painter: StarsPainter(starCount: starCount),
    );
  }
}

class StarsPainter extends CustomPainter {
  final int starCount;
  final List<Offset> _starPositions = [];
  final List<double> _starSizes = [];

  StarsPainter({required this.starCount}) {
    final random = DateTime.now().millisecondsSinceEpoch;
    for (int i = 0; i < starCount; i++) {
      final x = ((random + i * 123) % 1000) / 1000.0;
      final y = ((random + i * 456) % 1000) / 1000.0;
      _starPositions.add(Offset(x, y));
      _starSizes.add(0.5 + ((random + i * 789) % 100) / 100.0);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (int i = 0; i < starCount; i++) {
      final pos = _starPositions[i];
      final starSize = _starSizes[i];

      canvas.drawCircle(
        Offset(pos.dx * size.width, pos.dy * size.height),
        starSize,
        paint..color = Colors.white.withOpacity(0.6 + starSize * 0.4),
      );
    }
  }

  @override
  bool shouldRepaint(StarsPainter oldDelegate) => false;
}
