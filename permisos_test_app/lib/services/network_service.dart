import 'package:network_info_plus/network_info_plus.dart';

class WifiInfoData {
  const WifiInfoData({
    required this.ssid,
    required this.bssid,
    required this.ip,
  });

  final String? ssid;
  final String? bssid;
  final String? ip;
}

class NetworkService {
  NetworkService({NetworkInfo? networkInfo})
    : _networkInfo = networkInfo ?? NetworkInfo();

  final NetworkInfo _networkInfo;

  Future<WifiInfoData> obtenerInfoWifi() async {
    final values = await Future.wait<String?>([
      _networkInfo.getWifiName(),
      _networkInfo.getWifiBSSID(),
      _networkInfo.getWifiIP(),
    ]);

    return WifiInfoData(ssid: values[0], bssid: values[1], ip: values[2]);
  }
}
