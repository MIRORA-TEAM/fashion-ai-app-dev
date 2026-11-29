import 'package:flutter/foundation.dart';

class ApiConfig {
  /// Set to true only when testing on a REAL phone (same Wi-Fi as your PC).
  static const bool useRealPhone = false;
  static const String pcIp = '192.168.8.154';

  /// Platform-aware baseUrl matching TryOnService logic:
  /// - Windows / iOS Simulator / Desktop: http://127.0.0.1:8000
  /// - Android Emulator: http://10.0.2.2:8000
  /// - Real Phone: http://$pcIp:8000
  static String get baseUrl {
    if (useRealPhone) return 'http://$pcIp:8000';
    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:8000'
        : 'http://127.0.0.1:8000';
  }
}
