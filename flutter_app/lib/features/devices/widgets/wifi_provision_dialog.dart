import 'package:flutter/material.dart';

import '../../../core/theme/aura_colors.dart';
import '../models/wifi_network.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class WifiProvisionDialog extends StatefulWidget {
  const WifiProvisionDialog({
    super.key,
    required this.initialSsid,
    required this.onSubmit,
    this.network,
  });

  final String initialSsid;
  final WifiNetwork? network;
  final Future<String> Function(String ssid, String password) onSubmit;

  @override
  State<WifiProvisionDialog> createState() => _WifiProvisionDialogState();
}

class _WifiProvisionDialogState extends State<WifiProvisionDialog> {
  late final TextEditingController _ssidController;
  late final TextEditingController _passwordController;
  bool _showPassword = false;
  bool _submitting = false;
  String _status = '';

  @override
  void initState() {
    super.initState();
    _ssidController = TextEditingController(text: widget.initialSsid);
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _ssidController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _status = 'Enviando credenciais...';
    });
    final result = await widget.onSubmit(
      _ssidController.text,
      _passwordController.text,
    );
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _status = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final network = widget.network;
    return AlertDialog(
      title: const Text('Enviar Wi-Fi para EcoMind'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _TwoGhzDialogNotice(),
            if (network != null) ...[
              const SizedBox(height: 10),
              Text(
                network.bandLabel,
                style: TextStyle(
                  color: network.canProvision
                      ? AuraColors.cyan400
                      : AuraColors.amber400,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _ssidController,
              decoration: const InputDecoration(labelText: 'SSID'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _passwordController,
              obscureText: !_showPassword,
              decoration: InputDecoration(
                labelText: 'Senha',
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword
                        ? LucideIcons.eyeOff
                        : LucideIcons.eye,
                  ),
                ),
              ),
            ),
            if (_status.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(_status, style: const TextStyle(color: AuraColors.zinc400)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: Text(_submitting ? 'Enviando...' : 'Provisionar'),
        ),
      ],
    );
  }
}

class _TwoGhzDialogNotice extends StatelessWidget {
  const _TwoGhzDialogNotice();

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(LucideIcons.wifi, color: AuraColors.cyan400),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            'Use rede Wi-Fi 2,4 GHz para a lampada e para a EcoMind/ESP32.',
            style: TextStyle(
              color: AuraColors.zinc300,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
