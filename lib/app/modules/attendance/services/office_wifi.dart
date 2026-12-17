import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:network_info_plus/network_info_plus.dart';

class OfficeWifi {
  static const enabled = bool.fromEnvironment(
    'OFFICE_WIFI_CHECK_IN',
    defaultValue: true,
  );

  static const _networkName = 'TYS_5G';
  static const _accessPoints = {'12:10:81:da:aa:10'};

  static bool matches(String? name, String? bssid) {
    final ssid =
        name != null &&
            name.length >= 2 &&
            name.startsWith('"') &&
            name.endsWith('"')
        ? name.substring(1, name.length - 1)
        : name;
    return ssid == _networkName &&
        _accessPoints.contains(bssid?.trim().toLowerCase());
  }

  static Future<bool> isConnected() async {
    if (!enabled || kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    final network = NetworkInfo();
    try {
      final readings = await Future.wait([
        network.getWifiName(),
        network.getWifiBSSID(),
      ]).timeout(const Duration(seconds: 2));
      return matches(readings[0], readings[1]);
    } on TimeoutException {
      return false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
