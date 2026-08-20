import '../../../models/aura_models.dart';

class WifiNetwork {
  const WifiNetwork({
    required this.ssid,
    this.bssid,
    this.frequencyMhz,
    this.rssi,
    this.isSecure = true,
    this.connected = false,
  });

  final String ssid;
  final String? bssid;
  final int? frequencyMhz;
  final int? rssi;
  final bool isSecure;
  final bool connected;

  bool get is24GHz {
    final frequency = frequencyMhz;
    if (frequency == null || frequency <= 0) return false;
    return frequency >= 2400 && frequency <= 2500;
  }

  bool get is5GHz {
    final frequency = frequencyMhz;
    if (frequency == null || frequency <= 0) return false;
    return frequency >= 4900 && frequency <= 5900;
  }

  bool get hasKnownFrequency => (frequencyMhz ?? 0) > 0;
  bool get nameSuggests24GHz =>
      _normalizedName.contains(RegExp(r'(2g|24g|24ghz|2p4|2_4|2-4)'));
  bool get nameSuggests5GHz =>
      _normalizedName.contains(RegExp(r'(5g|5ghz|58g|58ghz|5_8|5-8)'));
  bool get isProbably24GHz => is24GHz || (!is5GHz && nameSuggests24GHz);
  bool get isProbably5GHz => is5GHz || (!is24GHz && nameSuggests5GHz);
  bool get canProvision => !isProbably5GHz;

  String get bandLabel {
    if (is24GHz) return 'Compativel - $frequencyMhz MHz';
    if (is5GHz) return 'Incompativel/provavel 5 GHz - $frequencyMhz MHz';
    if (nameSuggests24GHz) {
      return 'Provavel 2,4 GHz pelo nome - frequencia desconhecida';
    }
    if (nameSuggests5GHz) {
      return 'Provavel 5 GHz pelo nome - frequencia desconhecida';
    }
    return hasKnownFrequency
        ? 'Frequencia $frequencyMhz MHz'
        : 'Frequencia desconhecida';
  }

  String get signalLabel {
    final value = rssi;
    if (value == null) return bandLabel;
    return '$bandLabel - $value dBm';
  }

  String get _normalizedName {
    return ssid
        .toLowerCase()
        .replaceAll('2.4', '24')
        .replaceAll('2,4', '24')
        .replaceAll('5.8', '58')
        .replaceAll(',', '')
        .replaceAll('.', '')
        .replaceAll(RegExp(r'\s+'), '');
  }

  AuraNetworkItem toAuraNetworkItem() {
    return AuraNetworkItem(
      id: (bssid?.trim().isNotEmpty == true ? bssid! : ssid).trim(),
      name: ssid,
      type: 'Wi-Fi',
      signal: signalLabel,
      available: canProvision,
      connected: connected,
      bssid: bssid,
      frequencyMhz: frequencyMhz,
      rssi: rssi,
      isSecure: isSecure,
    );
  }

  static WifiNetwork fromAuraNetworkItem(AuraNetworkItem item) {
    return WifiNetwork(
      ssid: item.name,
      bssid: item.bssid,
      frequencyMhz: item.frequencyMhz,
      rssi: item.rssi,
      isSecure: item.isSecure,
      connected: item.connected,
    );
  }

  static List<WifiNetwork> sorted(Iterable<WifiNetwork> networks) {
    final items = networks
        .where((network) => network.ssid.trim().isNotEmpty)
        .toList();
    items.sort((a, b) {
      final byBand = _rank(a).compareTo(_rank(b));
      if (byBand != 0) return byBand;
      final bySignal = (b.rssi ?? -999).compareTo(a.rssi ?? -999);
      if (bySignal != 0) return bySignal;
      return a.ssid.toLowerCase().compareTo(b.ssid.toLowerCase());
    });
    return items;
  }

  static int _rank(WifiNetwork network) {
    if (network.is24GHz) return 0;
    if (network.nameSuggests24GHz && !network.is5GHz) return 1;
    if (!network.hasKnownFrequency && !network.nameSuggests5GHz) return 2;
    if (network.isProbably5GHz) return 3;
    return 2;
  }
}
