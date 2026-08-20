import '../../../models/aura_models.dart';
import '../../../services/aura_platform_service.dart';
import '../models/wifi_network.dart';

class WifiScanService {
  const WifiScanService();

  Future<WifiNetwork?> getCurrentNetwork() async {
    final info = await AuraPlatformService.readCurrentWifiNetwork();
    if (info == null) return null;
    return WifiNetwork(
      ssid: info.ssid,
      bssid: info.bssid.trim().isEmpty ? null : info.bssid,
      frequencyMhz: info.frequencyMhz <= 0 ? null : info.frequencyMhz,
      connected: true,
    );
  }

  Future<List<WifiNetwork>> scanPhoneNetworks() async {
    final results = await AuraPlatformService.scanWifiNetworks();
    return sortCompatible(results.map(WifiNetwork.fromAuraNetworkItem));
  }

  List<WifiNetwork> sortCompatible(Iterable<WifiNetwork> networks) {
    return WifiNetwork.sorted(networks);
  }

  List<AuraNetworkItem> toAuraItems(Iterable<WifiNetwork> networks) {
    return sortCompatible(
      networks,
    ).map((network) => network.toAuraNetworkItem()).toList();
  }

  List<AuraNetworkItem> fallbackNetworks(int stamp) {
    return toAuraItems([
      const WifiNetwork(ssid: 'Casa_2.4GHz', frequencyMhz: 2437, rssi: -67),
      const WifiNetwork(ssid: 'De_Lupaa2,4GHz', rssi: -55),
      const WifiNetwork(ssid: 'Rede proxima 5G', frequencyMhz: 5180, rssi: -52),
    ])..add(
      AuraNetworkItem(
        id: 'wifi-manual-$stamp',
        name: 'Adicionar rede manualmente',
        type: 'Wi-Fi',
        signal: 'Fallback manual',
        available: true,
      ),
    );
  }
}
