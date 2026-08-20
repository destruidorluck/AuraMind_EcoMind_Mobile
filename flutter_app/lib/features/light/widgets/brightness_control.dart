import 'package:flutter/material.dart';

import '../../../core/theme/aura_colors.dart';

class BrightnessControl extends StatelessWidget {
  const BrightnessControl({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final ValueChanged<int> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.light_mode_rounded, color: AuraColors.zinc500),
        Expanded(
          child: Slider(
            value: value.clamp(0, 100).toDouble(),
            min: 0,
            max: 100,
            divisions: 20,
            label: '$value%',
            onChanged: (next) => onChanged(next.round()),
            onChangeEnd: (next) => onChangeEnd(next.round()),
          ),
        ),
        SizedBox(
          width: 52,
          child: Text(
            '$value%',
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AuraColors.zinc500,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
