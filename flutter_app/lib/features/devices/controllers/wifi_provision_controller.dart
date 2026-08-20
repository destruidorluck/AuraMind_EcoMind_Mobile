import 'package:flutter/foundation.dart';

import '../models/wifi_network.dart';
import '../services/ecomind_ble_service.dart';
import '../services/wifi_scan_service.dart';

class WifiProvisionController extends ChangeNotifier {
  WifiProvisionController({
    this._wifiScanService = const WifiScanService(),
    this._ecoMindBleService,
  });

  final WifiScanService _wifiScanService;
  final EcoMindBleService? _ecoMindBleService;

  List<WifiNetwork> networks = const [];
  WifiNetwork? selectedNetwork;
  bool loading = false;
  String status = '';

  Future<void> scanWifiNetworks() async {
    loading = true;
    status = 'Buscando redes Wi-Fi...';
    notifyListeners();
    try {
      networks = await _wifiScanService.scanPhoneNetworks();
      status = networks.isEmpty
          ? 'Nenhuma rede encontrada.'
          : 'Redes encontradas: ${networks.length}.';
    } catch (error) {
      status = 'Falha ao buscar Wi-Fi: $error';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  List<WifiNetwork> filterCompatibleNetworks() {
    return _wifiScanService.sortCompatible(networks);
  }

  void selectWifiNetwork(WifiNetwork network) {
    selectedNetwork = network;
    status = network.bandLabel;
    notifyListeners();
  }

  Future<String> submitProvisioning(String password) async {
    final network = selectedNetwork;
    if (network == null) return 'Selecione uma rede Wi-Fi.';
    if (!network.canProvision) {
      return 'Esta rede parece ser 5 GHz e pode nao funcionar com a EcoMind/ESP32.';
    }
    if (password.trim().isEmpty) return 'Informe a senha da rede.';
    final ble = _ecoMindBleService;
    if (ble == null || !ble.isReady) {
      return 'Selecione sua EcoMind via Bluetooth.';
    }
    final result = await ble.sendWifiCredentials(
      network: network,
      password: password,
    );
    status = result == 'sent'
        ? 'Credenciais enviadas. Aguarde o retorno da EcoMind.'
        : result;
    notifyListeners();
    return status;
  }
}
