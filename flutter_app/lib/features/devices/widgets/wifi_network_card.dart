import 'package:flutter/material.dart';

import '../../../core/theme/aura_colors.dart';
import '../../../core/theme/aura_radii.dart';
import '../models/wifi_network.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class WifiNetworkCard extends StatelessWidget {
  const WifiNetworkCard({
    super.key,
    required this.network,
    required this.onTap,
  });

  final WifiNetwork network;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final disabled = !network.canProvision;
    final color = disabled ? AuraColors.amber400 : AuraColors.cyan400;
    return Opacity(
      opacity: disabled ? 0.68 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AuraRadii.lg),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AuraColors.zinc900.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(AuraRadii.lg),
            border: Border.all(color: color.withValues(alpha: 0.32)),
          ),
          child: Row(
            children: [
              Icon(
                disabled ? LucideIcons.wifiOff : LucideIcons.wifi,
                color: color,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      network.ssid,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AuraColors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      network.signalLabel,
                      style: const TextStyle(
                        color: AuraColors.zinc400,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (disabled) ...[
                      const SizedBox(height: 6),
                      const Text(
                        'Esta rede parece ser 5 GHz e pode nao funcionar com a EcoMind/ESP32.',
                        style: TextStyle(
                          color: AuraColors.amber400,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (network.connected)
                const Icon(
                  LucideIcons.circleCheck,
                  color: AuraColors.green400,
                )
              else
                const Icon(
                  LucideIcons.chevronRight,
                  color: AuraColors.zinc500,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
