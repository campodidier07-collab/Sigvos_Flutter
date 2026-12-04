import 'package:flutter/material.dart';

/// Subtle dot grid used behind auth screens (web: `bg-dots`).
class DotPatternPainter extends CustomPainter {
  const DotPatternPainter({required this.color, this.spacing = 22, this.radius = 1.2});

  final Color color;
  final double spacing;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (double y = spacing / 2; y < size.height; y += spacing) {
      for (double x = spacing / 2; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(DotPatternPainter old) =>
      old.color != color || old.spacing != spacing || old.radius != radius;
}

/// "+" grid used on the dark benefits section.
class PlusPatternPainter extends CustomPainter {
  const PlusPatternPainter({required this.color, this.spacing = 28, this.arm = 3});

  final Color color;
  final double spacing;
  final double arm;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    for (double y = spacing / 2; y < size.height; y += spacing) {
      for (double x = spacing / 2; x < size.width; x += spacing) {
        canvas
          ..drawLine(Offset(x - arm, y), Offset(x + arm, y), paint)
          ..drawLine(Offset(x, y - arm), Offset(x, y + arm), paint);
      }
    }
  }

  @override
  bool shouldRepaint(PlusPatternPainter old) =>
      old.color != color || old.spacing != spacing || old.arm != arm;
}
