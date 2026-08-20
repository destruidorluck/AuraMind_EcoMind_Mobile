import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'hue_arc_painter.dart';
import 'power_button.dart';

class LightColorWheel extends StatelessWidget {
  const LightColorWheel({
    super.key,
    required this.hue,
    required this.active,
    required this.mode,
    required this.centerColor,
    required this.onHueChanged,
    required this.onHueChangeEnd,
    required this.onPower,
  });

  final double hue;
  final bool active;
  final String mode;
  final Color centerColor;
  final ValueChanged<double> onHueChanged;
  final VoidCallback onHueChangeEnd;
  final VoidCallback onPower;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return AspectRatio(
          aspectRatio: 1,
          child: GestureDetector(
            onPanDown: (details) =>
                _updateHue(details.localPosition, constraints.biggest),
            onPanUpdate: (details) =>
                _updateHue(details.localPosition, constraints.biggest),
            onPanEnd: (_) => onHueChangeEnd(),
            onTapUp: (_) => onHueChangeEnd(),
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size.infinite,
                  painter: HueArcPainter(hue: hue, active: active, mode: mode),
                ),
                PowerButton(
                  active: active,
                  color: centerColor,
                  onPressed: onPower,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _updateHue(Offset position, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final angle = math.atan2(position.dy - center.dy, position.dx - center.dx);
    final normalized =
        ((angle - HueArcPainter.startAngle) / HueArcPainter.sweepAngle) * 360;
    onHueChanged(normalized.clamp(0, 360).toDouble());
  }
}
