import 'dart:math' as math;

import 'package:flutter/material.dart';

class HueArcPainter extends CustomPainter {
  const HueArcPainter({
    required this.hue,
    required this.active,
    required this.mode,
  });

  final double hue;
  final bool active;
  final String mode;

  static const double startAngle = math.pi * 0.78;
  static const double sweepAngle = math.pi * 1.72;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final stroke = size.shortestSide * 0.10;
    final arcRect = rect.deflate(stroke / 2);
    final inactivePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..color = Colors.white.withValues(alpha: 0.16);

    canvas.drawArc(arcRect, startAngle, sweepAngle, false, inactivePaint);

    if (!active) return;

    final activePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..shader = _shader(mode, rect);
    canvas.drawArc(arcRect, startAngle, sweepAngle, false, activePaint);

    final markerAngle = startAngle + (hue / 360.0) * sweepAngle;
    final radius = size.shortestSide / 2 - stroke / 2;
    final center = rect.center;
    final marker = Offset(
      center.dx + math.cos(markerAngle) * radius,
      center.dy + math.sin(markerAngle) * radius,
    );
    canvas.drawCircle(
      marker,
      stroke * 0.42,
      Paint()..color = HSVColor.fromAHSV(1, hue, 1, 1).toColor(),
    );
    canvas.drawCircle(
      marker,
      stroke * 0.42,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white,
    );
  }

  Shader _shader(String mode, Rect rect) {
    if (mode == 'white') {
      return const LinearGradient(
        colors: [Color(0xFFFFB061), Colors.white, Color(0xFFAFC8FF)],
      ).createShader(rect);
    }
    if (mode == 'effect') {
      return const LinearGradient(
        colors: [Color(0xFF0EA5E9), Color(0xFFA855F7), Color(0xFFFFB061)],
      ).createShader(rect);
    }
    return const SweepGradient(
      colors: [
        Color(0xFFFF1717),
        Color(0xFFFFFF00),
        Color(0xFF00F018),
        Color(0xFF15E6E6),
        Color(0xFF111BFF),
        Color(0xFFFF00E8),
        Color(0xFFFF1717),
      ],
    ).createShader(rect);
  }

  @override
  bool shouldRepaint(covariant HueArcPainter oldDelegate) {
    return oldDelegate.hue != hue ||
        oldDelegate.active != active ||
        oldDelegate.mode != mode;
  }
}
