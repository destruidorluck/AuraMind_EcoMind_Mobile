import 'package:flutter/material.dart';

import '../core/theme/aura_colors.dart';

/// Botao principal de play/pause: circulo com o degrade da marca e brilho.
class AuraMediaPlayButton extends StatelessWidget {
  const AuraMediaPlayButton({
    super.key,
    required this.playing,
    required this.onPressed,
    this.size = 76,
  });

  final bool playing;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: playing ? 'Pausar' : 'Tocar',
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AuraColors.purple500, AuraColors.blue500, AuraColors.cyan400],
          ),
          boxShadow: [
            BoxShadow(
              color: AuraColors.purple500.withValues(alpha: 0.45),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox.square(
              dimension: size,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  key: ValueKey(playing),
                  color: AuraColors.white,
                  size: size * 0.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botoes de anterior/proxima: apenas o icone, sem fundo.
class AuraMediaSkipButton extends StatelessWidget {
  const AuraMediaSkipButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 38,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      iconSize: size,
      color: isDark ? AuraColors.white : const Color(0xFF0F172A),
      style: IconButton.styleFrom(
        fixedSize: Size.square(size + 18),
        highlightColor: AuraColors.white.withValues(alpha: 0.08),
      ),
      icon: Icon(icon),
    );
  }
}
