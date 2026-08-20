import '../../../models/aura_models.dart';

class LightCommandPayload {
  const LightCommandPayload({
    required this.action,
    this.brightness,
    this.colorHex,
    this.mode,
    this.colorTemperatureKelvin,
    this.saturation,
    this.effect,
    this.musicSyncEnabled,
  });

  final String action;
  final int? brightness;
  final int? colorHex;
  final String? mode;
  final int? colorTemperatureKelvin;
  final int? saturation;
  final String? effect;
  final bool? musicSyncEnabled;
}

class LightCommandService {
  const LightCommandService();

  LightCommandPayload power(AuraDevice device) {
    return LightCommandPayload(action: device.active ? 'turn_off' : 'turn_on');
  }

  LightCommandPayload color({
    required int colorHex,
    required int brightness,
    int saturation = 100,
  }) {
    return LightCommandPayload(
      action: 'turn_on',
      brightness: brightness,
      colorHex: colorHex,
      mode: 'color',
      saturation: saturation,
    );
  }

  LightCommandPayload white({
    required int colorHex,
    required int kelvin,
    required int brightness,
  }) {
    return LightCommandPayload(
      action: 'turn_on',
      brightness: brightness,
      colorHex: colorHex,
      mode: 'white',
      colorTemperatureKelvin: kelvin,
    );
  }

  LightCommandPayload brightness(int brightness, String mode) {
    return LightCommandPayload(
      action: 'turn_on',
      brightness: brightness,
      mode: mode,
    );
  }
}
