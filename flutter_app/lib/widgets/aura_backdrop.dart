import 'package:flutter/material.dart';

import '../core/theme/aura_colors.dart';

/// Fundo do app: mantém o preto e adiciona brilhos suaves nas cores da marca
/// (ciano, roxo e azul) e uma grade de pontos discreta, como no site.
/// No tema claro, apenas mostra o conteúdo.
class AuraBackdrop extends StatelessWidget {
  const AuraBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).brightness != Brightness.dark) return child;

    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AuraColors.black),
        const _Glow(alignment: Alignment(-1.1, -1.05), color: AuraColors.cyan400, opacity: 0.26, size: 1.2),
        const _Glow(alignment: Alignment(1.15, -0.75), color: AuraColors.purple500, opacity: 0.34, size: 1.25),
        const _Glow(alignment: Alignment(0, 1.25), color: AuraColors.blue600, opacity: 0.24, size: 1.35),
        const IgnorePointer(child: CustomPaint(painter: _DotGridPainter())),
        child,
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({
    required this.alignment,
    required this.color,
    required this.opacity,
    required this.size,
  });

  final Alignment alignment;
  final Color color;
  final double opacity;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: alignment,
            radius: size,
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: opacity * 0.35),
              color.withValues(alpha: 0),
            ],
            stops: const [0, 0.35, 0.75],
          ),
        ),
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  static const double _spacing = 26;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AuraColors.white.withValues(alpha: 0.07);
    for (double y = _spacing / 2; y < size.height; y += _spacing) {
      for (double x = _spacing / 2; x < size.width; x += _spacing) {
        canvas.drawCircle(Offset(x, y), 0.9, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) => false;
}
