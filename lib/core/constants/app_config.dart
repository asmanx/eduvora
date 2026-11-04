import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  /// Ganti lewat: flutter run --dart-define=API_BASE_URL=http://192.168.1.5:3000
  static const _override = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_override.isNotEmpty) return _override;
    // Emulator Android melihat komputer host lewat 10.0.2.2.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }
}
