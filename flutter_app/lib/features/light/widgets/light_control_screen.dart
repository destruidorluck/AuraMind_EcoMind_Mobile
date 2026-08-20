import 'package:flutter/material.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/theme/aura_colors.dart';
import '../../../core/theme/aura_radii.dart';
import '../../../models/aura_models.dart';
import '../../../state/aura_controller.dart';
import '../controllers/light_controller.dart';
import '../services/light_command_service.dart';
import 'brightness_control.dart';
import 'light_color_wheel.dart';

class LightControlScreen extends StatefulWidget {
  const LightControlScreen({
    super.key,
    required this.app,
    required this.device,
  });

  final AuraController app;
  final AuraDevice device;

  @override
  State<LightControlScreen> createState() => _LightControlScreenState();
}

class _LightControlScreenState extends State<LightControlScreen> {
  late LightController _controller;
  late TextEditingController _entityController;
  final _commands = const LightCommandService();
  String _mode = 'white';

  static const _quickColors = [
    ('Branco', 0xFFFFFFFF, 'white', 4200),
    ('Quente', 0xFFFFB061, 'white', 2700),
    ('Frio', 0xFFAFC8FF, 'white', 6500),
    ('Azul', 0xFF111BFF, 'color', 0),
    ('Verde', 0xFF00F018, 'color', 0),
    ('Roxo', 0xFFA855F7, 'color', 0),
    ('Ciano', 0xFF15E6E6, 'color', 0),
    ('Ambar', 0xFFFFB000, 'color', 0),
    ('Vermelho', 0xFFFF1717, 'color', 0),
  ];

  @override
  void initState() {
    super.initState();
    _controller = LightController(
      colorHex: widget.device.colorHex,
      brightness: widget.device.value ?? 80,
    );
    _entityController = TextEditingController(
      text: widget.device.homeAssistantEntityId,
    );
    _mode = widget.device.lightMode.isEmpty ? 'white' : widget.device.lightMode;
  }

  @override
  void didUpdateWidget(covariant LightControlScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.device.id != widget.device.id) {
      _controller.dispose();
      _controller = LightController(
        colorHex: widget.device.colorHex,
        brightness: widget.device.value ?? 80,
      );
      _entityController.text = widget.device.homeAssistantEntityId;
      _mode = widget.device.lightMode.isEmpty
          ? 'white'
          : widget.device.lightMode;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _entityController.dispose();
    super.dispose();
  }

  Future<void> _send(LightCommandPayload payload) async {
    final result = await widget.app.controlLightDevice(
      widget.device.id,
      action: payload.action,
      intensity: payload.brightness,
      colorHex: payload.colorHex,
      lightMode: payload.mode,
      colorTemperatureKelvin: payload.colorTemperatureKelvin,
      colorSaturation: payload.saturation,
      effectId: payload.effect,
      musicSyncEnabled: payload.musicSyncEnabled,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result)));
  }

  Future<void> _sendCurrentColor() {
    return _send(
      _commands.color(
        colorHex: _controller.selectedColor.toARGB32(),
        brightness: _controller.brightness,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final device = widget.device;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(device),
            const SizedBox(height: 14),
            _buildWarning(),
            const SizedBox(height: 14),
            _buildControlPanel(device),
            const SizedBox(height: 16),
            BrightnessControl(
              value: _controller.brightness,
              onChanged: _controller.setBrightness,
              onChangeEnd: (value) => _send(_commands.brightness(value, _mode)),
            ),
            const SizedBox(height: 12),
            _buildModeTabs(),
            const SizedBox(height: 16),
            _buildHomeAssistantConnector(device),
          ],
        );
      },
    );
  }

  Widget _buildHeader(AuraDevice device) {
    return Center(
      child: Column(
        children: [
          Text(
            device.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            '${device.room} - ${device.connectionLabel}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AuraColors.zinc400),
          ),
        ],
      ),
    );
  }

  Widget _buildWarning() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AuraColors.cyan500.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AuraRadii.lg),
        border: Border.all(color: AuraColors.cyan500.withValues(alpha: 0.28)),
      ),
      child: const Row(
        children: [
          Icon(Icons.wifi_rounded, color: AuraColors.cyan400),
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
      ),
    );
  }

  Widget _buildHomeAssistantConnector(AuraDevice device) {
    final entity = device.homeAssistantEntityId.trim();
    final connected = entity.isNotEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: connected
            ? AuraColors.purple500.withValues(alpha: 0.10)
            : AuraColors.zinc900.withValues(alpha: 0.70),
        borderRadius: BorderRadius.circular(AuraRadii.lg),
        border: Border.all(
          color: connected
              ? AuraColors.purple400.withValues(alpha: 0.40)
              : AuraColors.zinc800,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                connected
                    ? Icons.cloud_done_rounded
                    : Icons.add_link_rounded,
                color: connected ? AuraColors.purple300 : AuraColors.cyan400,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      connected
                          ? 'Lampada vinculada ao Home Assistant'
                          : 'Conectar lampada',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      connected
                          ? entity
                          : 'Busque entidades light.* ou informe manualmente.',
                      style: const TextStyle(
                        color: AuraColors.zinc400,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _openLightDiscoverySheet,
              icon: Icon(connected ? Icons.sync_rounded : Icons.search_rounded),
              label: Text(connected ? 'Trocar lampada' : 'Conectar lampada'),
            ),
          ),
          const SizedBox(height: 10),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: EdgeInsets.zero,
            title: const Text('Opcao avancada'),
            subtitle: const Text('Cole a entidade, ex: light.sala_smart_lampada'),
            children: [
              TextField(
                controller: _entityController,
                decoration: const InputDecoration(
                  labelText: 'Entidade Home Assistant',
                  hintText: 'Ex: light.sala_smart_lampada',
                ),
                onChanged: (value) => widget.app.updateLightSettings(
                  device.id,
                  homeAssistantEntityId: value,
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: () => _connectEntity(_entityController.text),
                  icon: const Icon(Icons.verified_rounded),
                  label: const Text('Validar entidade'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openLightDiscoverySheet() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _LightDiscoverySheet(
        app: widget.app,
        device: widget.device,
        initialEntityId: _entityController.text,
        onConnected: (entityId) {
          _entityController.text = entityId;
        },
      ),
    );
  }

  Future<void> _connectEntity(String entityId) async {
    final result = await widget.app.connectHomeAssistantLight(
      widget.device.id,
      entityId,
    );
    if (!mounted) return;
    _entityController.text = widget.device.homeAssistantEntityId;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result)));
  }

  Widget _buildControlPanel(AuraDevice device) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
      decoration: BoxDecoration(
        color: const Color(0xFF062B36),
        borderRadius: BorderRadius.circular(AuraRadii.xl),
        border: Border.all(color: AuraColors.cyan500.withValues(alpha: 0.18)),
      ),
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 330),
            child: LightColorWheel(
              hue: _controller.hue,
              active: device.active,
              mode: _mode,
              centerColor: _controller.selectedColor,
              onHueChanged: (hue) {
                _mode = 'color';
                _controller.setHue(hue);
              },
              onHueChangeEnd: _sendCurrentColor,
              onPower: () => _send(_commands.power(device)),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final preset in _quickColors)
                _QuickColorButton(
                  key: ValueKey('light-preset-${preset.$1}'),
                  label: preset.$1,
                  color: Color(preset.$2),
                  selected: device.colorHex == preset.$2,
                  onTap: () {
                    _mode = preset.$3;
                    _controller.setColor(Color(preset.$2));
                    final payload = preset.$3 == 'white'
                        ? _commands.white(
                            colorHex: preset.$2,
                            kelvin: preset.$4,
                            brightness: _controller.brightness,
                          )
                        : _commands.color(
                            colorHex: preset.$2,
                            brightness: _controller.brightness,
                          );
                    _send(payload);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModeTabs() {
    final modes = [
      ('white', Icons.lightbulb_outline_rounded, 'Branco'),
      ('color', Icons.palette_outlined, 'Cores'),
      ('effect', Icons.auto_awesome_rounded, 'Efeitos'),
      ('music', Icons.music_note_rounded, 'Musica'),
    ];
    return Row(
      children: [
        for (final mode in modes)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: ChoiceChip(
                selected: _mode == mode.$1,
                label: SizedBox(
                  height: 42,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(mode.$2, size: 20),
                      const SizedBox(height: 2),
                      Text(
                        mode.$3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, height: 1),
                      ),
                    ],
                  ),
                ),
                tooltip: mode.$3,
                onSelected: (_) {
                  setState(() => _mode = mode.$1);
                  widget.app.updateLightSettings(
                    widget.device.id,
                    lightMode: mode.$1,
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _LightDiscoverySheet extends StatefulWidget {
  const _LightDiscoverySheet({
    required this.app,
    required this.device,
    required this.initialEntityId,
    required this.onConnected,
  });

  final AuraController app;
  final AuraDevice device;
  final String initialEntityId;
  final ValueChanged<String> onConnected;

  @override
  State<_LightDiscoverySheet> createState() => _LightDiscoverySheetState();
}

class _LightDiscoverySheetState extends State<_LightDiscoverySheet> {
  late Future<List<HomeAssistantLightEntity>> _lights;
  late final TextEditingController _manualController;
  String _connectingEntityId = '';

  @override
  void initState() {
    super.initState();
    _manualController = TextEditingController(text: widget.initialEntityId);
    _lights = widget.app.discoverHomeAssistantLights();
  }

  @override
  void dispose() {
    _manualController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() => _lights = widget.app.discoverHomeAssistantLights());
  }

  Future<void> _connect(String entityId) async {
    final cleanEntityId = entityId.trim();
    if (cleanEntityId.isEmpty) return;
    setState(() => _connectingEntityId = cleanEntityId);
    final result = await widget.app.connectHomeAssistantLight(
      widget.device.id,
      cleanEntityId,
    );
    if (!mounted) return;
    setState(() => _connectingEntityId = '');
    widget.onConnected(widget.device.homeAssistantEntityId);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result)));
    if (result.startsWith('Lampada conectada')) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: 20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.78,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Conectar lampada',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _reload,
                    tooltip: 'Buscar novamente',
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'A Positivo PLW102 precisa aparecer no Home Assistant como light.*.',
                style: TextStyle(color: AuraColors.zinc400),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: FutureBuilder<List<HomeAssistantLightEntity>>(
                  future: _lights,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      final error = snapshot.error;
                      return _DiscoveryMessage(
                        icon: Icons.cloud_off_rounded,
                        title: 'Nao consegui consultar o Home Assistant',
                        message: error is AppError
                            ? error.message
                            : 'Confira HOME_ASSISTANT_URL, token e conexao.',
                      );
                    }
                    final lights = snapshot.data ?? const [];
                    if (lights.isEmpty) {
                      return const _DiscoveryMessage(
                        icon: Icons.lightbulb_outline_rounded,
                        title: 'Nenhuma entidade light.* encontrada',
                        message:
                            'Pareie a lampada no app Positivo/Tuya, exponha no Home Assistant e tente novamente.',
                      );
                    }
                    return ListView.separated(
                      itemCount: lights.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final light = lights[index];
                        final connecting =
                            _connectingEntityId == light.entityId;
                        return ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AuraRadii.lg),
                            side: BorderSide(
                              color: AuraColors.cyan500.withValues(alpha: 0.18),
                            ),
                          ),
                          leading: Icon(
                            light.isOn
                                ? Icons.lightbulb_rounded
                                : Icons.lightbulb_outline_rounded,
                            color: light.isOn
                                ? AuraColors.cyan400
                                : AuraColors.zinc500,
                          ),
                          title: Text(light.name),
                          subtitle: Text(
                            [
                              light.entityId,
                              light.state,
                              if (light.brightnessPercent != null)
                                '${light.brightnessPercent}%'
                            ].join(' - '),
                          ),
                          trailing: connecting
                              ? const SizedBox.square(
                                  dimension: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.chevron_right_rounded),
                          onTap: connecting
                              ? null
                              : () => _connect(light.entityId),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _manualController,
                decoration: const InputDecoration(
                  labelText: 'Entidade manual',
                  hintText: 'light.sala_smart_lampada',
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _connectingEntityId.isNotEmpty
                      ? null
                      : () => _connect(_manualController.text),
                  icon: const Icon(Icons.verified_rounded),
                  label: const Text('Validar e conectar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiscoveryMessage extends StatelessWidget {
  const _DiscoveryMessage({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 42, color: AuraColors.cyan400),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AuraColors.zinc400),
          ),
        ],
      ),
    );
  }
}

class _QuickColorButton extends StatelessWidget {
  const _QuickColorButton({
    super.key,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? AuraColors.white : Colors.white54,
              width: selected ? 3 : 1,
            ),
          ),
        ),
      ),
    );
  }
}
