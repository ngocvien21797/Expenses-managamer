import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class Api {
  // Có thể override khi chạy:
  // flutter run --dart-define=API_BASE_URL=http://192.168.1.5:19090
  static const String _override = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;

    if (kIsWeb) return "http://localhost:19090";
    if (Platform.isAndroid) return "http://10.0.2.2:19090"; // Android emulator
    return "http://localhost:19090"; // iOS simulator / macOS app
  }
}
