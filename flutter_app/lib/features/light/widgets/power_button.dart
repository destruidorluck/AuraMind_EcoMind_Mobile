import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class PowerButton extends StatelessWidget {
  const PowerButton({
    super.key,
    required this.active,
    required this.color,
    required this.onPressed,
  });

  final bool active;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 116,
      height: 116,
      decoration: BoxDecoration(
        color: active ? Colors.white : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: active
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.36),
                  blurRadius: 28,
                  spreadRadius: 4,
                ),
              ]
            : null,
      ),
      child: IconButton(
        tooltip: active ? 'Desligar' : 'Ligar',
        onPressed: onPressed,
        iconSize: 58,
        color: active ? const Color(0xFF062B36) : Colors.white,
        icon: const Icon(LucideIcons.power),
      ),
    );
  }
}
