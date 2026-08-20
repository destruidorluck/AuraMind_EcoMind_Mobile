import '../../../models/aura_models.dart';
import '../../../services/aura_ble_service.dart';
import '../models/wifi_network.dart';

class EcoMindBleService {
  EcoMindBleService({AuraBleService? bleService})
    : _bleService = bleService ?? AuraBleService();

  final AuraBleService _bleService;

  Stream<String> get messages => _bleService.messages;
  bool get isReady => _bleService.isReady;
  int get mtu => _bleService.mtu;

  Future<List<AuraNetworkItem>> scanEcoMind() {
    return _bleService.scanEsp32Devices();
  }

  Future<bool> connect(String remoteId) {
    return _bleService.connect(remoteId);
  }

  Future<String> sendJson(Map<String, Object?> payload) {
    return _bleService.sendJson(payload);
  }

  Future<String> sendWifiCredentials({
    required WifiNetwork network,
    required String password,
  }) {
    return sendJson({
      'type': 'wifi_connect',
      'cmd': 'wifi_connect',
      'ssid': network.ssid.trim(),
      'password': password,
    });
  }

  Future<void> disconnect() {
    return _bleService.disconnect();
  }

  Future<void> dispose() {
    return _bleService.dispose();
  }
}
